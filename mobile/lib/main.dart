import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config.dart';
import 'core/logging.dart';

void main() {
  setupLogging();
  Logger('main').info(
    'Pornire: API ${AppConfig.apiBaseUrl}, mod ${kDebugMode ? 'debug' : 'release'}',
  );

  runApp(const ProviderScope(child: OurMoneyApp()));
}
