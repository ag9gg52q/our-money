import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

void setupLogging() {
  Logger.root.level = kDebugMode ? Level.ALL : Level.INFO;
  Logger.root.onRecord.listen((record) {
    final error = record.error == null ? '' : ' | ${record.error}';
    debugPrint(
      '[${record.loggerName}] ${record.level.name} ${record.message}$error',
    );
  });
}
