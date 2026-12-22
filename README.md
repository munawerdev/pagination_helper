![Pagination Helper — Flutter list and grid pagination](https://raw.githubusercontent.com/munawerdev/pagination_helper/main/assets/docs/cover.png)

# Pagination Helper

**Build smooth infinite scrolling in Flutter with reusable list and grid widgets.** Connect your existing state management to offset or page-based fetching.

[![pub package](https://img.shields.io/pub/v/pagination_helper.svg)](https://pub.dev/packages/pagination_helper)
[![Flutter](https://img.shields.io/badge/Flutter-3.50.3%2B-02569B)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## Why Pagination Helper?

![Three pagination problems and the corresponding widgets and mixin](https://raw.githubusercontent.com/munawerdev/pagination_helper/main/assets/docs/problem-solution.png)

| When your app needs | Use |
| --- | --- |
| Automatic loading near the end of a list | `PaginatedListView` |
| A responsive grid with pagination | `PaginatedGridView` |
| Offset or page fetching with loading and error callbacks | `PaginationMixin` |

## See it in action

![Live grid demo with illustrated cards, list and grid controls, and loading progress](https://raw.githubusercontent.com/munawerdev/pagination_helper/main/assets/docs/live-demo.png)

The example lets you switch between list and grid, load another page, refresh, and retry a simulated failure.

<details>
<summary>View the showcase overview</summary>

![Showcase overview with the pagination hero and problem cards](https://raw.githubusercontent.com/munawerdev/pagination_helper/main/assets/docs/overview.png)

</details>

## Getting started

### 1. Install

```yaml
dependencies:
  pagination_helper: ^2.0.1
  material_ui: ^1.14.0
```

```bash
flutter pub get
```

Import the package and use `package:material_ui/material_ui.dart` for your app's Material widgets and theme.

```dart
import 'package:pagination_helper/pagination_helper.dart';
```

### 2. Display a list

```dart
PaginatedListView<Product>(
  items: products,
  isLoadingMore: isLoadingMore,
  onLoadMore: loadMore,
  onRefresh: refresh,
  itemBuilder: (context, product, index) => ProductCard(product: product),
)
```

For a grid, replace the view with `PaginatedGridView<Product>` and set `crossAxisCount`. Both views support custom loading widgets, scroll controllers, padding, physics, and a configurable `loadMoreThreshold`.

### 3. Connect your data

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

This example assumes the first page and total are already available. Load the first page separately when the total is unknown. Use `loadMoreWithPage` for a one-based page API and pass `nextPage` when the item count cannot identify the next page.

## Explore the example

```bash
cd example
flutter pub get
flutter run -d chrome
```

## Requirements

- Flutter 3.50.3 or newer
- Dart 3.14.3 or newer, below 4.0.0

## License

MIT. See [LICENSE](LICENSE).
