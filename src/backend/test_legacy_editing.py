import pickle
import unittest
from service.algorithm.baseline import MetaCity, edit_route, group_clusters_locs


class LegacyMetaTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with open('service/tests/algorithm/baseline/test_meta.pickle', 'rb') as f:
            cls.meta = MetaCity.model_validate(pickle.load(f))

    def test_existing_group_fixture_retains_ids(self):
        self.assertEqual(dict(group_clusters_locs(self.meta, {1: [], 2: [29], 3: [28], 4: [], 5: [2]})), {1: [2], 3: [29, 28]})

    def test_legacy_first_cluster_produces_alternatives(self):
        result = edit_route(self.meta, {1: [2]}, {1: [2]}, leave_orig_loc=False)
        self.assertTrue(isinstance(result[1][0], list))
        self.assertTrue(result[1][0])
        self.assertNotIn(2, result[1][0])


if __name__ == '__main__':
    unittest.main()
