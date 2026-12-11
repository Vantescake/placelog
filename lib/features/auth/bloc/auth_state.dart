part of 'auth_bloc.dart';

enum AuthStatus {
  /// Firebase ще відновлює сеанс: показуємо заставку.
  unknown,
  authenticated,
  unauthenticated,
}

final class AuthState {
  final AuthStatus status;
  final AppUser? user;

  /// Помилка виходу з акаунта (рідко: наприклад, немає мережі).
  final String? error;

  const AuthState._(this.status, [this.user, this.error]);

  const AuthState.unknown() : this._(AuthStatus.unknown);

  const AuthState.authenticated(AppUser user)
    : this._(AuthStatus.authenticated, user);

  const AuthState.unauthenticated() : this._(AuthStatus.unauthenticated);

  /// Початковий стан: якщо сеанс уже відомий — одразу «увійшов».
  factory AuthState.fromUser(AppUser? user) =>
      user == null ? const AuthState.unknown() : AuthState.authenticated(user);

  AuthState copyWithError(String message) => AuthState._(status, user, message);
}
