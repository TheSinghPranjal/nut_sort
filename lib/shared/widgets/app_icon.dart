import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_palette.dart';

/// One of the game's own vector icons (see AppAssets).
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.onSurface = false,
  });

  final String asset;
  final double size;

  /// Set for white icons drawn straight on a panel or card instead of on a
  /// coloured button, so they stay visible in light mode.
  final bool onSurface;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: size,
    height: size,
    colorFilter: onSurface && !context.palette.isDark
        ? ColorFilter.mode(context.palette.secondary, BlendMode.modulate)
        : null,
    excludeFromSemantics: true,
  );
}
