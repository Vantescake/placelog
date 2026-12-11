import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:placelog/core/config/app_config.dart';

Map<String, String> _readEnv(String path) => {
  for (final line in File(path).readAsLinesSync())
    if (line.contains('=') && !line.trimLeft().startsWith('#'))
      line.split('=').first.trim(): line.split('=').skip(1).join('=').trim(),
};

void main() {
  test('без --dart-define застосунок працює як development', () {
    expect(AppConfig.environment, AppEnvironment.development);
    expect(AppConfig.isProduction, isFalse);
    expect(AppConfig.enableLogging, isTrue);
  });

  test('файли .env.dev і .env.prod мають однакові ключі й різні значення', () {
    final dev = _readEnv('config/.env.dev');
    final prod = _readEnv('config/.env.prod');

    expect(dev.keys.toSet(), prod.keys.toSet());
    expect(dev['APP_ENV'], 'development');
    expect(prod['APP_ENV'], 'production');
    expect(dev['APP_NAME'], isNot(prod['APP_NAME']));
    expect(prod['ENABLE_LOGGING'], 'false');
  });
}
