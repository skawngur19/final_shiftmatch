import 'package:flutter_test/flutter_test.dart';
import 'package:shiftmatch/utils/paginator.dart';

void main() {
  test('Paginator advances pages up to total and resets cleanly', () {
    final paginator = Paginator(pageSize: 10);
    final items = List<int>.generate(25, (i) => i);

    expect(paginator.visibleCount(items.length), 10);
    expect(paginator.hasMore(items.length), isTrue);
    expect(paginator.page(items).length, 10);

    expect(paginator.loadMore(items.length), isTrue);
    expect(paginator.visibleCount(items.length), 20);
    expect(paginator.hasMore(items.length), isTrue);
    expect(paginator.page(items).length, 20);

    expect(paginator.loadMore(items.length), isTrue);
    expect(paginator.visibleCount(items.length), 25);
    expect(paginator.hasMore(items.length), isFalse);
    expect(paginator.page(items).length, 25);

    expect(paginator.loadMore(items.length), isFalse);
    expect(paginator.pages, 3);

    paginator.reset();
    expect(paginator.pages, 1);
    expect(paginator.visibleCount(items.length), 10);
    expect(paginator.hasMore(items.length), isTrue);
  });

  test('Paginator handles empty list', () {
    final paginator = Paginator(pageSize: 10);

    expect(paginator.visibleCount(0), 0);
    expect(paginator.hasMore(0), isFalse);
    expect(paginator.page(const <int>[]), isEmpty);
    expect(paginator.loadMore(0), isFalse);
  });
}
