# Flutter Pagination Helper

![Pagination Helper showcase](assets/logo/showcase_banner.svg)

A state-management-agnostic Flutter package for paginated lists and grids.

## Requirements

- Flutter 3.50.3 or newer
- Dart 3.14.3 or newer, below 4.0.0

## Installation

Add the package to your `pubspec.yaml`.

```yaml
dependencies:
  pagination_helper: ^2.0.0
```

Run `flutter pub get`, then import the package.

```dart
import 'package:pagination_helper/pagination_helper.dart';
```

The widgets use `material_ui` for Material components. Import
`package:material_ui/material_ui.dart` for your app's Material widgets and
theme as well.

## List and grid views

```dart
PaginatedListView<Product>(
  items: products,
  isLoadingMore: isLoadingMore,
  onLoadMore: loadMore,
  onRefresh: refresh,
  itemBuilder: (context, product, index) => ProductCard(product: product),
)
```

```dart
PaginatedGridView<Product>(
  items: products,
  isLoadingMore: isLoadingMore,
  crossAxisCount: 2,
  childAspectRatio: 1.2,
  onLoadMore: loadMore,
  itemBuilder: (context, product, index) => ProductCard(product: product),
)
```

Provide `onRefresh` to enable pull-to-refresh. Both views accept a
`scrollController`, `loadMoreThreshold` (default 200 logical pixels),
`loadingWidget`, `showLoadingIndicator`, `padding`, `physics`, and
`shrinkWrap`. The grid also accepts `crossAxisSpacing` and
`mainAxisSpacing`.

The views request more data near the end of the scroll range. Update
`isLoadingMore` while a request is in progress and update `items` when it
finishes. A completed request allows another attempt, including after an error.
For short lists, the views can request more after layout until the viewport
fills. Your callback should stop fetching when the server reports no more data.

## Pagination mixin

Mix `PaginationMixin` into a state holder and provide your fetch, merge, and
state update functions. The following example assumes the first page has
already been loaded and `state.data.total` contains the server's total.

```dart
class ProductCubit extends Cubit<ProductState> with PaginationMixin {
  Future<void> loadMore() async {
    await loadMoreData<ProductData>(
      fetchData: (offset, limit) =>
          apiService.getProducts(skip: offset, limit: limit),
      mergeData: (current, incoming) => current.copyWith(
        products: [...current.products, ...incoming.products],
        total: incoming.total,
      ),
      getCurrentCount: (data) => data.products.length,
      getTotalCount: (data) => data.total,
      updateState: (loading, data, error) {
        emit(state.copyWith(
          isLoadingMore: loading,
          data: data ?? state.data,
          error: error,
        ));
      },
      currentData: state.data,
      isCurrentlyLoading: state.isLoadingMore,
    );
  }
}
```

`loadMoreData` stops when the current count reaches the total or loading is
already in progress. Fetch errors are passed to `updateState` and the optional
`onError` callback. Load the first page separately when the total is unknown
or initialized to zero.

For page-based APIs, use `loadMoreWithPage` with the same arguments. Its
fetch callback receives a one-based page number and the limit. By default the
next page is calculated from the item count, assuming completed pages contain
`limit` items. Supply `nextPage` explicitly when pages can be shorter or items
are filtered. Both methods require a positive limit.

## Explore the showcase

The example app includes an overview of the problems pagination solves, an
interactive list and grid playground, and copyable integration snippets.
The playground demonstrates automatic loading, manual loading, and retrying a
simulated failure.

```bash
cd example
flutter pub get
flutter run -d chrome
```

## Development

Run `flutter analyze` and `flutter test` from the package root. The
`example/` directory contains a sample app.

## License

MIT. See [LICENSE](LICENSE).
