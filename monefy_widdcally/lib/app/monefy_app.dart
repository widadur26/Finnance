import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../domain/entities/app_settings.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root aplikasi: tema, lokalitas, dan router.
class MonefyApp extends ConsumerWidget {
  const MonefyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Monefy WiddCally',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Referensi visual aplikasi memakai kanvas putih dengan aksen biru.
      // Tetap baca pengaturan untuk native, tetapi preview web selalu konsisten.
      themeMode: ThemeMode.light,
      routerConfig: router,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      locale: const Locale('id', 'ID'),
    );
  }
}

extension on AppThemeMode {
  ThemeMode toThemeMode() => switch (this) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };
}
