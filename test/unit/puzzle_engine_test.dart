import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/features/gameplay/domain/entities/bolt.dart';
import 'package:nut_sort/features/gameplay/domain/entities/move.dart';
import 'package:nut_sort/features/gameplay/domain/entities/nut.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_rules.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_snapshot.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_state.dart';
import 'package:nut_sort/features/gameplay/domain/services/puzzle_engine.dart';
import 'package:nut_sort/features/gameplay/domain/services/puzzle_validator.dart';

import '../helpers/boards.dart';

void main() {
  const engine = PuzzleEngine();
  MoveCheck check(PuzzleState s, int a, int b) =>
      engine.validator.checkMove(s, a, b);

  group('selection', () {
    test('selects the top nut and can be cleared', () {
      final s = engine.selectBolt(board(['01', '10', '']), 0);
      expect(s.selectedBoltId, 0);
      expect(s.boltById(0)!.topNut!.colorId, 1);
      expect(engine.clearSelection(s).selectedBoltId, isNull);
    });

    test('rejects an empty, locked or unknown bolt', () {
      final s = board(['01', '10', '']);
      expect(engine.selectBolt(s, 2), same(s));
      expect(engine.selectBolt(s, 99), same(s));
      final locked = customBoard([
        bolt(0, '01', unlockAt: 1),
        bolt(1, '10'),
        bolt(2, ''),
      ]);
      expect(engine.selectBolt(locked, 0), same(locked));
    });
  });

  group('moves', () {
    test('matching nuts on top travel together as one move', () {
      final start = board(['011', '100', '']);
      final s = engine.moveNuts(start, 0, 2);
      expect(colors(s), ['0', '100', '11']);
      expect(s.moveCount, 1);
      expect(s.undoHistory.single.movedNutIds, [2, 1]);
      expect(colors(engine.undoMove(s)), colors(start));
    });

    test('only as many nuts travel as fit', () {
      final s = board(['0111', '0001', '']);
      expect(engine.movableCount(s, 0, 1), 0, reason: 'full');
      final tight = board(['0111', '11', ''], cap: 4);
      expect(engine.movableCount(tight, 0, 1), 2);
      expect(colors(engine.moveNuts(tight, 0, 1)), ['01', '1111', '']);
    });

    test('hidden and frozen nuts are left behind', () {
      for (final below in const [
        Nut(id: 0, colorId: 1, isMystery: true),
        Nut(id: 0, colorId: 1, unlockAt: 1),
      ]) {
        final s = customBoard([
          Bolt(id: 0, capacity: 4, nuts: [below, const Nut(id: 1, colorId: 1)]),
          bolt(1, '', firstNut: 10),
          bolt(2, '01', firstNut: 20),
        ]);
        expect(engine.movableCount(s, 0, 1), 1);
      }
    });

    test('a solution repeats a move that a hidden nut interrupted', () {
      final s = customBoard([
        Bolt(
          id: 0,
          capacity: 3,
          nuts: const [
            Nut(id: 0, colorId: 1, isMystery: true),
            Nut(id: 1, colorId: 1),
          ],
        ),
        bolt(1, '1', cap: 3, firstNut: 10),
      ]);
      final end = engine.playSolution(s, const [MoveOption(0, 1)]);
      expect(end.isCompleted, isTrue);
      expect(end.moveCount, 2);
    });

    test('moves onto a matching colour', () {
      final s = board(['01', '0011', ''], cap: 5);
      expect(colors(engine.moveNuts(s, 0, 1)), ['0', '00111', '']);
    });

    test('rejects every illegal move without touching the board', () {
      final s = board(['0101', '1010', '0', ''], cap: 4);
      for (final (from, to, why) in [
        (0, 2, MoveCheck.colorMismatch),
        (2, 1, MoveCheck.destinationFull),
        (0, 0, MoveCheck.sameBolt),
        (3, 0, MoveCheck.sourceEmpty),
        (0, 42, MoveCheck.unknownBolt),
        (42, 0, MoveCheck.unknownBolt),
      ]) {
        expect(check(s, from, to), why);
        expect(engine.isValidMove(s, from, to), isFalse);
        expect(engine.moveNuts(s, from, to), same(s));
      }
    });

    test('a hidden nut is judged by its real colour', () {
      final s = customBoard([
        Bolt(
          id: 0,
          capacity: 4,
          nuts: const [
            Nut(id: 0, colorId: 1, isMystery: true),
            Nut(id: 1, colorId: 0),
          ],
        ),
        bolt(1, '1', firstNut: 10),
        bolt(2, '', firstNut: 20),
        bolt(3, '0', firstNut: 30),
      ]);
      expect(s.bolts[0].nuts[0].isMystery, isTrue);
      final revealed = engine.moveNuts(s, 0, 3);
      expect(revealed.bolts[0].topNut!.isMystery, isFalse);
      expect(check(revealed, 0, 1), MoveCheck.valid);
      expect(check(revealed, 0, 3), MoveCheck.colorMismatch);
    });

    test('paused and finished games accept nothing', () {
      final paused = engine.setPaused(board(['01', '10', '']), true);
      expect(check(paused, 0, 2), MoveCheck.paused);
      expect(engine.undoMove(paused), same(paused));
      var won = board(['00', '0', ''], cap: 3);
      won = engine.moveNuts(won, 1, 0);
      expect(won.isCompleted, isTrue);
      expect(check(won, 0, 1), MoveCheck.gameOver);
      expect(engine.undoMove(won), same(won));
    });

    test('lists exactly the legal moves', () {
      final s = board(['01', '1', ''], cap: 2);
      expect(
        engine.getAvailableMoves(s),
        unorderedEquals(const [
          MoveOption(0, 1),
          MoveOption(0, 2),
          MoveOption(1, 2),
        ]),
      );
    });

    test('the move limit stops play and undo restores it', () {
      var s = customBoard([
        bolt(0, '01'),
        bolt(1, '10', firstNut: 10),
        bolt(2, '', firstNut: 20),
      ], rules: const PuzzleRules(moveLimit: 1));
      s = engine.moveNuts(s, 0, 2);
      expect(s.isOutOfMoves, isTrue);
      expect(engine.getAvailableMoves(s), isEmpty);
      s = engine.undoMove(s);
      expect(s.isOutOfMoves, isFalse);
      expect(s.movesLeft, 1);
    });
  });

  group('undo, restart and extra bolt', () {
    test('undo restores the exact previous states, one at a time', () {
      final states = [
        board(['0110', '1001', '', '']),
      ];
      for (final (a, b) in [(0, 2), (1, 3), (0, 3), (1, 2)]) {
        final next = engine.moveNuts(states.last, a, b);
        if (!identical(next, states.last)) states.add(next);
      }
      expect(states.length, 5);
      var s = states.last;
      for (final expected in states.reversed.skip(1)) {
        s = engine.undoMove(s);
        expect(engine.getPuzzleSnapshot(s), engine.getPuzzleSnapshot(expected));
      }
      expect(engine.undoMove(s), same(s));
    });

    test('undo hides a mystery nut again and re-locks a bolt', () {
      final s = customBoard([
        Bolt(
          id: 0,
          capacity: 3,
          nuts: const [
            Nut(id: 0, colorId: 1, isMystery: true),
            Nut(id: 1, colorId: 0),
          ],
        ),
        bolt(1, '00', cap: 3, firstNut: 10),
        bolt(2, '', cap: 3, unlockAt: 1),
        bolt(3, '11', cap: 3, firstNut: 20),
      ]);
      final next = engine.moveNuts(s, 0, 1);
      expect(next.bolts[0].nuts[0].isMystery, isFalse);
      expect(next.bolts[2].isLocked, isFalse);
      final back = engine.undoMove(next);
      expect(back.bolts[0].nuts[0].isMystery, isTrue);
      expect(back.bolts[2].isLocked, isTrue);
    });

    test('restart returns to the start and clears history', () {
      final start = board(['0110', '1001', '']);
      var s = engine.moveNuts(start, 0, 2);
      s = engine.restartLevel(engine.selectBolt(s, 1));
      expect(colors(s), colors(start));
      expect(s.moveCount, 0);
      expect(s.undoHistory, isEmpty);
      expect(s.selectedBoltId, isNull);
    });

    test('an extra bolt is added once and survives undo and restart', () {
      var s = engine.moveNuts(board(['0110', '1001', '']), 0, 2);
      s = engine.addExtraBolt(s);
      expect(s.bolts.length, 4);
      expect(s.bolts.last.isTemporary, isTrue);
      expect(engine.addExtraBolt(s), same(s), reason: 'limit reached');
      s = engine.moveNuts(s, 1, 3);
      expect(colors(s), ['011', '100', '0', '1']);
      s = engine.undoMove(engine.undoMove(s));
      expect(colors(s), ['0110', '1001', '', '']);
      expect(colors(engine.restartLevel(s)), ['0110', '1001', '', '']);
    });
  });

  group('special mechanics', () {
    test('a locked bolt opens after enough finished colours', () {
      var s = customBoard([
        bolt(0, '00', cap: 3),
        bolt(1, '10', cap: 3, firstNut: 10),
        bolt(2, '11', cap: 3, firstNut: 20),
        bolt(3, '', cap: 3, unlockAt: 1),
      ]);
      expect(check(s, 1, 3), MoveCheck.destinationLocked);
      s = engine.moveNuts(s, 1, 0);
      expect(s.bolts[3].isLocked, isFalse);
      expect(check(s, 1, 3), MoveCheck.valid);
    });

    test('a frozen nut blocks its bolt until it thaws', () {
      var s = customBoard([
        Bolt(
          id: 0,
          capacity: 3,
          nuts: const [Nut(id: 0, colorId: 1, unlockAt: 1)],
        ),
        bolt(1, '00', cap: 3, firstNut: 10),
        bolt(2, '110', cap: 3, firstNut: 20),
      ]);
      expect(check(s, 0, 1), MoveCheck.nutLocked);
      s = engine.moveNuts(s, 2, 1);
      expect(s.bolts[0].topNut!.isLocked, isFalse);
      expect(check(s, 0, 2), MoveCheck.valid);
    });

    test('gradual reveal uncovers one nut per bolt for a finished colour', () {
      Nut hidden(int id, int c) => Nut(id: id, colorId: c, isMystery: true);
      var s = customBoard([
        Bolt(
          id: 0,
          capacity: 5,
          nuts: [
            hidden(0, 1),
            hidden(1, 2),
            hidden(2, 1),
            const Nut(id: 3, colorId: 2),
          ],
        ),
        bolt(1, '00', cap: 5, firstNut: 10),
        bolt(2, '120', cap: 5, firstNut: 20),
      ], rules: const PuzzleRules(revealRule: MysteryRevealRule.gradual));
      s = engine.moveNuts(s, 2, 1);
      expect(
        [for (final n in s.bolts[0].nuts) n.isMystery],
        [true, true, false, false],
      );
    });

    test('tall bolts take more nuts than short ones', () {
      final s = customBoard([
        bolt(0, '0000', cap: 5),
        bolt(1, '1110', cap: 4, firstNut: 10),
        bolt(2, '1', cap: 1, firstNut: 20),
      ]);
      expect(check(s, 1, 0), MoveCheck.valid);
      expect(check(s, 1, 2), MoveCheck.destinationFull);
    });
  });

  group('completion', () {
    test('needs every colour together on its own bolt', () {
      expect(engine.checkLevelCompletion(board(['00', '11', ''])), isTrue);
      // Single-coloured bolts, but colour 0 is split over two of them.
      expect(engine.checkLevelCompletion(board(['0', '0', '11'])), isFalse);
      expect(engine.checkLevelCompletion(board(['01', '10', ''])), isFalse);
    });

    test('rejects missing nuts and locked leftovers', () {
      final start = board(['00', '11', '']);
      final missing = start.copyWith(
        bolts: [bolt(0, '0'), ...start.bolts.skip(1)],
      );
      expect(engine.checkLevelCompletion(missing), isFalse);
      const frozen = Bolt(
        id: 0,
        capacity: 2,
        nuts: [Nut(id: 0, colorId: 0, unlockAt: 3)],
      );
      expect(engine.validator.isSolved([frozen]), isFalse);
    });
  });

  group('snapshots', () {
    test('survive JSON and rebuild the undo history', () {
      final start = board(['0110', '1001', '']);
      var s = engine.moveNuts(engine.moveNuts(start, 0, 2), 1, 2);
      s = engine.moveNuts(s, 0, 1);
      final snapshot = PuzzleSnapshot.fromJson(
        engine.getPuzzleSnapshot(s).toJson(),
      );
      expect(snapshot, engine.getPuzzleSnapshot(s));
      var restored = engine.restorePuzzleSnapshot(
        start,
        snapshot,
        moves: engine.history.toOptions(s.undoHistory),
      );
      expect(restored.undoHistory.length, s.undoHistory.length);
      while (restored.undoHistory.isNotEmpty) {
        restored = engine.undoMove(restored);
      }
      expect(colors(restored), colors(start));
    });

    test('keep the board but drop a history that does not fit', () {
      final start = board(['0110', '1001', '']);
      final s = engine.moveNuts(start, 0, 2);
      final restored = engine.restorePuzzleSnapshot(
        start,
        engine.getPuzzleSnapshot(s),
        moves: const [MoveOption(1, 2)],
      );
      expect(colors(restored), colors(s));
      expect(restored.undoHistory, isEmpty);
    });
  });
}
