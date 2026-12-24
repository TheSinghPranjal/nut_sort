import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/audio/audio_manager.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../domain/game_settings.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_popup.dart';
import '../providers/reset_progress.dart';
import '../providers/settings_providers.dart';

Future<void> showSettingsPopup(BuildContext context) =>
    showGamePopup<void>(context, builder: (_) => const SettingsPanel());

class SettingsPanel extends ConsumerStatefulWidget {
  const SettingsPanel({super.key});

  @override
  ConsumerState<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends ConsumerState<SettingsPanel> {
  late final Future<bool> _adPrivacy = ref
      .read(adServiceProvider)
      .privacyOptionsRequired();

  Future<void> _reset() async {
    final l10n = context.l10n;
    final ok = await confirmPopup(
      context,
      title: l10n.resetProgress,
      message: l10n.resetBody,
      confirmLabel: l10n.reset,
      tone: ButtonTone.danger,
    );
    if (!ok || !mounted) return;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go('/');
    await resetAllProgress(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return GamePanel(
      title: l10n.settings,
      child: Column(
        children: [
          _Toggle(
            key: const ValueKey('toggle-music'),
            icon: AppAssets.music,
            label: l10n.music,
            value: settings.musicEnabled,
            onChanged: notifier.setMusic,
          ),
          _Toggle(
            key: const ValueKey('toggle-sound'),
            icon: AppAssets.sound,
            label: l10n.sound,
            value: settings.soundEnabled,
            onChanged: notifier.setSound,
          ),
          _Toggle(
            key: const ValueKey('toggle-haptics'),
            icon: AppAssets.haptic,
            label: l10n.vibration,
            value: settings.hapticsEnabled,
            onChanged: notifier.setHaptics,
          ),
          _Link(
            key: const ValueKey('language'),
            icon: AppAssets.language,
            label: l10n.language,
            value:
                supportedLanguages[settings.languageCode] ??
                l10n.systemLanguage,
            onTap: () => showGamePopup<void>(
              context,
              builder: (_) => const _LanguagePanel(),
            ),
          ),
          _Link(
            key: const ValueKey('appearance'),
            icon: AppAssets.appearance,
            label: l10n.appearance,
            value: switch (settings.appearance) {
              Appearance.light => l10n.lightMode,
              Appearance.dark => l10n.darkMode,
              Appearance.system => l10n.systemTheme,
            },
            onTap: () => showGamePopup<void>(
              context,
              builder: (_) => const _AppearancePanel(),
            ),
          ),
          _Link(
            icon: AppAssets.privacy,
            label: l10n.privacyPolicy,
            onTap: () => showGamePopup<void>(
              context,
              builder: (context) => GamePanel(
                title: context.l10n.privacyPolicy,
                child: Text(
                  context.l10n.privacyBody,
                  style: AppText.medium(16, height: 1.4),
                ),
              ),
            ),
          ),
          FutureBuilder<bool>(
            future: _adPrivacy,
            builder: (_, required) => required.data ?? false
                ? _Link(
                    icon: AppAssets.ad,
                    label: l10n.adPrivacy,
                    onTap: () =>
                        ref.read(adServiceProvider).showPrivacyOptions(),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 14),
          GameButton(
            key: const ValueKey('reset-progress'),
            label: l10n.resetProgress,
            icon: AppAssets.trash,
            tone: ButtonTone.danger,
            height: 50,
            fontSize: 18,
            onTap: _reset,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.detail,
    this.trailing,
  });

  final String icon;
  final String label;
  final String? detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 56),
    child: Row(
      children: [
        AppIcon(icon, size: 27, onSurface: true),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppText.semiBold(18)),
              if (detail != null)
                Text(
                  detail!,
                  style: AppText.medium(15, color: context.palette.textMuted),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        ?trailing,
      ],
    ),
  );
}

class _Toggle extends ConsumerWidget {
  const _Toggle({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    toggled: value,
    label: label,
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        onChanged(!value);
        ref.read(audioManagerProvider).play(Sfx.tap);
      },
      child: _Row(icon: icon, label: label, trailing: _Switch(value)),
    ),
  );
}

/// A switch whose thumb is a little hex nut.
class _Switch extends StatelessWidget {
  const _Switch(this.on);

  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    width: 62,
    height: 34,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: on ? AppColors.green : context.palette.switchOff,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0x40FFFFFF), width: 1.5),
    ),
    child: AnimatedAlign(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 26,
        height: 26,
        decoration: const ShapeDecoration(
          shape: StarBorder.polygon(sides: 6, pointRounding: .25),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFC9C2EA)],
          ),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? AppColors.greenDark : const Color(0xFF6A5FA0),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final String icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: _Row(
        icon: icon,
        label: label,
        detail: value,
        trailing: const RotatedBox(
          quarterTurns: 2,
          child: AppIcon(AppAssets.back, size: 18, onSurface: true),
        ),
      ),
    ),
  );
}

class _AppearancePanel extends ConsumerWidget {
  const _AppearancePanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(settingsProvider.select((s) => s.appearance));
    final l10n = context.l10n;
    final options = <Appearance, String>{
      Appearance.light: l10n.lightMode,
      Appearance.dark: l10n.darkMode,
      Appearance.system: l10n.systemTheme,
    };
    return GamePanel(
      title: l10n.appearance,
      child: Column(
        children: [
          for (final e in options.entries)
            Semantics(
              button: true,
              selected: e.key == current,
              child: GestureDetector(
                key: ValueKey('appearance-${e.key.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  ref.read(settingsProvider.notifier).setAppearance(e.key);
                  Navigator.of(context).pop();
                },
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: e.key == current ? const Color(0x598062F5) : null,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(e.value, style: AppText.semiBold(18)),
                      ),
                      if (e.key == current)
                        const AppIcon(
                          AppAssets.check,
                          size: 22,
                          onSurface: true,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LanguagePanel extends ConsumerWidget {
  const _LanguagePanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(settingsProvider.select((s) => s.languageCode));
    final options = <String?, String>{
      null: context.l10n.systemLanguage,
      ...supportedLanguages,
    };
    return GamePanel(
      title: context.l10n.language,
      child: Column(
        children: [
          for (final e in options.entries)
            Semantics(
              button: true,
              selected: e.key == current,
              child: GestureDetector(
                key: ValueKey('language-${e.key ?? 'system'}'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  ref.read(settingsProvider.notifier).setLanguage(e.key);
                  Navigator.of(context).pop();
                },
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: e.key == current ? const Color(0x598062F5) : null,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(e.value, style: AppText.semiBold(18)),
                      ),
                      if (e.key == current)
                        const AppIcon(
                          AppAssets.check,
                          size: 22,
                          onSurface: true,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
