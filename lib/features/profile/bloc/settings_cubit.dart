import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/storage/app_preferences.dart';

/// Мова застосунку.
enum AppLanguage {
  uk('Українська'),
  en('English');

  final String label;

  const AppLanguage(this.label);

  Locale get locale => Locale(name);
}

/// Налаштування застосунку, що зберігаються між запусками.
///
/// Cubit — спрощений BLoC без подій: стан змінюється викликом методу.
class SettingsCubit extends Cubit<AppLanguage> {
  final AppPreferences _prefs;

  SettingsCubit(this._prefs)
    : super(
        AppLanguage.values.asNameMap()[_prefs.languageCode] ?? AppLanguage.uk,
      );

  Future<void> setLanguage(AppLanguage language) async {
    emit(language);
    await _prefs.setLanguageCode(language.name);
  }
}
