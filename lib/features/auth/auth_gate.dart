import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../main/main_shell.dart';
import 'bloc/auth_bloc.dart';
import 'screens/login_screen.dart';

/// Кореневий екран: показує вхід або головну залежно від [AuthBloc].
///
/// Firebase зберігає сеанс між запусками, тому після перезавантаження
/// сторінки користувач одразу потрапляє на головну (відновлення сеансу).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) => switch (state.status) {
        AuthStatus.unknown => const _Splash(),
        AuthStatus.authenticated => const MainShell(),
        AuthStatus.unauthenticated => const LoginScreen(),
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}
