import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';

class OurMoneyApp extends StatelessWidget {
  const OurMoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Our Money',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('ro'),
      supportedLocales: const [Locale('ro')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const ThemePreview(),
    );
  }
}

class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Buna ziua, Ion',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ce ai cheltui sau incasat azi?',
              style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            const TextField(
              decoration: InputDecoration(labelText: 'Nume de utilizator'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () {}, child: const Text('Intra')),
            const SizedBox(height: 24),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Un card cu marginea și colțurile web-ului.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
