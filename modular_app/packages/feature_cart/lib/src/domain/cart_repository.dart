import 'package:shared_models/shared_models.dart';

/// Abstract cart repository — no more static List<Product>.
/// State changes are observable via streams.
abstract class CartRepository {
  Stream<List<CartItem>> get cartStream;
  List<CartItem> get currentItems;
  double get total;

  Future<void> addItem(Product product);
  Future<void> removeItem(String productId);
  Future<void> updateQuantity(String productId, int quantity);
  Future<void> clear();
}
