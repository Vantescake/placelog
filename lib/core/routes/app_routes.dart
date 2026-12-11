import 'package:flutter/material.dart';

import '../../data/places/place.dart';
import '../../features/auth/auth_gate.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/places/screens/place_details_screen.dart';
import '../../features/places/screens/place_form_screen.dart';
import '../../features/profile/screens/change_password_screen.dart';

/// Іменовані маршрути застосунку.
///
/// Вхід і головна не мають окремих маршрутів: їх показує [AuthGate]
/// на кореневому маршруті залежно від стану сеансу. Маршрути закладу
/// приймають аргументи, тому створюються в [onGenerateRoute].
abstract final class AppRoutes {
  static const root = '/';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const changePassword = '/change-password';
  static const place = '/place';
  static const placeEditor = '/place/edit';

  static Map<String, WidgetBuilder> get routes => {
    root: (_) => const AuthGate(),
    register: (_) => const RegisterScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    changePassword: (_) => const ChangePasswordScreen(),
  };

  static Route<Object?>? onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      place => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            PlaceDetailsScreen(placeId: settings.arguments! as String),
      ),
      placeEditor => MaterialPageRoute<Place>(
        settings: settings,
        builder: (_) => PlaceFormScreen(place: settings.arguments as Place?),
      ),
      _ => null,
    };
  }

  /// Відкрити екран закладу.
  static Future<void> openPlace(BuildContext context, String id) =>
      Navigator.pushNamed(context, place, arguments: id);

  /// Відкрити форму: без [existing] — новий заклад. Повертає збережений.
  static Future<Place?> editPlace(BuildContext context, [Place? existing]) =>
      Navigator.pushNamed<Place>(context, placeEditor, arguments: existing);
}
