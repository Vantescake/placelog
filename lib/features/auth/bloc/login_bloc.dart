import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_services.dart';
import '../../../data/auth/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Стан операції входу на екрані авторизації.
///
/// Після успішного входу [AuthBloc] отримає користувача з потоку
/// authStateChanges, і AuthGate покаже головний екран.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository _authRepository;

  LoginBloc(this._authRepository) : super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    // Повторне натискання під час запиту ігнорується.
    if (state is LoginLoading) return;

    emit(const LoginLoading());
    try {
      await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      await AppServices.analytics.logLogin();
      emit(const LoginSuccess());
    } on AuthFailure catch (e) {
      emit(LoginFailure(e.message));
    }
  }
}
