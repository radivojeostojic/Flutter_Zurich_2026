import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_models/shared_models.dart';
import '../domain/cart_repository.dart';

class CartBloc extends Cubit<CartState> {
  final CartRepository _repository;
  late final StreamSubscription<List<CartItem>> _subscription;

  CartBloc({required CartRepository repository})
      : _repository = repository,
        super(CartState(items: repository.currentItems, total: repository.total)) {
    _subscription = _repository.cartStream.listen((items) {
      emit(CartState(items: items, total: _repository.total));
    });
  }

  Future<void> removeItem(String productId) =>
      _repository.removeItem(productId);

  Future<void> updateQuantity(String productId, int quantity) =>
      _repository.updateQuantity(productId, quantity);

  Future<void> checkout() => _repository.clear();

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}

class CartState {
  final List<CartItem> items;
  final double total;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  const CartState({required this.items, required this.total});
}
