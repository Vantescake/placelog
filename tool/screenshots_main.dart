import 'package:flutter/widgets.dart';
import 'package:placelog/app.dart';
import 'package:placelog/data/places/local_places_repository.dart';
import 'package:placelog/data/profile/user_profile_repository.dart';
import 'package:placelog/data/storage/app_preferences.dart';

import '../test/fake_auth_repository.dart';
import '../test/fake_storage_repository.dart';

/// Точка входу для скриншотів звіту.
///
/// Той самий застосунок і ті самі BLoC-и, але автентифікація — у пам'яті
/// (FakeAuthRepository з тестів) замість Firebase, тож для знімків не
/// потрібні мережа й справжні облікові дані. Демо-акаунт:
/// demo@placelog.test / Placelog26.
///
///   flutter build web -t tool/screenshots_main.dart -o build/web_demo
Future<void> main() async {
  // Дерево семантики у DOM дозволяє скрипту знімків знаходити кнопки
  // й поля за текстом (на вигляд застосунку не впливає).
  WidgetsFlutterBinding.ensureInitialized().ensureSemantics();
  final preferences = await AppPreferences.load();

  final auth = FakeAuthRepository();
  await auth.signUp(
    name: 'Андрій Родінчук',
    email: 'demo@placelog.test',
    password: 'Placelog26',
  );
  await auth.signOut();

  runApp(
    AppProviders(
      authRepository: auth,
      placesRepository: LocalPlacesRepository(preferences),
      profileRepository: LocalUserProfileRepository(preferences),
      storageRepository: FakeStorageRepository(),
      preferences: preferences,
      child: const PlaceLogApp(),
    ),
  );
}
