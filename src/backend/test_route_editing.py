import unittest
from service.algorithm.baseline import MetaCity, edit_route, group_clusters_locs


def sample_meta():
    return MetaCity(
        clusters_power=[2, 2],
        clusters_themed_power=[{'History': 2}, {'History': 2}],
        clusters_vecs=[{'History': 1.0}, {'History': 1.0}],
        clusters_themed_idxs=[{'History': {1, 2}}, {'History': {3, 4}}],
        loc_to_cluster={1: 0, 2: 0, 3: 1, 4: 1},
    )


class RouteEditingTest(unittest.TestCase):
    def test_group_cluster_zero_and_days_containing_multiple_clusters(self):
        self.assertEqual(dict(group_clusters_locs(sample_meta(), {1: [1, 3]})), {0: [1], 1: [3]})

    def test_suggests_alternatives_for_two_clusters(self):
        result = edit_route(sample_meta(), {1: [1, 3]}, {1: [1, 3]}, leave_orig_loc=False)
        self.assertEqual([set(s) for s in result[1]], [{2}, {4}])

    def test_suggests_later_cluster_when_earlier_cluster_is_exhausted(self):
        result = edit_route(sample_meta(), {1: [1, 2, 3]}, {1: [3]}, leave_orig_loc=False)
        self.assertEqual(result[1][:2], [1, 2])
        self.assertEqual(result[1][2], [4])


if __name__ == '__main__':
    unittest.main()
