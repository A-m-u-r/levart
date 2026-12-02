"""Run the repository's original algorithm tests without downloading pytest.

This supports the fixtures and parametrize decorators used by those two files.
It is a fallback harness, not a replacement for the full pytest runner.
"""
import copy
import importlib
import inspect
import itertools
import sys
import types

pytest = types.ModuleType('pytest')
class Mark:
    def parametrize(self, names, values):
        def decorate(fn):
            spec = getattr(fn, '_param_specs', [])
            spec.append(([s.strip() for s in names.split(',')], values))
            fn._param_specs = spec
            return fn
        return decorate
pytest.mark = Mark()
pytest.fixture = lambda **kwargs: lambda f: f
sys.modules['pytest'] = pytest

fixtures = importlib.import_module('service.tests.algorithm.conftest')
modules = [importlib.import_module('service.tests.algorithm.baseline.' + name) for name in ('test_baseline_recs', 'test_editing_route')]
count, failures = 0, []
for module in modules:
    for name, function in inspect.getmembers(module, inspect.isfunction):
        if not name.startswith('test_'):
            continue
        spec = getattr(function, '_param_specs', [])
        choices = [values for _, values in spec]
        for ordinal, combination in enumerate(itertools.product(*choices) if choices else [()]):
            provided = {}
            for (names, _), values in zip(spec, combination):
                values = values if isinstance(values, tuple) else (values,)
                provided.update(zip(names, copy.deepcopy(values)))
            city = fixtures.fixture_meta_city()
            route = fixtures.fixture_route_to_edit()
            injected = {'meta_city': city, 'route_to_edit': route, 'user_meta_city': fixtures.fixture_user_meta_city(city, route)}
            kwargs = {param: provided[param] if param in provided else injected[param] for param in inspect.signature(function).parameters}
            count += 1
            try:
                function(**kwargs)
            except Exception as error:
                failures.append((module.__name__, name, ordinal, repr(error)))
for failure in failures:
    print('FAIL', *failure)
print(f'Original test cases: {count}; passed: {count - len(failures)}; failed: {len(failures)}')
sys.exit(bool(failures))
