![Pagination Helper — infinite scrolling for Flutter lists and grids](https://raw.githubusercontent.com/munawerdev/pagination_helper/44425f06c25d8c06609f129818f3d1ad99bad8ec/assets/readme/masthead.png)

A small Flutter toolkit for loading the next page as a user scrolls. Use the list and grid widgets with your own state management, or use the mixin to handle fetching and merging pages.

[![pub package](https://img.shields.io/pub/v/pagination_helper.svg)](https://pub.dev/packages/pagination_helper)

## Install

```yaml
dependencies:
  pagination_helper: ^2.0.2
  material_ui: ^1.14.0
```

Run `flutter pub get`. Import the package in your Dart file.

```dart
import 'package:pagination_helper/pagination_helper.dart';
```

Version 2 requires Flutter 3.50.3 and Dart 3.14.3 or newer. Use
`package:material_ui/material_ui.dart` for Material widgets and themes.

## Quick start

Pass your current items and a callback that loads the next page.

```dart
PaginatedListView<Product>(
  items: products,
  isLoadingMore: isLoadingMore,
  onLoadMore: loadMore,
  onRefresh: refresh,
  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)
```

For a grid, use `PaginatedGridView<Product>` and set
`crossAxisCount`. Both widgets accept a custom `loadingWidget`,
`scrollController`, and `loadMoreThreshold`. Omit `onRefresh` to
disable pull-to-refresh.

## In the example app

![Phone-sized screenshot of the paginated grid demo](https://raw.githubusercontent.com/munawerdev/pagination_helper/44425f06c25d8c06609f129818f3d1ad99bad8ec/assets/readme/grid.png)

The demo includes grid and list layouts, a loading indicator, refresh,
and a simulated failure you can retry.

<details>
<summary>View the list layout</summary>

![Phone-sized screenshot of the paginated list demo](https://raw.githubusercontent.com/munawerdev/pagination_helper/44425f06c25d8c06609f129818f3d1ad99bad8ec/assets/readme/list.png)

</details>

## Fetch and merge pages

`PaginationMixin` works with a state holder such as a Cubit,
ChangeNotifier, or a Flutter `State`. The example below assumes
`state.data` already contains the first page and the server's total.

```dart
Future<void> loadMore() async {
  await loadMoreData<ProductData>(
    fetchData: (offset, limit) =>
        api.getProducts(skip: offset, limit: limit),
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
```

Use `loadMoreWithPage` for APIs that accept one-based page numbers.
Pass `nextPage` when the item count cannot identify the next page.
Load the first page separately if the total is initially unknown.

## Run the example

```bash
cd example
flutter pub get
flutter run -d chrome
```

See the [example source](example/lib/main.dart) for the complete
loading, refresh, and retry flow.

## License

MIT. See [LICENSE](LICENSE).
