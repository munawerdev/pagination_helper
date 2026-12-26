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
