import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placelog/data/auth/auth_repository.dart';
import 'package:placelog/data/places/demo_places.dart';
import 'package:placelog/features/auth/screens/forgot_password_screen.dart';
import 'package:placelog/features/auth/screens/login_screen.dart';
import 'package:placelog/features/auth/screens/register_screen.dart';
import 'package:placelog/features/main/main_shell.dart';
import 'package:placelog/features/places/screens/place_form_screen.dart';
import 'package:placelog/features/profile/screens/change_password_screen.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

/// Перевіряє, що на телефоні 390×844 елементи не вилазять за межі
/// по висоті (BOTTOM OVERFLOWED), навіть зі збільшеним масштабом тексту.
///
/// Переповнення по ширині тут не перевіряється: тестовий шрифт Flutter
/// малює кожну літеру квадратом, тому текст у тестах значно ширший,
/// ніж у реальному застосунку.
void main() {
  const user = AppUser(
    uid: '1',
    email: 'andrii@example.com',
    name: 'Андрій Родінчук',
  );
  final place = DemoPlaces.all.first;

  /// Екран і текст, на який треба натиснути, щоб дійти до потрібного вигляду
  /// (вкладка MainShell або картка закладу).
  final screens = <String, (Widget, String?)>{
    'login': (const LoginScreen(), null),
    'register': (const RegisterScreen(), null),
    'forgot password': (const ForgotPasswordScreen(), null),
    'home': (const MainShell(), null),
    'places': (const MainShell(), 'Заклади'),
    'ratings': (const MainShell(), 'Оцінки'),
    'profile': (const MainShell(), 'Профіль'),
    'change password': (const ChangePasswordScreen(), null),
    // Екран закладу бере дані з PlacesBloc, тому відкриваємо його з головної.
    'place details': (const MainShell(), place.name),
    'place form (new)': (const PlaceFormScreen(), null),
    'place form (edit)': (PlaceFormScreen(place: place), null),
  };

  for (final scale in [1.0, 1.15, 1.3]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key}: без overflow по висоті, масштаб $scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final prefs = await memoryPreferences();

        final errors = <String>[];
        final previous = FlutterError.onError;
        FlutterError.onError = (details) =>
            errors.add(details.exceptionAsString());
        addTearDown(() => FlutterError.onError = previous);

        final (screen, tab) = entry.value;
        await tester.pumpWidget(
          testApp(
            screen,
            auth: FakeAuthRepository(signedIn: user),
            prefs: prefs,
            media: MediaQueryData(
              size: const Size(390, 844),
              textScaler: TextScaler.linear(scale),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (tab != null) {
          await tester.tap(find.text(tab).first);
          await tester.pumpAndSettle();
        }

        FlutterError.onError = previous;
        expect(errors.where((e) => e.contains('on the bottom')), isEmpty);
      });
    }
  }
}
