import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// Serverul public (Vercel), folosit implicit de APK-ul de release.
  static const String productionApiBaseUrl = 'https://our--money.vercel.app';

  /// Django local, văzut din emulatorul Android.
  static const String emulatorApiBaseUrl = 'http://10.0.2.2:8000';

  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  /// Adresa serverului: `--dart-define=API_BASE_URL=...` dacă e dată; altfel serverul
  /// public în release și Django local (emulator) în debug — așa un APK de release nu
  /// poate ajunge, din greșeală, să caute serverul pe calculatorul de dezvoltare.
  static String get apiBaseUrl => _fromDefine.isNotEmpty
      ? _fromDefine
      : (kReleaseMode ? productionApiBaseUrl : emulatorApiBaseUrl);

  static const String apiPrefix = '/api/v1/';
}
