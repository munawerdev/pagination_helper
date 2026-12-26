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
