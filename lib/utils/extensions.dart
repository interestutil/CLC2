/// Extension for Iterable to add firstWhereOrNull method
extension FirstWhereOrNullExtension<E> on Iterable<E> {
  /// Returns the first element that satisfies the given predicate [test],
  /// or null if no element satisfies [test].
  E? firstWhereOrNull(bool Function(E element) test) {
    for (E element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

