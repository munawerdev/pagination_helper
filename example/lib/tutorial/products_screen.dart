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
