import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_services.dart';
import '../../../data/auth/auth_repository.dart';

part 'register_event.dart';
part 'register_state.dart';

/// Стан операції реєстрації.
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthRepository _authRepository;

  RegisterBloc(this._authRepository) : super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (state is RegisterLoading) return;

    emit(const RegisterLoading());
    try {
      await _authRepository.signUp(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      await AppServices.analytics.logSignUp();
      emit(const RegisterSuccess());
    } on AuthFailure catch (e) {
      // Перевірки Firebase: пошта зайнята, мережа тощо.
      emit(RegisterFailure(e.message));
    }
  }
}
