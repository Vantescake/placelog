/// Параметри Supabase Storage (Project Settings → API Keys у панелі Supabase).
///
/// anon key — публічний ключ для клієнтських застосунків, як apiKey
/// у firebase_options.dart. Що можна робити з ним, визначають політики
/// доступу bucket-а (Storage Policies), а не секретність ключа.
/// Ключ service_role у застосунок ніколи не додається.
abstract final class SupabaseConfig {
  static const url = 'https://uxultpadkeftdtskhijp.supabase.co';
  static const anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6'
      'InV4dWx0cGFka2VmdGR0c2toaWpwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTYzNzE5'
      'OTYsImV4cCI6MjExMTk0Nzk5Nn0.brIt-75CS81H2MPzrJPPwbDdY3YpqmfaGAmsXDfbb_w';

  /// Публічний bucket для фото закладів і аватарів.
  static const bucket = 'place-photos';
}
