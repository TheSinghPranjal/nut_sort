import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/art/bolt_art.dart';
import '../../../../shared/widgets/bolt_widget.dart';
import '../../../../shared/widgets/nut_widget.dart';
import '../../domain/entities/bolt.dart';

enum BoltHighlight { none, target, guide }

/// A board bolt that animates its own state changes: lifting the selected
/// nut, shaking on a refused move, bouncing a landed nut and crowning a
/// finished stack.
class AnimatedBolt extends StatefulWidget {
  const AnimatedBolt({
    super.key,
    required this.number,
    required this.bolt,
    required this.geometry,
    required this.onTap,
    this.hiddenNutIds = const {},
    this.isSelected = false,
    this.isDragging = false,
    this.isComplete = false,
    this.highlight = BoltHighlight.none,
    this.shakeSeq = 0,
    this.landSeq = 0,
    this.animateEntrance = false,
  });

  /// 1-based position, for screen readers.
  final int number;
  final Bolt bolt;
  final BoltGeometry geometry;
  final VoidCallback onTap;

  /// Nuts still flying towards this bolt.
  final Set<int> hiddenNutIds;
  final bool isSelected;
  final bool isDragging;
  final bool isComplete;
  final BoltHighlight highlight;

  /// A new value triggers the matching one-shot animation.
  final int shakeSeq;
  final int landSeq;
  final bool animateEntrance;

  @override
  State<AnimatedBolt> createState() => _AnimatedBoltState();
}

class _AnimatedBoltState extends State<AnimatedBolt>
    with TickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 190),
    value: 1,
  );
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.animateEntrance ? 0 : 1,
  );
  late final AnimationController _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: _wantsLift(widget) ? 1 : 0,
  );
  late final Listenable _all = Listenable.merge([_shake, _land, _enter, _lift]);

  static bool _wantsLift(AnimatedBolt w) => w.isSelected && !w.isDragging;

  @override
  void initState() {
    super.initState();
    if (widget.animateEntrance) _enter.forward();
  }

  @override
  void didUpdateWidget(AnimatedBolt old) {
    super.didUpdateWidget(old);
    if (old.shakeSeq != widget.shakeSeq) _shake.forward(from: 0);
    if (old.landSeq != widget.landSeq) _land.forward(from: 0);

    final lifted = _wantsLift(widget);
    if (old.bolt.topNut?.id != widget.bolt.topNut?.id) {
      // The lift belongs to one nut: the next one down must not inherit it.
      _lift.value = lifted ? 1 : 0;
    } else if (old.isDragging && !widget.isDragging) {
      // Dropped outside a valid bolt: sink back from the tip.
      _lift.value = 1;
      if (!lifted) _lift.reverse();
    } else if (widget.isDragging) {
      _lift.value = 0;
    } else if (lifted != _wantsLift(old)) {
      lifted ? _lift.forward() : _lift.reverse();
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    _land.dispose();
    _enter.dispose();
    _lift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bolt = widget.bolt;
    final nuts = [
      for (final n in bolt.nuts)
        if (!widget.hiddenNutIds.contains(n.id)) n,
    ];
    if (widget.isDragging && nuts.isNotEmpty) nuts.removeLast();
    final looks = [
      for (final n in nuts)
        NutLook(
          n.colorId,
          isMystery: n.isMystery,
          isLocked: n.isLocked,
          lockCount: n.unlockAt,
        ),
    ];
    final keys = [for (final n in nuts) ValueKey(n.id)];
    final showCrown = widget.isComplete && !widget.isSelected;

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: context.l10n.boltLabel(
        widget.number,
        bolt.nuts.length,
        bolt.capacity,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: RepaintBoundary(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: showCrown ? 1 : 0),
              duration: Duration(milliseconds: showCrown ? 420 : 120),
              builder: (_, crown, _) => TweenAnimationBuilder<double>(
                tween: Tween(
                  end: widget.highlight == BoltHighlight.none ? 0 : 1,
                ),
                duration: const Duration(milliseconds: 180),
                builder: (_, glow, _) => AnimatedBuilder(
                  animation: _all,
                  builder: (_, _) => _entrance(
                    BoltWidget(
                      geometry: widget.geometry,
                      nuts: looks,
                      nutKeys: keys,
                      lift: Curves.easeOutCubic.transform(_lift.value),
                      landing: math.sin(_land.value * math.pi) * .16,
                      isLocked: bolt.isLocked,
                      lockCount: bolt.unlockAt,
                      isTemporary: bolt.isTemporary,
                      glow: math.max(glow, crown * .55),
                      glowColor:
                          widget.highlight == BoltHighlight.guide || crown > 0
                          ? AppColors.gold
                          : AppColors.green,
                      crown: crown,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Shake offset, plus the pop-up of a newly added bolt.
  Widget _entrance(Widget child) {
    final scale = Curves.easeOutBack.transform(_enter.value);
    return Transform(
      alignment: Alignment.bottomCenter,
      transform: Matrix4.translationValues(
        _shakeOffset,
        (1 - _enter.value) * widget.geometry.radius * 2,
        0,
      )..scaleByDouble(scale, scale, 1, 1),
      child: child,
    );
  }

  double get _shakeOffset {
    final t = _shake.value;
    if (t == 0 || t == 1) return 0;
    return math.sin(t * math.pi * 5) * (1 - t) * widget.geometry.radius * .22;
  }
}
