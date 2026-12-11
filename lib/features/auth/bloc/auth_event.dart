part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// Почати стежити за сеансом (надсилається один раз під час запуску).
final class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

/// Користувач натиснув «Вийти з акаунта».
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
