import 'package:flutter_test/flutter_test.dart';
import 'package:pagination_helper/pagination_helper.dart';

class _Paginator with PaginationMixin {}

void main() {
  late _Paginator paginator;
  setUp(() => paginator = _Paginator());

  test('offset pagination merges data and reports loading', () async {
    final states = <bool>[];
    List<int>? result;
    await paginator.loadMoreData<List<int>>(
      fetchData: (offset, limit) async {
        expect(offset, 2);
        expect(limit, 10);
        return [3, 4];
      },
      mergeData: (current, incoming) => [...current, ...incoming],
      getCurrentCount: (items) => items.length,
      getTotalCount: (_) => 4,
      updateState: (loading, data, error) {
        states.add(loading);
        expect(error, isNull);
        if (data != null) result = data;
      },
      currentData: [1, 2],
      isCurrentlyLoading: false,
    );
    expect(states, [true, false]);
    expect(result, [1, 2, 3, 4]);
  });

  test(
    'page calculation supports partial pages and explicit page numbers',
    () async {
      for (final explicitPage in <int?>[null, 4]) {
        int? requested;
        await paginator.loadMoreWithPage<List<int>>(
          fetchData: (page, limit) async {
            requested = page;
            return [42];
          },
          mergeData: (current, incoming) => [...current, ...incoming],
          getCurrentCount: (items) => items.length,
          getTotalCount: (_) => 100,
          updateState: (_, __, ___) {},
          currentData: List.generate(15, (index) => index),
          isCurrentlyLoading: false,
          limit: 10,
          nextPage: explicitPage,
        );
        expect(requested, explicitPage ?? 2);
      }
    },
  );

  test('errors clear loading and reach the error callback', () async {
    final states = <bool>[];
    Object? reported;
    String? message;
    await paginator.loadMoreData<List<int>>(
      fetchData: (_, __) async => throw StateError('failed'),
      mergeData: (current, incoming) => [...current, ...incoming],
      getCurrentCount: (items) => items.length,
      getTotalCount: (_) => 2,
      updateState: (loading, _, error) {
        states.add(loading);
        message = error;
      },
      onError: (error) => reported = error,
      currentData: [1],
      isCurrentlyLoading: false,
    );
    expect(states, [true, false]);
    expect(message, contains('failed'));
    expect(reported, isA<StateError>());
  });

  test('rejects invalid limits', () async {
    await expectLater(
      paginator.loadMoreWithPage<int>(
        fetchData: (_, __) async => 1,
        mergeData: (_, incoming) => incoming,
        getCurrentCount: (count) => count,
        getTotalCount: (_) => 10,
        updateState: (_, __, ___) {},
        currentData: 0,
        isCurrentlyLoading: false,
        limit: 0,
      ),
      throwsArgumentError,
    );
  });
}
