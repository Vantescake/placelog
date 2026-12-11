import 'package:shared_preferences/shared_preferences.dart';

/// Локальне сховище ключ–значення на основі SharedPreferences.
///
/// Тут зберігається те, що має пережити перезапуск застосунку:
/// налаштування (мова, сортування списку), місто з профілю
/// та локальна копія закладів користувача (до переходу на Firestore).
/// Дані профілю й закладів розділені за uid, тож різні акаунти
/// на одному пристрої не бачать даних один одного.
class AppPreferences {
  static const _languageKey = 'settings.language';
  static const _placesSortKey = 'settings.places_sort';
  static String _cityKey(String uid) => 'profile.$uid.city';
  static String _placesKey(String uid) => 'places.$uid';

  final SharedPreferences _prefs;

  AppPreferences(this._prefs);

  static Future<AppPreferences> load() async =>
      AppPreferences(await SharedPreferences.getInstance());

  // ---------- налаштування застосунку ----------

  /// Код мови: `uk` (за замовчуванням) або `en`.
  String get languageCode => _prefs.getString(_languageKey) ?? 'uk';

  Future<void> setLanguageCode(String code) =>
      _prefs.setString(_languageKey, code);

  /// Назва вибраного сортування списку закладів або `null`.
  String? get placesSort => _prefs.getString(_placesSortKey);

  Future<void> setPlacesSort(String sort) =>
      _prefs.setString(_placesSortKey, sort);

  // ---------- профіль ----------

  /// Місто користувача (Firebase Auth не має такого поля).
  String city(String uid) => _prefs.getString(_cityKey(uid)) ?? '';

  Future<void> setCity(String uid, String city) => city.isEmpty
      ? _prefs.remove(_cityKey(uid))
      : _prefs.setString(_cityKey(uid), city);

  // ---------- заклади ----------

  /// Заклади користувача у форматі JSON або `null`, якщо ще не зберігались.
  String? placesJson(String uid) => _prefs.getString(_placesKey(uid));

  Future<void> setPlacesJson(String uid, String json) =>
      _prefs.setString(_placesKey(uid), json);
}
