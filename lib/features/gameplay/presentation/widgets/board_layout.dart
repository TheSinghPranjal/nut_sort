import 'dart:math' as math;
import 'dart:ui';

import '../../../../shared/art/bolt_art.dart';

/// Position of one bolt on the board.
class BoltSlot {
  const BoltSlot(this.origin, this.geometry, this.cell);

  /// Middle of the underside of the base, in board coordinates.
  final Offset origin;
  final BoltGeometry geometry;

  /// Touch area.
  final Rect cell;

  Offset nutCenter(int slot) => origin + Offset(0, geometry.slotY(slot));
  Offset get liftedCenter => origin + Offset(0, geometry.liftedY);
}

/// Responsive board geometry, derived only from the space available and the
/// bolts' capacities. Picks the number of rows that gives the largest nuts.
class BoardLayout {
  const BoardLayout._(this.radius, this.rows, this.slots);

  final double radius;
  final int rows;
  final List<BoltSlot> slots;

  /// Smallest and roomiest column width, per unit of nut radius.
  static const _minColumn = 2.42;
  static const _maxColumn = 3.5;
  static const _rowGap = .38;

  static BoardLayout compute(Size size, List<int> capacities) {
    final n = capacities.length;
    if (n == 0 || size.isEmpty) return const BoardLayout._(0, 0, []);
    final maxRadius = math.min(72.0, size.shortestSide * .13);

    var bestRadius = 0.0, bestRows = 1;
    for (var rows = 1; rows <= math.min(n, 4); rows++) {
      final split = _split(capacities, rows);
      final columns = split.map((r) => r.length).reduce(math.max);
      final height =
          split.fold(0.0, (sum, r) => sum + _rowUnits(r)) +
          (rows - 1) * _rowGap;
      final radius = [
        maxRadius,
        size.width / (columns * _minColumn),
        size.height / height,
      ].reduce(math.min);
      // Extra rows must be clearly better to be worth it.
      if (radius > bestRadius * 1.06) {
        bestRadius = radius;
        bestRows = rows;
      }
    }

    final r = bestRadius;
    final split = _split(capacities, bestRows);
    final columns = split.map((row) => row.length).reduce(math.max);
    final columnWidth = math.min(size.width / columns, r * _maxColumn);
    final used =
        split.fold(0.0, (sum, row) => sum + _rowUnits(row)) * r +
        (bestRows - 1) * _rowGap * r;
    // Share spare height between the rows, up to a point.
    final extra = math.min((size.height - used) / (bestRows + 1), r * 1.2);
    var y = (size.height - used - extra * (bestRows - 1)) / 2;

    final slots = <BoltSlot>[];
    for (final row in split) {
      final rowHeight = _rowUnits(row) * r;
      final left = (size.width - row.length * columnWidth) / 2;
      for (var i = 0; i < row.length; i++) {
        final cell = Rect.fromLTWH(
          left + i * columnWidth,
          y,
          columnWidth,
          rowHeight,
        );
        slots.add(
          BoltSlot(
            cell.bottomCenter,
            BoltGeometry(radius: r, capacity: row[i]),
            cell,
          ),
        );
      }
      y += rowHeight + _rowGap * r + extra;
    }
    return BoardLayout._(r, bestRows, slots);
  }

  /// Balanced rows; earlier rows take the remainder.
  static List<List<int>> _split(List<int> all, int rows) {
    final base = all.length ~/ rows, extra = all.length % rows;
    var next = 0;
    return [
      for (var r = 0; r < rows; r++)
        all.sublist(next, next += base + (r < extra ? 1 : 0)),
    ];
  }

  static double _rowUnits(List<int> row) =>
      row.map(BoltGeometry.heightUnits).reduce(math.max);

  /// Index of the bolt under [point], or null.
  int? hitTest(Offset point) {
    for (var i = 0; i < slots.length; i++) {
      if (slots[i].cell.contains(point)) return i;
    }
    return null;
  }
}
