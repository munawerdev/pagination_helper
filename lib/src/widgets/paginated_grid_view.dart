import 'package:material_ui/material_ui.dart';

/// A paginated grid view widget for displaying items in a grid layout
///
/// Usage:
/// ```dart
/// PaginatedGridView<T>(
///   items: data.items,
///   isLoadingMore: state.isLoadingMore,
///   onRefresh: () => cubit.refresh(),
///   onLoadMore: () => cubit.loadMore(),
///   itemBuilder: (context, item, index) => YourItemWidget(item: item),
///   loadingWidget: const CircularProgressIndicator(),
/// )
/// ```

class PaginatedGridView<T> extends StatefulWidget {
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

  /// Builder for individual grid items
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Number of cross-axis items
  final int crossAxisCount;

  /// Ratio of cross-axis to main-axis extent
  final double childAspectRatio;

  /// Spacing between children
  final double crossAxisSpacing;

  /// Spacing between children in main axis
  final double mainAxisSpacing;

  /// Widget to show at bottom when loading more
  final Widget? loadingWidget;

  /// Scroll controller for the grid (optional)
  final ScrollController? scrollController;

  /// Threshold distance from bottom to trigger load more (default: 200)
  final double loadMoreThreshold;

  /// Whether to show loading indicator at bottom
  final bool showLoadingIndicator;

  /// Padding around the grid
  final EdgeInsetsGeometry? padding;

  /// Physics for the scroll view
  final ScrollPhysics? physics;

  /// Whether the grid should shrink wrap
  final bool shrinkWrap;

  /// Creates a paginated [GridView] that automatically triggers [onLoadMore]
  /// when the user approaches the bottom of the grid. Provide [items] with
  /// [itemBuilder] to render grid tiles and control loading with
  /// [isLoadingMore].
  ///
  /// Configure layout with [crossAxisCount], [childAspectRatio],
  /// [crossAxisSpacing], and [mainAxisSpacing]. Optionally enable
  /// pull-to-refresh via [onRefresh], and customize the bottom loading
  /// indicator using [loadingWidget].
  const PaginatedGridView({
    super.key,
    required this.items,
    required this.isLoadingMore,
    required this.itemBuilder,
    required this.crossAxisCount,
    required this.onLoadMore,
    this.hasMore = true,
    this.onRefresh,
    this.childAspectRatio = 1.0,
    this.crossAxisSpacing = 0.0,
    this.mainAxisSpacing = 0.0,
    this.loadingWidget,
    this.scrollController,
    this.loadMoreThreshold = 200.0,
    this.showLoadingIndicator = true,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
  });

  @override
  State<PaginatedGridView<T>> createState() => _PaginatedGridViewState<T>();
}

class _PaginatedGridViewState<T> extends State<PaginatedGridView<T>> {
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
  void didUpdateWidget(covariant PaginatedGridView<T> oldWidget) {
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

    final scrollView = GridView.builder(
      controller: _scrollController,
      padding: widget.padding,
      physics:
          widget.physics ??
          (widget.onRefresh != null
              ? const AlwaysScrollableScrollPhysics()
              : null),
      shrinkWrap: widget.shrinkWrap,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        childAspectRatio: widget.childAspectRatio,
        crossAxisSpacing: widget.crossAxisSpacing,
        mainAxisSpacing: widget.mainAxisSpacing,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= widget.items.length) {
          // Show loading indicator at bottom
          return widget.loadingWidget ??
              const Center(child: CircularProgressIndicator.adaptive());
        }

        return widget.itemBuilder(context, widget.items[index], index);
      },
    );
    final onRefresh = widget.onRefresh;
    if (onRefresh == null) return scrollView;
    return RefreshIndicator.adaptive(onRefresh: onRefresh, child: scrollView);
  }
}
