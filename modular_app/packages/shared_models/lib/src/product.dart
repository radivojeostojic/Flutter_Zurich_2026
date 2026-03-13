class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final double? discountPercent;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.discountPercent,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        price: (json['price'] as num).toDouble(),
        imageUrl: json['image_url'] as String,
        category: json['category'] as String,
        discountPercent: json['discount_percent'] as double?,
      );

  double get effectivePrice =>
      discountPercent != null ? price * (1 - discountPercent! / 100) : price;
}
