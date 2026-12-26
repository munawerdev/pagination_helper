# Product pagination tutorial

Build a product feed with a state model, a ChangeNotifier ViewModel and a Flutter screen. The complete example uses a local API.

## Step by step guide

The following files form the runnable tutorial in `example/lib/tutorial` and
`example/lib/main_tutorial.dart`. Create the files under your app's `lib`
directory and adjust the import paths if you use a different layout.

### 1. Install the package

```bash
flutter pub add pagination_helper
```

Version 2 requires Flutter 3.50.3 or newer and Dart 3.14.3 or newer, below
4.0.0. The package uses `material_ui` for Material widgets. Add it to your app
if you use the UI code below.

```bash
flutter pub add material_ui
```

See the [Flutter Material migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui) for apps using `flutter/material.dart`.

### 2. Create the product model

Create [product.dart](../example/lib/tutorial/product.dart). `ProductBatch`
contains the items returned by the API and the total number of products.

```dart
class Product {
  const Product({required this.id, required this.name});

  final int id;
  final String name;
}

class ProductBatch {
  const ProductBatch({required this.items, required this.total});

  final List<Product> items;
  final int total;
}
```

### 3. Create the state model

Create [product_state.dart](../example/lib/tutorial/product_state.dart).
The UI reads this state. The ViewModel replaces it when a request starts or
finishes. `isLoading` covers the first page and refresh. `isLoadingMore`
covers later pages. `failure` identifies which action to retry.

```dart
import 'product.dart';

enum ProductFailure { refresh, loadMore }

class ProductState {
  const ProductState({
    this.data = const ProductBatch(items: [], total: 0),
    this.isLoading = false,
    this.isLoadingMore = false,
    this.failure,
  });

  final ProductBatch data;

  /// The first page or a refresh is loading.
  final bool isLoading;

  /// A later page is loading.
  final bool isLoadingMore;

  final ProductFailure? failure;

  bool get hasMore => data.items.length < data.total;
  bool get isBusy => isLoading || isLoadingMore;
}
```

### 4. Create the API client

Create [product_api.dart](../example/lib/tutorial/product_api.dart). This local
implementation makes the example runnable without a server. Replace
`DemoProductApi.fetch` with your HTTP request and map the response to
`ProductBatch`. Throw an exception when the request fails.

```dart
import 'dart:math';

import 'product.dart';

abstract class ProductApi {
  Future<ProductBatch> fetch({required int offset, required int limit});
}

/// Local data for the tutorial. Replace this with your HTTP client.
class DemoProductApi implements ProductApi {
  @override
  Future<ProductBatch> fetch({required int offset, required int limit}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    const total = 60;
    final count = min(limit, max(0, total - offset));
    return ProductBatch(
      items: List.generate(count, (index) {
        final id = offset + index + 1;
        return Product(id: id, name: 'Product $id');
      }),
      total: total,
    );
  }
}
```

### 5. Create the ViewModel

Create [product_view_model.dart](../example/lib/tutorial/product_view_model.dart).
`refresh` loads the first page and replaces the current items. `loadMore`
uses `loadMoreData` to fetch at the current item count and append the result.
The mixin calls `updateState` when loading starts, succeeds or fails.
The ViewModel prevents overlapping requests and ignores results after disposal.

```dart
import 'package:flutter/foundation.dart';
import 'package:pagination_helper/pagination_helper.dart';

import 'product.dart';
import 'product_api.dart';
import 'product_state.dart';

class ProductViewModel extends ChangeNotifier with PaginationMixin {
  ProductViewModel(this.api);

  final ProductApi api;
  static const pageSize = 20;
  ProductState _state = const ProductState();
  ProductState get state => _state;
  bool _disposed = false;

  void _setState(ProductState value) {
    if (_disposed) return;
    _state = value;
    notifyListeners();
  }

  /// Load the first page, or replace the current list on refresh.
  Future<void> refresh() async {
    if (_disposed || state.isBusy) return;
    _setState(ProductState(data: state.data, isLoading: true));
    try {
      final firstPage = await api.fetch(offset: 0, limit: pageSize);
      _setState(ProductState(data: firstPage));
    } catch (_) {
      _setState(
        ProductState(data: state.data, failure: ProductFailure.refresh),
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
      fetchData: (offset, limit) => api.fetch(offset: offset, limit: limit),
      mergeData: (current, incoming) => ProductBatch(
        items: [...current.items, ...incoming.items],
        total: incoming.total,
      ),
      getCurrentCount: (data) => data.items.length,
      getTotalCount: (data) => data.total,
      updateState: (loading, data, error) {
        _setState(
          ProductState(
            data: data ?? state.data,
            isLoadingMore: loading,
            failure: error == null ? null : ProductFailure.loadMore,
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

### 6. Connect the UI page

Create [products_screen.dart](../example/lib/tutorial/products_screen.dart).
The page owns the ViewModel and listens for state changes with
`ListenableBuilder`. It shows the first loading indicator, an empty state or
a retry button when there are no items. Once items arrive,
`PaginatedListView` handles the scroll trigger and pull-to-refresh.

The page sets `hasMore` to false during refresh or after a failure. This
prevents automatic requests while the user decides whether to retry.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:pagination_helper/pagination_helper.dart';

import 'product.dart';
import 'product_api.dart';
import 'product_state.dart';
import 'product_view_model.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductViewModel model;

  @override
  void initState() {
    super.initState();
    model = ProductViewModel(DemoProductApi())..refresh();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: ListenableBuilder(
        listenable: model,
        builder: (context, child) {
          final state = model.state;
          if (state.data.items.isEmpty) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.failure != null) {
              return Center(
                child: FilledButton(
                  onPressed: model.refresh,
                  child: const Text('Could not load products. Retry'),
                ),
              );
            }
            return Center(
              child: TextButton(
                onPressed: model.refresh,
                child: const Text('No products. Refresh'),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: PaginatedListView<Product>(
                  items: state.data.items,
                  isLoadingMore: state.isLoadingMore,
                  hasMore:
                      state.hasMore &&
                      !state.isLoading &&
                      state.failure == null,
                  onLoadMore: model.loadMore,
                  onRefresh: model.refresh,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, product, index) => ListTile(
                    leading: CircleAvatar(child: Text('${product.id}')),
                    title: Text(product.name),
                  ),
                ),
              ),
              if (state.failure != null)
                SafeArea(
                  top: false,
                  child: TextButton(
                    onPressed: state.failure == ProductFailure.loadMore
                        ? model.loadMore
                        : model.refresh,
                    child: const Text('Request failed. Retry'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
```

### 7. Start the app

Create [main_tutorial.dart](../example/lib/main_tutorial.dart) and run it as your
entry point.

```dart
import 'package:material_ui/material_ui.dart';

import 'tutorial/products_screen.dart';

void main() => runApp(const TutorialApp());

class TutorialApp extends StatelessWidget {
  const TutorialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pagination tutorial',
      home: const ProductsScreen(),
    );
  }
}
```

## Switch to a grid

Keep the same state and ViewModel. Replace `PaginatedListView<Product>` in
the screen with `PaginatedGridView<Product>` and choose the column count.

```dart
PaginatedGridView<Product>(
  items: state.data.items,
  isLoadingMore: state.isLoadingMore,
  hasMore: state.hasMore && !state.isLoading && state.failure == null,
  crossAxisCount: 2,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  childAspectRatio: 1.4,
  padding: const EdgeInsets.all(12),
  onLoadMore: model.loadMore,
  onRefresh: model.refresh,
  itemBuilder: (context, product, index) => Card(
    child: Center(child: Text(product.name)),
  ),
)
```

## Other API styles

For APIs with one-based page numbers, use `loadMoreWithPage` in the
ViewModel. It accepts the same callbacks as `loadMoreData`, with an optional
`nextPage` when the item count cannot determine the next page.

For cursor APIs, keep the cursor in your ViewModel, fetch the next page in
your own callback and set `hasMore` from the response. The views work without
the mixin.

## Widget options

| Option | Behavior |
| --- | --- |
| `hasMore` | Enables the next-page callback. Defaults to true. |
| `loadMoreThreshold` | Distance from the end in logical pixels. Defaults to 200. |
| `loadingWidget` | Replaces the default progress indicator. In a grid it occupies one tile. |
| `showLoadingIndicator` | Controls the loading indicator. Defaults to true. |
| `scrollController` | Optional controller owned by the caller. |
| `padding`, `physics`, `shrinkWrap` | Configure the underlying scroll view. |
| `onRefresh` | Enables pull-to-refresh when supplied. |

Load the first page yourself. The views request more only when they already
have items. If you provide custom scroll physics, allow overscroll on short
content for pull-to-refresh to work there.

## Run the example

From the repository root, run the tutorial with the local package.

```bash
cd example
flutter pub get
flutter run -d chrome -t lib/main_tutorial.dart
```

For the interactive showcase with list and grid controls, run
`flutter run -d chrome` from the same directory.

![Interactive showcase grid](https://raw.githubusercontent.com/munawerdev/pagination_helper/main/assets/docs/live-demo.png)

[Example source](https://github.com/munawerdev/pagination_helper/tree/main/example) ·
[API reference](https://pub.dev/documentation/pagination_helper/latest/) ·
[Report an issue](https://github.com/munawerdev/pagination_helper/issues)

## License

[MIT](../LICENSE)
