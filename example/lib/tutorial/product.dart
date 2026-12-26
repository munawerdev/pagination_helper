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
