class Product {
  final int id;
  final String name;
  final int price;
  final String image;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      price: json['price'] as int,
      image: json['image'] as String,
      category: json['category'] as String? ?? 'Coffee',
    );
  }
}
