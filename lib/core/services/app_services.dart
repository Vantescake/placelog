import '../../data/analytics/analytics_service.dart';

/// Аналітика доступна глобально, бо її викликають і екрани, і BLoC-и.
///
/// Репозиторії (AuthRepository, PlacesRepository) і сховище налаштувань
/// передаються через RepositoryProvider — див. [AppProviders].
abstract final class AppServices {
  static AnalyticsService analytics = const AnalyticsService.disabled();
}
