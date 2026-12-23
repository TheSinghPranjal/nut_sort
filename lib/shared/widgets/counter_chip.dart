import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import 'app_icon.dart';

/// Currency balance that counts up or down when it changes.
class CounterChip extends StatelessWidget {
  const CounterChip({
    super.key,
    required this.icon,
    required this.value,
    required this.semanticLabel,
    this.height = 36,
  });

  final String icon;
  final int value;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final palette = context.palette;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        height: height,
        padding: EdgeInsets.only(left: 4, right: height * .36),
        decoration: BoxDecoration(
          color: palette.chip,
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: palette.chipBorder, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: height * .78),
            const SizedBox(width: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(end: value.toDouble()),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => Text(
                format.format(v.round()),
                style: AppText.bold(height * .48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
