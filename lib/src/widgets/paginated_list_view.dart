import 'package:material_ui/material_ui.dart';

/// A reusable paginated list view widget that handles infinite scrolling
/// and loading more functionality automatically.
///
/// Usage:
/// ```dart
/// PaginatedListView<T>(
///   items: data.items,
///   isLoadingMore: state.isLoadingMore,
///   onRefresh: () => cubit.refresh(),
///   onLoadMore: () => cubit.loadMore(),
///   itemBuilder: (context, item, index) => YourItemWidget(item: item),
///   loadingWidget: const CircularProgressIndicator(),
/// )
/// ```
class PaginatedListView<T> extends StatefulWidget {
  /// List of items to display
  final List<T> items;

  /// Whether currently loading more items
  final bool isLoadingMore;

  /// Whether another page can be requested. Set to false when paging ends.
  final bool hasMore;

  /// Callback when more items should be loaded
  final VoidCallback onLoadMore;

  /// Callback when list is refreshed (pull to refresh)
  final Future<void> Function()? onRefresh;

  /// Builder for individual list items
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Widget to show at bottom when loading more
  final Widget? loadingWidget;

  /// Scroll controller for the list (optional)
  final ScrollController? scrollController;

  /// Threshold distance from bottom to trigger load more (default: 200)
  final double loadMoreThreshold;

  /// Whether to show loading indicator at bottom
  final bool showLoadingIndicator;

  /// Padding around the list
  final EdgeInsetsGeometry? padding;

  /// Physics for the scroll view
  final ScrollPhysics? physics;

  /// Whether the list should shrink wrap
  final bool shrinkWrap;

  /// Creates a paginated [ListView] that automatically triggers [onLoadMore]
  /// as the user scrolls near the bottom. Use [items] with [itemBuilder] to
  /// render your list, and control loading state with [isLoadingMore].
  ///
  /// Optionally provide [onRefresh] to enable pull-to-refresh, customize the
  /// threshold with [loadMoreThreshold], and pass a [loadingWidget] to display
  /// at the bottom while more data is loading.
  const PaginatedListView({
    super.key,
    required this.items,
    required this.isLoadingMore,
    required this.itemBuilder,
    required this.onLoadMore,
    this.hasMore = true,
    this.onRefresh,
    this.loadingWidget,
    this.scrollController,
    this.loadMoreThreshold = 200.0,
    this.showLoadingIndicator = true,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
  });

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  late ScrollController _scrollController;
  bool _hasTriggeredLoadMore = false;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    _attachController();
    _scheduleExtentCheck();
  }

  void _attachController() {
    _ownsController = widget.scrollController == null;
    _scrollController = widget.scrollController ?? ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _detachController() {
    _scrollController.removeListener(_onScroll);
    if (_ownsController) {
      _scrollController.dispose();
    }
  }

  @override
  void didUpdateWidget(covariant PaginatedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      _detachController();
      _attachController();
      _hasTriggeredLoadMore = false;
      _scheduleExtentCheck();
    }
    if ((oldWidget.isLoadingMore && !widget.isLoadingMore) ||
        oldWidget.hasMore != widget.hasMore ||
        oldWidget.items.length != widget.items.length) {
      _hasTriggeredLoadMore = false;
    }
    if (oldWidget.items.length != widget.items.length ||
        (!oldWidget.hasMore && widget.hasMore)) {
      _scheduleExtentCheck();
    }
  }

  void _scheduleExtentCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.items.isNotEmpty) {
        _onScroll();
      }
    });
  }

  @override
  void dispose() {
    _detachController();
    super.dispose();
  }

  void _onScroll() {
    if (!widget.hasMore ||
        widget.items.isEmpty ||
        !_scrollController.hasClients ||
        _scrollController.positions.length != 1 ||
        !_scrollController.position.hasContentDimensions) {
      return;
    }
    if (_scrollController.position.extentAfter <= widget.loadMoreThreshold) {
      if (!widget.isLoadingMore && !_hasTriggeredLoadMore) {
        _hasTriggeredLoadMore = true;
        widget.onLoadMore();
      }
    } else {
      _hasTriggeredLoadMore = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemCount =
        widget.items.length +
        (widget.showLoadingIndicator && widget.isLoadingMore ? 1 : 0);

    final scrollView = ListView.builder(
      controller: _scrollController,
      padding: widget.padding,
      physics:
          widget.physics ??
          (widget.onRefresh != null
              ? const AlwaysScrollableScrollPhysics()
              : null),
      shrinkWrap: widget.shrinkWrap,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= widget.items.length) {
          // Show loading indicator at bottom
          return widget.loadingWidget ??
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
              );
        }

        return widget.itemBuilder(context, widget.items[index], index);
      },
    );
    final onRefresh = widget.onRefresh;
    if (onRefresh == null) return scrollView;
    return RefreshIndicator.adaptive(onRefresh: onRefresh, child: scrollView);
  }
}
