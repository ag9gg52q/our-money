import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/config.dart';
import 'core/logging.dart';
import 'features/auth/application/auth_controller.dart';

void main() {
  setupLogging();
  Logger('main').info(
    'Pornire: API ${AppConfig.apiBaseUrl}, mod ${kDebugMode ? 'debug' : 'release'}',
  );

  runApp(
    ProviderScope(
      overrides: [
        // Un 401 / 403 pe un endpoint de date → AuthController re-verifică sesiunea.
        onAuthRejectedProvider.overrideWith(
          (ref) =>
              () => ref.read(authControllerProvider.notifier).handleAuthError(),
        ),
      ],
      child: const OurMoneyApp(),
    ),
  );
}
