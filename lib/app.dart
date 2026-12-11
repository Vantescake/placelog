import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/routes/app_routes.dart';
import 'core/services/app_services.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/mobile_frame.dart';
import 'data/auth/auth_repository.dart';
import 'data/media/media_storage_repository.dart';
import 'data/places/places_repository.dart';
import 'data/profile/user_profile_repository.dart';
import 'data/storage/app_preferences.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/places/bloc/places_bloc.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/profile/bloc/settings_cubit.dart';

/// Впровадження залежностей: репозиторії та BLoC-и рівня застосунку.
///
/// RepositoryProvider робить репозиторії доступними через
/// `context.read<T>()`, а BlocProvider створює BLoC-и й закриває їх.
/// Провайдери стоять вище за MaterialApp, тому доступні на всіх маршрутах.
/// Ті самі провайдери використовуються в тестах із фейковими репозиторіями.
class AppProviders extends StatelessWidget {
  final AuthRepository authRepository;
  final PlacesRepository placesRepository;
  final UserProfileRepository profileRepository;
  final MediaStorageRepository storageRepository;
  final AppPreferences preferences;
  final Widget child;

  const AppProviders({
    super.key,
    required this.authRepository,
    required this.placesRepository,
    required this.profileRepository,
    required this.storageRepository,
    required this.preferences,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<PlacesRepository>.value(value: placesRepository),
        RepositoryProvider<UserProfileRepository>.value(
          value: profileRepository,
        ),
        RepositoryProvider<MediaStorageRepository>.value(
          value: storageRepository,
        ),
        RepositoryProvider<AppPreferences>.value(value: preferences),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AuthBloc(context.read<AuthRepository>())
                  ..add(const AuthSubscriptionRequested()),
          ),
          BlocProvider(
            create: (context) => PlacesBloc(
              context.read<PlacesRepository>(),
              context.read<MediaStorageRepository>(),
              context.read<AppPreferences>(),
            ),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              context.read<AuthRepository>(),
              context.read<UserProfileRepository>(),
              context.read<MediaStorageRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => SettingsCubit(context.read<AppPreferences>()),
          ),
        ],
        child: child,
      ),
    );
  }
}

class PlaceLogApp extends StatelessWidget {
  const PlaceLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Мова з налаштувань (SharedPreferences) задає локаль системних
    // компонентів: календаря, підказок, кнопок діалогів.
    return BlocBuilder<SettingsCubit, AppLanguage>(
      builder: (context, language) => MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        locale: language.locale,
        supportedLocales: [for (final l in AppLanguage.values) l.locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: AppRoutes.root,
        routes: AppRoutes.routes,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        navigatorObservers: AppServices.analytics.navigatorObservers,
        // У dev у куті екрана видно стрічку DEV — так одразу зрозуміло,
        // з якою конфігурацією запущено застосунок.
        builder: (context, child) => MobileFrame(
          child: AppConfig.isProduction
              ? child!
              : Banner(
                  message: AppConfig.environment.shortName.toUpperCase(),
                  location: BannerLocation.topEnd,
                  color: const Color(0xFF2F8A5F),
                  child: child!,
                ),
        ),
      ),
    );
  }
}
