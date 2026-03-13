import 'package:go_router/go_router.dart';
import 'package:core_auth/core_auth.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_home/feature_home.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_checkout/feature_checkout.dart';
import 'package:feature_profile/feature_profile.dart';
import 'injection.dart';

/// Router lives in the app package — the only place that imports all features.
///
/// From the talk (Q&A):
///   "go_router lives in the app package. Each feature exports a route builder
///    or page widget via its barrel file. The app imports all features and wires
///    the routes. Features don't know about each other."
final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final authState = sl.authStateProvider.currentState;
    final isOnLogin = state.matchedLocation == '/login';

    if (authState == AuthState.unauthenticated && !isOnLogin) return '/login';
    if (authState == AuthState.authenticated && isOnLogin) return '/home';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, __) => LoginPage(authRepository: sl.authRepository),
    ),
    GoRoute(
      path: '/home',
      builder: (_, __) => HomePage(createBloc: () => sl.homeBloc),
    ),
    GoRoute(
      path: '/cart',
      builder: (_, __) => const CartPage(),
    ),
    GoRoute(
      path: '/checkout',
      builder: (_, __) => const CheckoutPage(),
    ),
    GoRoute(
      path: '/profile',
      builder: (_, __) => ProfilePage(apiClient: sl.apiClient),
    ),
  ],
);
