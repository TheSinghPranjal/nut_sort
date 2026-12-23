import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/audio/audio_manager.dart';
import '../core/l10n/l10n.dart';
import '../core/services/ad_service.dart';
import '../core/services/haptic_service.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_theme.dart';
import '../features/settings/domain/game_settings.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import 'router.dart';

class NutSortApp extends ConsumerStatefulWidget {
  const NutSortApp({super.key});

  @override
  ConsumerState<NutSortApp> createState() => _NutSortAppState();
}

class _NutSortAppState extends ConsumerState<NutSortApp> {
  static final _lightTheme = buildLightTheme();
  static final _darkTheme = buildDarkTheme();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Games are saved after every move, so only the music reacts here.
    final audio = ref.read(audioManagerProvider);
    _lifecycle = AppLifecycleListener(
      onHide: () => audio.setSuspended(true),
      onShow: () => audio.setSuspended(false),
    );
    _apply(ref.read(settingsProvider));
    // Start loading now, so a rewarded ad is ready when it is asked for.
    ref.read(adServiceProvider);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _apply(GameSettings s) {
    ref.read(audioManagerProvider)
      ..setSoundEnabled(s.soundEnabled)
      ..setMusicEnabled(s.musicEnabled);
    ref.read(hapticServiceProvider).enabled = s.hapticsEnabled;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (_, next) => _apply(next));
    final code = ref.watch(settingsProvider.select((s) => s.languageCode));
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    return MaterialApp.router(
      title: 'Nut Sort',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: switch (appearance) {
        Appearance.light => ThemeMode.light,
        Appearance.dark => ThemeMode.dark,
        Appearance.system => ThemeMode.system,
      },
      themeAnimationDuration: Duration.zero,
      routerConfig: ref.watch(routerProvider),
      locale: code == null ? null : Locale(code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final palette =
            Theme.of(context).extension<AppPalette>() ?? AppPalette.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: palette.overlayStyle,
          child: DefaultTextStyle(
            style: AppText.medium(14, color: palette.text),
            child: MediaQuery.withClampedTextScaling(
              // Respect larger text without breaking the fixed-height controls.
              maxScaleFactor: 1.25,
              child: child!,
            ),
          ),
        );
      },
    );
  }
}
