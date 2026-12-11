import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_footer_link.dart';
import '../../../core/widgets/full_height_scroll.dart';
import '../../../core/widgets/message_banner.dart';
import '../../../data/auth/auth_repository.dart';
import '../bloc/register_bloc.dart';

/// M2 · Реєстрація (FR-01).
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterBloc(context.read<AuthRepository>()),
      // BlocListener — для одноразової дії: після реєстрації користувач
      // уже увійшов, тож повертаємось до AuthGate, який покаже головну.
      child: BlocListener<RegisterBloc, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
        },
        child: const _RegisterView(),
      ),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    // Локальна валідація: усі validator-и форми.
    if (!_formKey.currentState!.validate()) return;
    context.read<RegisterBloc>().add(
      RegisterSubmitted(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RegisterBloc>().state;
    final loading = state is RegisterLoading;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: FullHeightScroll(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppBackButton(),
                ),
                const SizedBox(height: 16),
                const Text('Створіть акаунт', style: AppText.title),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Ім’я',
                  controller: _name,
                  hint: 'Андрій',
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.givenName],
                  validator: Validators.name,
                  enabled: !loading,
                ),
                const SizedBox(height: 16),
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
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.newPassword,
                  enabled: !loading,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Підтвердіть пароль',
                  controller: _confirm,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: Validators.confirmPassword(() => _password.text),
                  enabled: !loading,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Мінімум 8 символів, літери й цифри',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 16),
                if (state is RegisterFailure) ...[
                  MessageBanner.error(state.message),
                  const SizedBox(height: 16),
                ],
                AppButton(
                  text: 'Зареєструватися',
                  isLoading: loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                AuthFooterLink(
                  question: 'Вже є акаунт?',
                  action: 'Увійти',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
