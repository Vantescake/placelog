import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/auth/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Стан сеансу всього застосунку: хто увійшов і чи увійшов узагалі.
///
/// Слухає потік [AuthRepository.authStateChanges], тому реагує і на вхід
/// чи реєстрацію (їх виконують [LoginBloc] і [RegisterBloc]), і на
/// відновлення сеансу після перезапуску, і на вихід.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository)
    : super(AuthState.fromUser(_authRepository.currentUser)) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) {
    // emit.forEach перетворює кожне значення потоку на новий стан
    // і автоматично скасовує підписку під час закриття BLoC.
    return emit.forEach<AppUser?>(
      _authRepository.authStateChanges(),
      onData: (user) => user == null
          ? const AuthState.unauthenticated()
          : AuthState.authenticated(user),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authRepository.signOut();
      // Новий стан прийде з потоку authStateChanges().
    } on AuthFailure catch (e) {
      emit(state.copyWithError(e.message));
    }
  }
}
