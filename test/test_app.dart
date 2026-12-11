import 'package:flutter/material.dart';
import 'package:placelog/app.dart';
import 'package:placelog/core/routes/app_routes.dart';
import 'package:placelog/core/theme/app_theme.dart';
import 'package:placelog/data/places/local_places_repository.dart';
import 'package:placelog/data/profile/user_profile_repository.dart';
import 'package:placelog/data/storage/app_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_repository.dart';
import 'fake_storage_repository.dart';

/// Сховище в пам'яті замість справжнього SharedPreferences.
Future<AppPreferences> memoryPreferences([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return AppPreferences(await SharedPreferences.getInstance());
}

/// Екран [home] з тими самими провайдерами, що й у застосунку,
/// але з фейковою автентифікацією та локальним сховищем без затримки.
Widget testApp(
  Widget home, {
  required FakeAuthRepository auth,
  required AppPreferences prefs,
  MediaQueryData? media,
  FakeStorageRepository? storage,
}) {
  return AppProviders(
    authRepository: auth,
    placesRepository: LocalPlacesRepository(prefs, latency: Duration.zero),
    profileRepository: LocalUserProfileRepository(prefs),
    storageRepository: storage ?? FakeStorageRepository(),
    preferences: prefs,
    child: MaterialApp(
      theme: AppTheme.dark,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: home,
      // Через builder MediaQuery діє й на маршрути, відкриті з home.
      builder: media == null
          ? null
          : (context, child) => MediaQuery(data: media, child: child!),
    ),
  );
}
