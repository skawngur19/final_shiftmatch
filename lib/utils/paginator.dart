import 'dart:math' as math;

class Paginator {
  Paginator({this.pageSize = 10}) : assert(pageSize > 0);

  final int pageSize;
  int _pages = 1;

  int get pages => _pages;

  int visibleCount(int total) => math.min(total, _pages * pageSize);

  bool hasMore(int total) => _pages * pageSize < total;

  List<T> page<T>(List<T> items) =>
      items.take(visibleCount(items.length)).toList();

  bool loadMore(int total) {
    if (!hasMore(total)) return false;
    _pages++;
    return true;
  }

  void reset() => _pages = 1;
}
