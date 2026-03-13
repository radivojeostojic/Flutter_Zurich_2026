/// Abstract contract for cross-feature auth communication.
///
/// From the talk (Slide 29):
///   "Checkout needs to know if the user is authenticated.
///    But checkout can't import from auth. The dependency rule says
///    features never depend on other features."
///
/// Auth implements this. Checkout consumes it via DI.
/// Checkout never imports a single line from feature_auth.
abstract class AuthStateProvider {
  /// Reactive updates — checkout listens for token expiry in real-time.
  /// "Token expires while someone is filling out their shipping address?
  ///  The stream pushes unauthenticated, the bloc transitions to error."
  Stream<AuthState> get authStateChanges;

  /// Synchronous check for current state.
  AuthState get currentState;

  /// Returns a valid token, refreshing if needed.
  /// Throws [UnauthenticatedException] if refresh fails.
  Future<String> getValidToken();
}

enum AuthState { authenticated, unauthenticated, loading }

class UnauthenticatedException implements Exception {
  final String message;
  const UnauthenticatedException([this.message = 'User is not authenticated']);

  @override
  String toString() => 'UnauthenticatedException: $message';
}
