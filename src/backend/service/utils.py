from typing import Any


def remove_elements_at_idxs(lst: list[Any], idxs: list[int], idxs_sorted: bool = True):
    """Remove from a list elements which at indexes from the idxs.

    It removes always the last element in a list for each index from idxs, so it's
    O(len(idxs)) time complexity. Order of elements in the list is not preserved.

    Args:
        lst: The list of some elements.
        idxs: The list of indexes of elements to remove.
        idxs_sorted: The flag pointing whether indexes are already sorted or not.

    Examples:
        >>> sorted(remove_elements_at_idxs(lst=[1, 2, 3, [4, 5, 6], 7, [8, 9], 10], \
        idxs=[3, 5]))
        [1, 2, 3, 7, 10]
        >>> sorted(remove_elements_at_idxs(lst=[1, 2, 3, [4, 5, 6], 7, [8, 9], 10], \
        idxs=[5, 3], idxs_sorted=False))
        [1, 2, 3, 7, 10]
        >>> sorted(remove_elements_at_idxs(lst=[1, 2, 3, [4, 5, 6], 7, [8, 9], 10], \
        idxs=[3, 5], idxs_sorted=False))
        [1, 2, 3, 7, 10]
        >>> sorted(remove_elements_at_idxs(lst=[1, 2, 3, 7, 10, [8, 9], [4, 5, 6]], \
        idxs=[5, 6]))
        [1, 2, 3, 7, 10]
        >>> sorted(remove_elements_at_idxs(lst=[[4, 5, 6], [8, 9], 1, 2, 3, 7, 10], \
        idxs=[0, 1]))
        [1, 2, 3, 7, 10]
        >>> sorted(remove_elements_at_idxs(lst= \
        [[4, 5, 6], [8, 9], 1, 2, 3, [4, 5, 6], 7, 10], idxs=[0, 1, 5]))
        [1, 2, 3, 7, 10]
        >>> sorted(remove_elements_at_idxs(lst=[[4, 5, 6], [8, 9], [7, 1], 2, 4], \
        idxs=[0, 1, 2]))
        [2, 4]
        >>> sorted(remove_elements_at_idxs(lst=[[4, 5, 6], [8, 9], [7, 1], [2, 4]], \
        idxs=[0, 1, 2, 3]))
        []
    """

    if not idxs_sorted:
        idxs.sort()
    ln = len(lst)
    for i, idx in enumerate(idxs[::-1], 1):
        if ln - i != idx:
            lst[idx] = lst.pop()
        else:
            del lst[idx]
    return lst


if __name__ == "__main__":
    import doctest

    doctest.testmod()
