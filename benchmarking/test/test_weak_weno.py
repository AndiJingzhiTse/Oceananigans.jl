"""Explicit constant-cell weak studies use the requested tracer scheme."""
import copy
import json
import math
from pathlib import Path
import tempfile
import unittest

from test_suite import runner, plan, report, fixture
from suite.servers import load_series


class WeakWenoTests(unittest.TestCase):
    def server(self, model='HydrostaticFreeSurfaceModel', mode='baseline'):
        return runner.load_server(runner.ROOT / 'server/nibi/weak_weno_config.json', model, mode)

    def test_exact_constant_cell_workloads_for_each_model_and_mode(self):
        partitions = [[1, 1, 1], [2, 1, 1], [2, 2, 1], [4, 2, 1], [4, 4, 1], [8, 4, 1]]
        for model in plan.MODEL_FOLDERS:
            for mode in ('baseline', 'dagger'):
                cases = plan.build_plan(self.server(model, mode))
                self.assertEqual(len(cases), 12)
                for order in (1, 9):
                    selected = [c for c in cases if c['series'] == f'gpu_weak_scaling_weno{order}']
                    self.assertEqual([c['ranks'] for c in selected], [1, 2, 4, 8, 16, 32])
                    self.assertEqual([c['partition'] for c in selected], partitions)
                    for case, partition in zip(selected, partitions):
                        cfg = case['configuration']
                        self.assertEqual(case['state'], 'PLANNED')
                        self.assertEqual(cfg['global_resolution'], [1440 * partition[0], 720 * partition[1], 200])
                        self.assertEqual(set(cfg['x_sizes']), {1440})
                        self.assertEqual(set(cfg['y_sizes']), {720})
                        self.assertEqual(math.prod(cfg['global_resolution']) // cfg['ranks'], 207360000)
                        self.assertEqual(cfg['dt'], 60 / partition[0])
                        self.assertEqual(cfg['tracer_advection'], f'WENO{order}')
                        self.assertEqual(cfg['tracer_advection_order'], order)
                        self.assertEqual(cfg['momentum_advection'], 'WENOVectorInvariantDefault' if
                                         model == 'HydrostaticFreeSurfaceModel' else 'WENO7')
                        self.assertEqual(cfg['scaling_type'], 'weak')
                        self.assertEqual(cfg['execution_mode'], mode)
                        case.update(state='COMPLETED', measurement=dict(fastest=2, median=3))
                        self.assertEqual(report.efficiencies(case, selected[0]), (1, 1))

    def test_schema_rejects_wrong_cell_counts_orders_resolutions_and_vertical_partitions(self):
        original = json.loads((runner.ROOT / 'server/nibi/weak_weno_series.json').read_text())
        mutations = [
            lambda spec: spec.update(tracer_advection_order=2),
            lambda spec: spec['cases'][1].update(global_resolution=[2880, 720, 100]),
            lambda spec: spec['cases'][1].update(global_resolution=[2880, 720, True]),
            lambda spec: spec['cases'][1].pop('global_resolution'),
            lambda spec: spec['cases'][3].update(partition=[2, 2, 2]),
        ]
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'series.json'
            for mutate in mutations:
                data = copy.deepcopy(original)
                mutate(data['series']['gpu_weak_scaling_weno1'])
                path.write_text(json.dumps(data))
                with self.assertRaises(ValueError):
                    load_series(path)

    def test_validation_requires_the_actual_tracer_schemes(self):
        for order in (1, 9):
            case = plan.build_plan(self.server(), (f'gpu_weak_scaling_weno{order}',))[0]
            cfg = case['configuration']
            with tempfile.TemporaryDirectory() as tmp:
                folder = Path(tmp)
                entries = fixture(folder, cfg)
                with self.assertRaisesRegex(ValueError, 'Actual tracer advection'):
                    report.validate(folder, cfg)
                scheme = 'UpwindBiased{1, Float64}' if order == 1 else 'WENO{5, Float64, Nothing}'
                entries[0]['metadata']['tracer_advection'] = {name: f'{scheme}(order={order})' for name in ('T', 'S')}
                (folder / 'results.json').write_text(json.dumps(entries))
                self.assertEqual(report.validate(folder, cfg)['median'], 1.2)
                entries[0]['metadata']['tracer_advection']['S'] = 'WENO{4, Float64, Nothing}(order=7)'
                (folder / 'results.json').write_text(json.dumps(entries))
                with self.assertRaisesRegex(ValueError, 'Actual tracer advection'):
                    report.validate(folder, cfg)

    def test_report_names_the_selected_tracers_and_weak_reference(self):
        for order in (1, 9):
            series = f'gpu_weak_scaling_weno{order}'
            cases = plan.build_plan(self.server(), (series,))
            with tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                report.write_report(root, cases, plotting=False)
                self.assertIn(f'WENO{order} tracers', (root / 'plot.md').read_text())
                try:
                    import matplotlib
                except ImportError:
                    continue
                matplotlib.use('Agg')
                rows = [dict(case=c['id'], ranks=c['ranks'], state='COMPLETED', fastest=2, median=3,
                             resolution='x'.join(map(str, c['configuration']['global_resolution'])),
                             efficiency_fastest=1, efficiency_median=1) for c in cases]
                report.plot_series(root, series, rows)
                svg = (root / f'{series}.svg').read_text()
                self.assertIn('Ideal: constant time', svg)
                self.assertIn('Ideal: 100%', svg)


if __name__ == '__main__':
    unittest.main()
