import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/sentry_config.dart';
import 'core/services/app_bloc_observer.dart';
import 'core/services/app_services.dart';
import 'data/analytics/analytics_service.dart';
import 'data/auth/firebase_auth_repository.dart';
import 'data/media/supabase_storage_repository.dart';
import 'data/places/firestore_places_repository.dart';
import 'data/profile/user_profile_repository.dart';
import 'data/storage/app_preferences.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // SentryFlutter.init встановлює обробники FlutterError.onError
  // і PlatformDispatcher.instance.onError, тож необроблені помилки
  // (зокрема під час запуску) потрапляють у Sentry.
  await SentryFlutter.init((options) {
    options.dsn = SentryConfig.dsn;
    // Помилки dev і prod розділяються в Sentry за середовищем.
    options.environment = AppConfig.environment.name;
    options.sendDefaultPii = false;
  }, appRunner: _startApp);
}

Future<void> _startApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Офлайн-режим Firestore: дані кешуються на пристрої (у вебі — IndexedDB),
  // зміни без мережі зберігаються локально й синхронізуються пізніше.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  final preferences = await AppPreferences.load();

  // Параметри середовища з --dart-define-from-file (config/.env.dev|prod).
  debugPrint(AppConfig.describe());
  if (AppConfig.enableLogging) Bloc.observer = const AppBlocObserver();
  AppServices.analytics = AppConfig.enableAnalytics
      ? AnalyticsService(FirebaseAnalytics.instance)
      : const AnalyticsService.disabled();

  runApp(
    SentryWidget(
      child: AppProviders(
        authRepository: FirebaseAuthRepository(),
        placesRepository: FirestorePlacesRepository(),
        profileRepository: FirestoreUserProfileRepository(),
        storageRepository: SupabaseStorageRepository(),
        preferences: preferences,
        child: const PlaceLogApp(),
      ),
    ),
  );
}
