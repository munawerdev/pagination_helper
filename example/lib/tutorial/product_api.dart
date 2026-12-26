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
