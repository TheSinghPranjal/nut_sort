import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/art/bolt_art.dart';
import '../../../../shared/art/nut_art.dart';
import '../providers/board_event.dart';
import 'board_layout.dart';

/// Route of one nut: unscrew straight up, glide over in an arc, then screw
/// straight down. Parameterised by distance so the speed has no jumps.
class FlightPath {
  FlightPath({
    required Offset start,
    required this.source,
    required this.target,
    required int targetSlot,
    required bool fromHand,
  }) : _start = start,
       _end = target.nutCenter(targetSlot),
       _above = target.liftedCenter,
       _exit = fromHand
           ? start
           : Offset(start.dx, math.min(start.dy, source.liftedCenter.dy)) {
    final r = target.geometry.radius;
    final rise = fromHand ? r * .4 : r * 1.1;
    _c1 = _exit - Offset(0, rise);
    _c2 = _above - Offset(0, r * 1.1);
    _up = (_start - _exit).distance;
    var previous = _exit;
    for (var i = 1; i <= _samples; i++) {
      final p = _curve(i / _samples);
      _lengths.add(_lengths.last + (p - previous).distance);
      previous = p;
    }
    _down = (_end - _above).distance;
  }

  static const _samples = 20;

  final BoltSlot source;
  final BoltSlot target;
  final Offset _start, _exit, _above, _end;
  late final Offset _c1, _c2;
  late final double _up, _down;
  final List<double> _lengths = [0];

  double get length => _up + _lengths.last + _down;

  /// 300-450 ms depending on distance.
  Duration get duration => Duration(
    milliseconds: (280 + length / target.geometry.radius * 11)
        .clamp(300, 450)
        .round(),
  );

  Offset _curve(double t) {
    final u = 1 - t;
    return _exit * (u * u * u) +
        _c1 * (3 * u * u * t) +
        _c2 * (3 * u * t * t) +
        _above * (t * t * t);
  }

  Offset at(double t) {
    var d = t * length;
    if (d <= _up) return Offset.lerp(_start, _exit, _up == 0 ? 1 : d / _up)!;
    d -= _up;
    if (d <= _lengths.last) {
      var i = 1;
      while (i < _samples && _lengths[i] < d) {
        i++;
      }
      final span = _lengths[i] - _lengths[i - 1];
      final f = span == 0 ? 0.0 : (d - _lengths[i - 1]) / span;
      return _curve((i - 1 + f) / _samples);
    }
    d -= _lengths.last;
    return Offset.lerp(_above, _end, _down == 0 ? 1 : d / _down)!;
  }

  /// Screwing motion while the nut is on either thread.
  double rotationAt(double t) {
    final d = t * length;
    final r = target.geometry.radius;
    if (d < _up) return d / r * 1.1;
    final left = length - d;
    return left < _down ? -left / r * 1.1 : 0;
  }

  /// The bolt whose shaft currently passes through the nut, if any.
  BoltSlot? threadedAt(double t) {
    final d = t * length;
    if (d < _up) return source;
    return length - d < _down ? target : null;
  }
}

/// A nut in the air, with its own controller so several can fly at once.
class NutFlight {
  NutFlight(
    this.event,
    this.path,
    TickerProvider vsync, {
    required Duration duration,
    Duration delay = Duration.zero,
  }) : controller = AnimationController(
         vsync: vsync,
         duration: delay + duration,
       ),
       _start = delay.inMicroseconds / (delay + duration).inMicroseconds;

  final NutMovedEvent event;
  final FlightPath path;
  final AnimationController controller;

  /// Share of the animation spent waiting on the source bolt.
  final double _start;
  late final CurvedAnimation progress = CurvedAnimation(
    parent: controller,
    curve: Interval(_start, 1, curve: Curves.easeInOutSine),
  );

  void dispose() {
    progress.dispose();
    controller.dispose();
  }
}

/// Paints all flying nuts. Lower ones come first, so nuts following each other
/// on one bolt overlap exactly like a resting stack.
class NutFlightsPainter extends CustomPainter {
  NutFlightsPainter(this.flights)
    : super(repaint: Listenable.merge([for (final f in flights) f.controller]));

  final List<NutFlight> flights;

  @override
  void paint(Canvas canvas, Size size) {
    double height(NutFlight f) => f.path.at(f.progress.value).dy;
    final sorted = [...flights]..sort((a, b) => height(b).compareTo(height(a)));
    for (final f in sorted) {
      _paintFlight(canvas, f);
    }
  }

  void _paintFlight(Canvas canvas, NutFlight flight) {
    final t = flight.progress.value;
    final path = flight.path;
    final at = path.at(t);
    NutArt.paint(
      canvas,
      center: at,
      radius: path.target.geometry.radius,
      color: AppColors.nuts[flight.event.colorId],
      rotation: path.rotationAt(t),
      glow: flight.event.order == 0 ? .6 * (1 - t) : 0,
    );
    final bolt = path.threadedAt(t);
    if (bolt != null) {
      BoltArt.paintShaftFront(
        canvas,
        bolt.origin,
        bolt.geometry,
        at.dy - bolt.origin.dy,
      );
    }
  }

  @override
  bool shouldRepaint(NutFlightsPainter old) => true;
}

/// The nut under the player's finger.
class DraggedNutPainter extends CustomPainter {
  DraggedNutPainter(this.position, this.radius, this.colorId)
    : super(repaint: position);

  final ValueNotifier<Offset?> position;
  final double radius;
  final int colorId;

  @override
  void paint(Canvas canvas, Size size) {
    final at = position.value;
    if (at == null) return;
    NutArt.paint(
      canvas,
      center: at,
      radius: radius * 1.06,
      color: AppColors.nuts[colorId],
      glow: 1,
    );
  }

  @override
  bool shouldRepaint(DraggedNutPainter old) =>
      old.radius != radius || old.colorId != colorId;
}
