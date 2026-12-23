import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'router.dart';

class OurMoneyApp extends ConsumerWidget {
  const OurMoneyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Our Money',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('ro'),
      supportedLocales: const [Locale('ro')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
