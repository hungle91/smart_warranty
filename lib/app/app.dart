import 'dart:ui' show PlatformDispatcher;

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lock/presentation/lock_gate.dart';
import '../features/settings/domain/appearance_settings.dart';
import '../features/settings/providers.dart';
import '../features/share_in/presentation/shared_files_listener.dart';
import 'l10n/app_localizations.dart';
import '../features/shortcuts/presentation/shortcut_labels.dart';
import 'locale_resolver.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/comfort.dart';
import 'theme/motion.dart';

class SmartWarrantyApp extends ConsumerWidget {
  const SmartWarrantyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appearanceSettingsProvider);
    final choice = ref.watch(localeChoiceProvider);
    final router = ref.watch(routerProvider);
    final reduce = reduceMotion(context);
    Widget app(ColorScheme? light, ColorScheme? dark) => MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildTheme(
        Brightness.light,
        comfort: settings.comfort,
        dynamicScheme: light,
        reduceMotion: reduce,
      ),
      darkTheme: buildTheme(
        Brightness.dark,
        comfort: settings.comfort,
        dynamicScheme: dark,
        reduceMotion: reduce,
      ),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      routerConfig: router,
      builder: (context, child) {
        final locked = LockGate(
          navigatorKey: router.routerDelegate.navigatorKey,
          child: SharedFilesListener(router: router, child: child!),
        );
        final gated = ShortcutLabels(child: locked);
        if (!settings.comfort) return gated;
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: comfortTextScaler(media.textScaler)),
          child: gated,
        );
      },
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: choice == null
          ? null
          : resolveLocaleList(choice, PlatformDispatcher.instance.locales),
      localeListResolutionCallback: (locales, supported) =>
          resolveLocaleList(choice, locales ?? const [], supported: supported),
    );
    return settings.dynamicColor
        ? DynamicColorBuilder(builder: app)
        : app(null, null);
  }
}
