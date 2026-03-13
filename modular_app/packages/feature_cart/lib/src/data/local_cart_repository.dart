import 'dart:async';
import 'package:shared_models/shared_models.dart';
import '../domain/cart_repository.dart';

/// Concrete cart implementation — reactive, testable.
/// Replaces the old static List<Product> global state.
class LocalCartRepository implements CartRepository {
  final _items = <String, CartItem>{};
  final _controller = StreamController<List<CartItem>>.broadcast();

  @override
  Stream<List<CartItem>> get cartStream => _controller.stream;

  @override
  List<CartItem> get currentItems => _items.values.toList();

  @override
  double get total =>
      _items.values.fold(0, (sum, item) => sum + item.total);

  @override
  Future<void> addItem(Product product) async {
    if (_items.containsKey(product.id)) {
      final existing = _items[product.id]!;
      _items[product.id] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      _items[product.id] = CartItem(product: product);
    }
    _notify();
  }

  @override
  Future<void> removeItem(String productId) async {
    _items.remove(productId);
    _notify();
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    if (!_items.containsKey(productId)) return;
    if (quantity <= 0) {
      _items.remove(productId);
    } else {
      _items[productId] = _items[productId]!.copyWith(quantity: quantity);
    }
    _notify();
  }

  @override
  Future<void> clear() async {
    _items.clear();
    _notify();
  }

  void _notify() => _controller.add(currentItems);
}
