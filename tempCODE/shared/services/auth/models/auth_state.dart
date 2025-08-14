import 'user.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
  error,
}

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;
  final String? token;

  AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.token,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  factory AuthState.initial() {
    return AuthState(status: AuthStatus.initial);
  }

  factory AuthState.authenticated(User user, String token) {
    return AuthState(
      status: AuthStatus.authenticated,
      user: user,
      token: token,
    );
  }

  factory AuthState.unauthenticated() {
    return AuthState(status: AuthStatus.unauthenticated);
  }

  factory AuthState.loading() {
    return AuthState(status: AuthStatus.loading);
  }

  factory AuthState.error(String error) {
    return AuthState(
      status: AuthStatus.error,
      error: error,
    );
  }

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
    String? token,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error ?? this.error,
      token: token ?? this.token,
    );
  }
}