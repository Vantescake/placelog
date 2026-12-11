import 'package:flutter/foundation.dart';

/// Середовище, у якому запущено застосунок.
enum AppEnvironment {
  development('dev'),
  production('prod');

  final String shortName;

  const AppEnvironment(this.shortName);
}

/// Параметри поточного середовища (dev / prod).
///
/// Значення передаються під час запуску чи збирання з файлу конфігурації:
///
///   flutter run -d chrome --dart-define-from-file=config/.env.dev
///   flutter build web --release --dart-define-from-file=config/.env.prod
///
/// і читаються як константи компіляції через `String.fromEnvironment` та
/// `bool.fromEnvironment`. Тож перемикання середовища не потребує змін у
/// коді. Без параметрів застосунок запускається як development.
///
/// Ці значення потрапляють у клієнтську збірку й не є секретами.
abstract final class AppConfig {
  static const _env = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  /// Назва застосунку: заголовок вкладки браузера й MaterialApp.
  static const appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'PlaceLog Dev',
  );

  /// Журнал подій і змін стану всіх BLoC у консолі (AppBlocObserver).
  static const enableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );

  /// Надсилати події у Firebase Analytics (у dev вимкнено, щоб тестові
  /// дії не змішувались зі статистикою реальних користувачів).
  static const enableAnalytics = bool.fromEnvironment(
    'ENABLE_ANALYTICS',
    defaultValue: false,
  );

  static AppEnvironment get environment => _env == 'production'
      ? AppEnvironment.production
      : AppEnvironment.development;

  static bool get isProduction => environment == AppEnvironment.production;

  /// Короткий опис для журналу під час запуску.
  static String describe() =>
      'PlaceLog config: env=${environment.name}, name="$appName", '
      'logging=$enableLogging, analytics=$enableAnalytics, '
      'mode=${kReleaseMode ? 'release' : 'debug'}';
}
