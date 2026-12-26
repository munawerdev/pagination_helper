# pagination_helper

A Flutter package for infinite-scrolling lists and grids. Use the widgets with your existing state management, or use `PaginationMixin` to fetch and merge pages.

[![pub package](https://img.shields.io/pub/v/pagination_helper.svg)](https://pub.dev/packages/pagination_helper)
[![MIT license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Installation

Add the package to your `pubspec.yaml`.

```yaml
dependencies:
  pagination_helper: ^2.0.2
```

```bash
flutter pub get
```

```dart
import 'package:pagination_helper/pagination_helper.dart';
```

Version 2 requires Flutter 3.50.3 or newer and Dart 3.14.3 or newer
(below 4.0.0). Pub resolves the package's dependencies automatically.

## Paginated list

Pass the current items, loading state, and a callback that fetches the next
page. Supply `onRefresh` to enable pull-to-refresh.

```dart
PaginatedListView<Product>(
  items: state.products,
  isLoadingMore: state.isLoadingMore,
  onLoadMore: cubit.loadMore,
  onRefresh: cubit.refresh,
  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)
```

The view calls `onLoadMore` near the end of the scroll range. Update
`isLoadingMore` while fetching and provide the updated items when the
request completes.

## Paginated grid

Set `crossAxisCount` to choose the number of columns.

```dart
PaginatedGridView<Product>(
  items: state.products,
  isLoadingMore: state.isLoadingMore,
  crossAxisCount: 2,
  childAspectRatio: 0.75,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  padding: const EdgeInsets.all(16),
  onLoadMore: cubit.loadMore,
  onRefresh: cubit.refresh,
  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)
```

## Fetching pages with PaginationMixin

Add the mixin to your state holder. This example uses a Cubit and an
offset-based API. It assumes the first page and total have already been
loaded into `state.data`.

```dart
class ProductCubit extends Cubit<ProductState>
    with PaginationMixin {
  ProductCubit(this.api) : super(ProductState.initial());

  final ProductApi api;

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
      limit: 20,
    );
  }
}
```

The mixin skips requests while loading or when the item count reaches the
total. It reports failures through `updateState` and the optional
`onError` callback. Load the first page separately if the total is unknown.

### Page-number APIs

Use `loadMoreWithPage` with the same callbacks when the API expects a
one-based page number. Pass `nextPage` if the item count cannot reliably
identify the next page, for example when pages have varying sizes.

## Widget options

Both views support `loadingWidget`, `showLoadingIndicator`,
`scrollController`, `loadMoreThreshold`, `padding`, `physics`, and
`shrinkWrap`. The default threshold is 200 logical pixels. Omit
`onRefresh` to disable pull-to-refresh.

## Code screenshots

These screenshots show an application-specific integration. The examples
above show the current package API.

![List view integration code](assets/screenshots/code1.png)

<details>
<summary>Cubit and pagination logic</summary>

![Cubit pagination code](assets/screenshots/code2.png)

</details>

<details>
<summary>State model</summary>

![State model code](assets/screenshots/code3.png)

</details>

## Run the example

```bash
cd example
flutter pub get
flutter run -d chrome
```

Follow the [step by step tutorial](doc/tutorial.md) for the state model,
ViewModel and UI page.

See the [example source](https://github.com/munawerdev/pagination_helper/tree/main/example)
and [API documentation](https://pub.dev/documentation/pagination_helper/latest/).

## License

[MIT](LICENSE)
