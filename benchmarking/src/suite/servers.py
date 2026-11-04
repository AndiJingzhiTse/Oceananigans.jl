"""Read bounded, model-independent workloads from benchmarking/server/."""
import json
import math
import re
from pathlib import Path


SERVER_ROOT = Path(__file__).resolve().parents[2] / 'server'
GPU_SERIES = ('gpu_resolution', 'gpu_scaling_default', 'gpu_scaling_fine',
              'gpu_nsight_scaling_default', 'gpu_nsight_scaling_fine',
              'gpu_partition_fine', 'gpu_weak_scaling')
CUSTOM_GPU_SERIES = ('gpu_weak_scaling_512_x',)


def load_series(path):
    data = json.loads(Path(path).read_text())
    if data.get('schema_version') != 1:
        raise ValueError('Unsupported server series schema')
    if data.get('models') != ['HydrostaticFreeSurfaceModel', 'NonhydrostaticModel']:
        raise ValueError('Server series must support both benchmark models')
    if data.get('execution_modes') != ['baseline', 'dagger']:
        raise ValueError('Server series must support baseline and dagger')
    definitions = data.get('series', {})
    if not definitions or any(name not in (*GPU_SERIES, *CUSTOM_GPU_SERIES) and
                              not re.fullmatch(r'gpu_weak_scaling_[a-z0-9_]+', name)
                              for name in definitions):
        raise ValueError('Server series must be a nonempty subset of supported GPU series')
    kinds = dict(zip(GPU_SERIES, ('resolution', 'strong_scaling', 'strong_scaling',
                                'profiled_scaling', 'profiled_scaling', 'partition', 'weak_scaling')))
    kinds.update({name: 'weak_scaling' for name in CUSTOM_GPU_SERIES})
    grids = {'default', 'fine', 'super_fine'}
    for name, spec in definitions.items():
        if spec.get('kind') != kinds.get(name, 'weak_scaling'):
            raise ValueError(f'Invalid kind for {name}')
        order = spec.get('tracer_advection_order', 7)
        if type(order) is not int or order not in (1, 3, 5, 7, 9, 11):
            raise ValueError('Tracer WENO order must be 1, 3, 5, 7, 9 or 11')
        if spec['kind'] == 'resolution':
            if (not spec.get('grids') or not set(spec['grids']) <= grids or
                    len(spec['grids']) != len(set(spec['grids'])) or spec.get('gpus') != [1]):
                raise ValueError('Resolution series requires named grids on one GPU')
        elif spec['kind'] == 'weak_scaling':
            if not spec.get('cases'):
                raise ValueError('Weak scaling requires explicit grid/GPU cases')
            validate_counts([case.get('gpus') for case in spec['cases']])
            for case in spec['cases']:
                resolution = case.get('global_resolution')
                if resolution is not None and (not isinstance(resolution, list) or len(resolution) != 3 or
                                               any(type(n) is not int or n < 1 for n in resolution)):
                    raise ValueError('Global resolution must contain three positive integers')
                label = case.get('grid')
                if resolution is None:
                    if label not in grids:
                        raise ValueError('Unknown weak-scaling grid')
                elif not isinstance(label, str) or not (
                        label == 'x'.join(map(str, resolution)) or
                        re.fullmatch(r'(default|fine|super_fine)(_[a-z0-9_]+)?', label)):
                    raise ValueError('Explicit grid label must match its resolution or name a known grid')
                validate_counts([case.get('gpus')])
                validate_partition(case.get('partition'), case['gpus'])
            scaling_type = spec.get('scaling_type', 'weak' if spec.get('constant_cells_per_gpu') else 'increasing_load')
            if scaling_type not in ('weak', 'increasing_load'):
                raise ValueError('Weak series scaling_type must be weak or increasing_load')
            if scaling_type == 'weak':
                if any('global_resolution' not in case for case in spec['cases']):
                    raise ValueError('Constant-work weak scaling requires explicit resolutions')
                workloads = {math.prod(case['global_resolution']) / case['gpus'] for case in spec['cases']}
                if len(workloads) != 1:
                    raise ValueError('Constant-work weak scaling must keep cells per GPU fixed')
        else:
            if spec.get('grid') not in grids:
                raise ValueError(f'Unknown grid for {name}')
            if spec['kind'] == 'partition':
                if not spec.get('partitions'):
                    raise ValueError('Partition series requires explicit partitions')
                for partition in spec['partitions']:
                    validate_partition(partition)
                if len(spec['partitions']) != len({tuple(p) for p in spec['partitions']}):
                    raise ValueError('Partitions must be unique')
            else:
                validate_counts(spec.get('gpus'))
    return definitions


def validate_counts(counts):
    if (not isinstance(counts, list) or not counts or
            any(type(n) is not int or n < 1 for n in counts) or
            len(counts) != len(set(counts))):
        raise ValueError('GPU counts must be unique positive integers')


def validate_partition(partition, ranks=None):
    if (not isinstance(partition, list) or len(partition) != 3 or
            any(type(n) is not int or n < 1 for n in partition) or partition[2] != 1 or
            (ranks is not None and partition[0] * partition[1] != ranks)):
        raise ValueError('Expected a horizontal partition matching the GPU count')


def series_definitions(server):
    # Loaded definitions are embedded in suite.json so queued jobs and resumed
    # studies keep their original workload even after the server files change.
    if server.get('series_definitions') is not None:
        return server['series_definitions']
    path = SERVER_ROOT / server.get('machine', '') / 'series.json'
    return load_series(path) if path.is_file() else {}
