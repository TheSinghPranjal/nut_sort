import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/features/gameplay/presentation/widgets/board_layout.dart';

void main() {
  // Board areas of real devices, from iPhone SE (1st gen) to a large tablet.
  const areas = [
    Size(288, 290),
    Size(328, 420),
    Size(358, 560),
    Size(398, 660),
    Size(688, 900),
  ];

  test('bolts stay inside the board, apart, and large enough to tap', () {
    for (final area in areas) {
      for (var n = 3; n <= 12; n++) {
        for (final tall in [4, 5]) {
          final layout = BoardLayout.compute(area, [
            for (var i = 0; i < n; i++) i.isEven ? tall : 4,
          ]);
          final why = '$n bolts in $area';
          expect(layout.slots.length, n, reason: why);
          expect(layout.radius * 2, greaterThan(34), reason: why);
          for (var i = 0; i < n; i++) {
            final cell = layout.slots[i].cell;
            expect(cell.left, greaterThanOrEqualTo(-.01), reason: why);
            expect(cell.right, lessThanOrEqualTo(area.width + .01));
            expect(cell.top, greaterThanOrEqualTo(-.01), reason: why);
            expect(cell.bottom, lessThanOrEqualTo(area.height + .01));
            for (var j = 0; j < i; j++) {
              final overlap = cell.intersect(layout.slots[j].cell);
              expect(
                overlap.width > .01 && overlap.height > .01,
                isFalse,
                reason: why,
              );
            }
            expect(layout.hitTest(cell.center), i);
          }
        }
      }
    }
  });
}
