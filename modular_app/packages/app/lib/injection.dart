import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_home/feature_home.dart';
import 'package:feature_cart/feature_cart.dart';
// NOTE: We import feature_auth for the concrete implementation,
// but feature_checkout only gets the abstract AuthStateProvider.

// Import concrete types needed by injection.dart
import 'package:feature_auth/src/data/api_auth_repository.dart';
import 'package:feature_home/src/data/api_product_repository.dart';
import 'package:feature_cart/src/data/local_cart_repository.dart';
import 'package:feature_home/src/bloc/home_bloc.dart';

/// Simple service locator — DI wiring happens here.
/// In production you'd use get_it or injectable.
late final ServiceLocator sl;

void setupDependencies() {
  final apiClient = ApiClient(
    baseUrl: 'https://api.example-store.com/v1',
  );

  final authRepository = ApiAuthRepository(apiClient: apiClient);

  // ApiAuthRepository implements BOTH AuthRepository AND AuthStateProvider.
  // Features get the interface they need:
  //   - feature_auth gets AuthRepository
  //   - feature_checkout gets AuthStateProvider (abstract, from core_auth)
  //   - Neither imports the other feature.

  final productRepository = ApiProductRepository(apiClient: apiClient);
  final cartRepository = LocalCartRepository();

  sl = ServiceLocator(
    apiClient: apiClient,
    authRepository: authRepository,
    authStateProvider: authRepository, // Same instance, different interface
    productRepository: productRepository,
    cartRepository: cartRepository,
  );
}

class ServiceLocator {
  final ApiClient apiClient;
  final AuthRepository authRepository;
  final AuthStateProvider authStateProvider;
  final ProductRepository productRepository;
  final CartRepository cartRepository;

  const ServiceLocator({
    required this.apiClient,
    required this.authRepository,
    required this.authStateProvider,
    required this.productRepository,
    required this.cartRepository,
  });

  // Factory methods for BLoCs — created fresh per screen
  HomeBloc get homeBloc => HomeBloc(repository: productRepository);
}
