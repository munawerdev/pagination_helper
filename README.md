# pagination_helper

**Infinite scrolling and pagination for Flutter — without coupling your app to a state management solution.**

`pagination_helper` provides reusable paginated list and grid widgets, plus a pagination mixin for fetching and merging pages. Keep your existing architecture, API client, and state management.

[![pub package](https://img.shields.io/pub/v/pagination_helper.svg)](https://pub.dev/packages/pagination_helper)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50.3%2B-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.3%2B-0175C2?logo=dart)](https://dart.dev)

[Documentation](https://pub.dev/documentation/pagination_helper/latest/) · [Example](https://github.com/munawerdev/pagination_helper/tree/main/example) · [Report an issue](https://github.com/munawerdev/pagination_helper/issues)

---

## Why pagination_helper?

Pagination is common in Flutter applications, but implementing it repeatedly means writing and maintaining the same infrastructure:

- Detecting when a user approaches the end of a list.
- Triggering the next API request.
- Preventing duplicate requests while loading.
- Managing and merging previously loaded items.
- Displaying loading indicators.
- Supporting pull-to-refresh.
- Handling empty results and pagination completion.

`pagination_helper` provides reusable scrolling widgets and optional pagination logic so you can focus on your application features instead of rebuilding this infrastructure.

## What you get

| Component              | Responsibility                                                 |
| ---------------------- | -------------------------------------------------------------- |
| `PaginatedListView<T>` | Infinite scrolling for lists                                   |
| `PaginatedGridView<T>` | Infinite scrolling for grids                                   |
| `PaginationMixin`      | Fetching pages, merging data and managing pagination callbacks |

**State management independent**

Use your existing Cubit, Bloc, ChangeNotifier, Provider, Riverpod, GetX, or `setState` implementation.

**Flexible pagination**

Supports offset-based and page-number pagination through the mixin. The widgets can also work with your own pagination implementation.

**Customizable UI**

Configure loading indicators, scroll thresholds, padding, physics, separators and more.

## How it works

The package separates UI scrolling from data fetching.

```text
             Your Flutter Application
                       |
              State Management
                       |
                 ViewModel
                       |
                 API Client
                       |
                  Backend
                       |
              Paginated Response
                       |
                Update State
                       |
             PaginatedListView
                       |
               Infinite Scroll
```

The package does not own your API client, application state, models, or repositories.

You decide how data is fetched and stored. The package handles the reusable pagination infrastructure.

---

## Installation

Add the dependency:

```bash
flutter pub add pagination_helper
```

Or add it manually:

```yaml
dependencies:
  pagination_helper: ^2.1.1
```

Import the package:

```dart
import 'package:pagination_helper/pagination_helper.dart';
```

**Requirements**

- Flutter: `>=3.50.3`
- Dart: `>=3.14.3 <4.0.0`

---

## Choose your integration

There are two ways to use this package.

### Option 1 — Use the widgets only

Already have pagination logic in your Cubit, ViewModel, Controller or Notifier?

You don't need `PaginationMixin`.

Simply provide your existing items, loading state and callbacks.

```dart
PaginatedListView<Product>(
  items: state.products,
  isLoadingMore: state.isLoadingMore,
  hasMore: state.hasMore,
  onLoadMore: viewModel.loadMore,
  onRefresh: viewModel.refresh,
  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)
```

You control all fetching and state updates.

### Option 2 — Use widgets + PaginationMixin

Want reusable pagination logic as well?

Add `PaginationMixin` to your state holder and use `loadMoreData()` to fetch and merge pages.

This is the approach demonstrated in the following tutorial.

---

# Step-by-step integration

Let's implement a product listing using:

- A product model.
- A paginated API response.
- A state model.
- A ViewModel.
- A Flutter UI page.

This example uses `ChangeNotifier` to demonstrate that the package isn't tied to Bloc or Cubit.

The same widget integration works with your preferred state management.

## Project structure

A simple feature structure:

```text
lib/
└── features/
    └── products/
        ├── models/
        │   └── product.dart
        ├── state/
        │   └── product_state.dart
        ├── services/
        │   └── product_api.dart
        ├── viewmodels/
        │   └── product_view_model.dart
        └── views/
            └── products_screen.dart
```

### Step 1 — Create the product model

Create `product.dart`.

```dart
class Product {
  const Product({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;
}
```

Create a response model that holds the current page's items and the total available count.

```dart
class ProductBatch {
  const ProductBatch({
    required this.items,
    required this.total,
  });

  final List<Product> items;
  final int total;
}
```

### Step 2 — Create the state model

Create `product_state.dart`.

Your UI needs to distinguish initial loading from loading additional pages.

```dart
import 'product.dart';

enum ProductFailure {
  refresh,
  loadMore,
}

class ProductState {
  const ProductState({
    this.data = const ProductBatch(
      items: [],
      total: 0,
    ),
    this.isLoading = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final ProductBatch data;
  final bool isLoading;
  final bool isLoadingMore;
  final ProductFailure? failure;

  bool get hasMore => data.items.length < data.total;

  bool get isBusy => isLoading || isLoadingMore;
}
```

**Why separate loading states?**

- `isLoading`: First-page loading or refreshing.
- `isLoadingMore`: Fetching additional items.
- `failure`: Identifies which operation failed so the UI can offer the correct retry action.
- `hasMore`: Determines whether additional items are available.

### Step 3 — Create your API client

Create `product_api.dart`.

Your API client should return the current page and the total available items.

```dart
import '../models/product.dart';

abstract class ProductApi {
  Future<ProductBatch> fetch({
    required int offset,
    required int limit,
  });
}
```

Implement this contract using Dio, Retrofit, http, or your existing API service.

For example, an offset-based backend might accept:

```text
GET /products?skip=0&limit=20
GET /products?skip=20&limit=20
GET /products?skip=40&limit=20
```

The response should be mapped into `ProductBatch`.

### Step 4 — Implement pagination in your ViewModel

Create `product_view_model.dart`.

This is where `PaginationMixin` handles the reusable pagination workflow.

```dart
import 'package:flutter/foundation.dart';
import 'package:pagination_helper/pagination_helper.dart';

import '../models/product.dart';
import '../services/product_api.dart';
import '../state/product_state.dart';

class ProductViewModel extends ChangeNotifier
    with PaginationMixin {
  ProductViewModel(this.api);

  final ProductApi api;

  static const int pageSize = 20;

  ProductState _state = const ProductState();

  ProductState get state => _state;

  bool _disposed = false;

  void _setState(ProductState value) {
    if (_disposed) return;

    _state = value;
    notifyListeners();
  }

  /// Load the first page or refresh the list.
  Future<void> refresh() async {
    if (_disposed || state.isBusy) return;

    _setState(
      ProductState(
        data: state.data,
        isLoading: true,
      ),
    );

    try {
      final firstPage = await api.fetch(
        offset: 0,
        limit: pageSize,
      );

      _setState(ProductState(data: firstPage));
    } catch (_) {
      _setState(
        ProductState(
          data: state.data,
          failure: ProductFailure.refresh,
        ),
      );
    }
  }

  /// Fetch and append the next page.
  Future<void> loadMore() async {
    if (_disposed || state.isBusy || !state.hasMore) return;

    await loadMoreData<ProductBatch>(
      currentData: state.data,
      isCurrentlyLoading: state.isBusy,
      limit: pageSize,

      fetchData: (offset, limit) {
        return api.fetch(
          offset: offset,
          limit: limit,
        );
      },

      mergeData: (current, incoming) {
        return ProductBatch(
          items: [
            ...current.items,
            ...incoming.items,
          ],
          total: incoming.total,
        );
      },

      getCurrentCount: (data) => data.items.length,

      getTotalCount: (data) => data.total,

      updateState: (loading, data, error) {
        _setState(
          ProductState(
            data: data ?? state.data,
            isLoadingMore: loading,
            failure: error == null
                ? null
                : ProductFailure.loadMore,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
```

**What does PaginationMixin handle?**

1. Calculates the next offset using the current item count.
2. Calls your API through `fetchData`.
3. Merges the incoming response with existing data.
4. Prevents overlapping pagination requests.
5. Checks the current item count against the total.
6. Reports loading, success and failure through `updateState`.

You still own the first-page request and refresh behavior.

### Step 5 — Connect the ViewModel to your UI

Create `products_screen.dart`.

Use `ListenableBuilder` to rebuild your UI when the ViewModel updates.

```dart
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductViewModel viewModel;

  @override
  void initState() {
    super.initState();

    viewModel = ProductViewModel(
      DemoProductApi(),
    )..refresh();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final state = viewModel.state;

        if (state.data.items.isEmpty) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.failure != null) {
            return Center(
              child: FilledButton(
                onPressed: viewModel.refresh,
                child: const Text('Retry'),
              ),
            );
          }

          return Center(
            child: TextButton(
              onPressed: viewModel.refresh,
              child: const Text('Load products'),
            ),
          );
        }

        return PaginatedListView<Product>(
          items: state.data.items,
          isLoadingMore: state.isLoadingMore,

          hasMore: state.hasMore &&
              !state.isLoading &&
              state.failure == null,

          onLoadMore: viewModel.loadMore,
          onRefresh: viewModel.refresh,

          padding: const EdgeInsets.all(16),

          itemBuilder: (context, product, index) {
            return ListTile(
              title: Text(product.name),
              subtitle: Text('Product #${product.id}'),
            );
          },
        );
      },
    );
  }
}
```

If you use Flutter's Material UI components in this example, use the appropriate Material package for your Flutter SDK.

**That's it!** Your application now has an integrated paginated product list.

### Step 6 — Understand the complete flow

```text
User opens ProductsScreen
          |
          v
ViewModel.refresh()
          |
          v
API fetches first page
          |
          v
ProductState updated
          |
          v
ListenableBuilder rebuilds
          |
          v
PaginatedListView displays items
          |
          v
User scrolls near the bottom
          |
          v
onLoadMore()
          |
          v
PaginationMixin.loadMoreData()
          |
          v
API fetches next page
          |
          v
Existing + incoming items merged
          |
          v
State updated and UI rebuilt
```

---

## Paginated grid

Already implemented the list?

You don't need to change your ViewModel or state model.

Replace `PaginatedListView` with `PaginatedGridView`.

```dart
PaginatedGridView<Product>(
  items: state.data.items,
  isLoadingMore: state.isLoadingMore,

  hasMore: state.hasMore &&
      !state.isLoading &&
      state.failure == null,

  crossAxisCount: 2,
  childAspectRatio: 0.75,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,

  padding: const EdgeInsets.all(16),

  onLoadMore: viewModel.loadMore,
  onRefresh: viewModel.refresh,

  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)
```

Same pagination logic. Different layout.

---

## Other state management solutions

`PaginationMixin` does not depend on a particular state management framework.

You can use it with:

| State management          | Integration                              |
| ------------------------- | ---------------------------------------- |
| Flutter Bloc / Cubit      | `emit(state.copyWith(...))`              |
| Provider / ChangeNotifier | Update fields and `notifyListeners()`    |
| Riverpod                  | Update your notifier state               |
| GetX                      | Update reactive values                   |
| setState                  | Update fields inside `setState()`        |
| Custom ViewModel          | Implement your own state update callback |

The important part is implementing `updateState` so that your UI receives the latest loading state and data.

---

## Pagination strategies

### 1. Offset-based pagination

Use `loadMoreData()` when your backend accepts an offset and limit.

```dart
await loadMoreData<ProductBatch>(
  fetchData: (offset, limit) {
    return api.fetch(
      offset: offset,
      limit: limit,
    );
  },

  // Add mergeData, count callbacks,
  // updateState and currentData here.
);
```

Example:

```text
Page 1: offset = 0,  limit = 20
Page 2: offset = 20, limit = 20
Page 3: offset = 40, limit = 20
```

### 2. Page-number pagination

Use `loadMoreWithPage()` when your backend expects a page number.

```dart
await loadMoreWithPage<ProductBatch>(
  fetchData: (page, limit) {
    return api.fetchByPage(
      page: page,
      limit: limit,
    );
  },

  // Supply the same state and merge callbacks
  // used by loadMoreData().
);
```

Page numbering starts at 1. Use `nextPage` when the next page cannot reliably be derived from the item count.

### 3. Custom cursor-based pagination

If your API uses continuation tokens or cursors, you can keep that logic in your ViewModel and pass the resulting items and loading state to the widgets.

The UI widgets do not require `PaginationMixin`.

---

## Widget customization

Both `PaginatedListView` and `PaginatedGridView` support configurable scrolling and loading behavior.

| Parameter              | Description                                                          |
| ---------------------- | -------------------------------------------------------------------- |
| `items`                | Current items to display                                             |
| `isLoadingMore`        | Whether another page is loading                                      |
| `hasMore`              | Whether another page is available                                    |
| `onLoadMore`           | Callback for fetching additional items                               |
| `onRefresh`            | Optional pull-to-refresh callback                                    |
| `loadingWidget`        | Custom pagination loading widget                                     |
| `showLoadingIndicator` | Show or hide the loading indicator                                   |
| `scrollController`     | Optional external scroll controller                                  |
| `loadMoreThreshold`    | Distance from the end to trigger loading; default 200 logical pixels |
| `padding`              | Scroll view padding                                                  |
| `physics`              | Scroll physics                                                       |
| `shrinkWrap`           | Configure scroll view shrink wrapping                                |

`PaginatedGridView` additionally supports:

| Parameter          | Description            |
| ------------------ | ---------------------- |
| `crossAxisCount`   | Number of grid columns |
| `childAspectRatio` | Grid item aspect ratio |
| `crossAxisSpacing` | Horizontal spacing     |
| `mainAxisSpacing`  | Vertical spacing       |

Omit `onRefresh` if pull-to-refresh is not needed.

---

## Run the example

Clone the repository:

```bash
git clone https://github.com/munawerdev/pagination_helper.git

cd pagination_helper/example

flutter pub get
```

Run the interactive showcase:

```bash
flutter run -d chrome
```

Run the complete step-by-step tutorial:

```bash
flutter run -d chrome -t lib/main_tutorial.dart
```

The example includes an interactive showcase and a complete product pagination tutorial.

## Documentation and resources

- [Complete integration tutorial](doc/tutorial.md)
- [Example application](https://github.com/munawerdev/pagination_helper/tree/main/example)
- [API reference](https://pub.dev/documentation/pagination_helper/latest/)
- [Changelog](CHANGELOG.md)
- [Report a bug or request a feature](https://github.com/munawerdev/pagination_helper/issues)

## Contributing

Contributions, bug reports and suggestions are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Implement and test your changes.
4. Open a pull request.

## License

Distributed under the MIT License. See [LICENSE](LICENSE).

---

**Built by [Munawer](https://github.com/munawerdev)**

If `pagination_helper` helps your Flutter projects, consider giving the repository a star.
