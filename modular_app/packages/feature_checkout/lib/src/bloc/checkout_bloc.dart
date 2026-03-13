import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_models/shared_models.dart';
import 'dart:async';

/// Checkout BLoC — demonstrates cross-feature communication.
///
/// From the talk (Slide 29):
///   "Checkout consumes AuthStateProvider via DI.
///    CheckoutBloc receives an AuthStateProvider in its constructor —
///    injected by the DI container at startup.
///    Checkout never imports a single line from feature_auth.
///    It only knows about the abstract interface in core."
///
/// NOTE: This file imports from core_auth and core_network.
/// It does NOT import from feature_auth. That's the dependency rule.
class CheckoutBloc extends Cubit<CheckoutState> {
  final AuthStateProvider _authStateProvider;
  final ApiClient _apiClient;
  late final StreamSubscription<AuthState> _authSubscription;

  CheckoutBloc({
    required AuthStateProvider authStateProvider,
    required ApiClient apiClient,
  })  : _authStateProvider = authStateProvider,
        _apiClient = apiClient,
        super(const CheckoutInitial()) {
    // Listen for auth state changes in real-time.
    // "Token expires while someone is filling out their shipping address?
    //  The stream pushes unauthenticated, the bloc transitions to error."
    _authSubscription = _authStateProvider.authStateChanges.listen((authState) {
      if (authState == AuthState.unauthenticated && state is! CheckoutInitial) {
        emit(const CheckoutAuthExpired());
      }
    });
  }

  Future<void> processPayment({
    required List<CartItem> items,
    required ShippingAddress address,
  }) async {
    emit(const CheckoutProcessing());

    try {
      // Get a valid token — will refresh if expired
      final token = await _authStateProvider.getValidToken();

      await _apiClient.post(
        '/checkout',
        body: {
          'items': items.map((i) => {
                'product_id': i.product.id,
                'quantity': i.quantity,
              }).toList(),
          'total': items.fold<double>(0, (sum, i) => sum + i.total),
          'shipping_address': address.toJson(),
        },
        fromJson: (_) => null,
      );

      emit(const CheckoutSuccess());
    } on UnauthenticatedException {
      emit(const CheckoutAuthExpired());
    } on ApiException catch (e) {
      emit(CheckoutError('Payment failed: ${e.statusCode}'));
    } catch (e) {
      emit(CheckoutError('Payment error: $e'));
    }
  }

  @override
  Future<void> close() {
    _authSubscription.cancel();
    return super.close();
  }
}

// --- States ---

sealed class CheckoutState {
  const CheckoutState();
}

class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

class CheckoutProcessing extends CheckoutState {
  const CheckoutProcessing();
}

class CheckoutSuccess extends CheckoutState {
  const CheckoutSuccess();
}

class CheckoutAuthExpired extends CheckoutState {
  const CheckoutAuthExpired();
}

class CheckoutError extends CheckoutState {
  final String message;
  const CheckoutError(this.message);
}

// --- Value objects ---

class ShippingAddress {
  final String address;
  final String city;
  final String postcode;

  const ShippingAddress({
    required this.address,
    required this.city,
    required this.postcode,
  });

  Map<String, dynamic> toJson() => {
        'address': address,
        'city': city,
        'postcode': postcode,
      };
}
