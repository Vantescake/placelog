import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_footer_link.dart';
import '../../../core/widgets/full_height_scroll.dart';
import '../../../core/widgets/message_banner.dart';
import '../../../data/auth/auth_repository.dart';
import '../bloc/login_bloc.dart';

/// M1 · Вхід (FR-02, FR-03).
///
/// LoginBloc створюється разом з екраном і отримує [AuthRepository]
/// з RepositoryProvider. Після успішного входу AuthBloc отримає
/// користувача, і AuthGate покаже головну.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(context.read<AuthRepository>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  // Ключ створюється один раз у State, а не в build().
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
      LoginSubmitted(email: _email.text.trim(), password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch: екран перебудовується при кожній зміні стану LoginBloc.
    final state = context.watch<LoginBloc>().state;
    final loading = state is LoginLoading;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: FullHeightScroll(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.location_on_outlined,
                      size: 28,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Вітаємо в PlaceLog', style: AppText.title),
                const SizedBox(height: 16),
                const Text(
                  'Зберігайте відвідані місця, оцінки, нотатки та фото в одному каталозі.',
                  style: AppText.body,
                ),
                const SizedBox(height: 40),
                AppTextField(
                  label: 'Електронна пошта',
                  controller: _email,
                  hint: 'user@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email,
                  enabled: !loading,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Пароль',
                  controller: _password,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: Validators.requiredPassword,
                  enabled: !loading,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.forgotPassword),
                    child: const Text('Забули пароль?', style: AppText.link),
                  ),
                ),
                const SizedBox(height: 16),
                if (state is LoginFailure) ...[
                  MessageBanner.error(state.message),
                  const SizedBox(height: 16),
                ],
                AppButton(
                  text: 'Увійти',
                  isLoading: loading,
                  onPressed: _submit,
                ),
                const Spacer(),
                const SizedBox(height: 16),
                AuthFooterLink(
                  question: 'Немає акаунта?',
                  action: 'Створити',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
