import 'cart_item.dart';

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        items: (json['items'] as List)
            .map((j) => CartItem.fromJson(j as Map<String, dynamic>))
            .toList(),
        total: (json['total'] as num).toDouble(),
        status: OrderStatus.values.byName(json['status'] as String),
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

enum OrderStatus { pending, paid, shipped, delivered }
