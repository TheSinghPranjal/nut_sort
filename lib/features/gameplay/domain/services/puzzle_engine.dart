import '../entities/bolt.dart';
import '../entities/move.dart';
import '../entities/nut.dart';
import '../entities/puzzle_rules.dart';
import '../entities/puzzle_snapshot.dart';
import '../entities/puzzle_state.dart';
import 'move_history_manager.dart';
import 'puzzle_validator.dart';

/// The rules of Nut Sort. Stateless and deterministic: every operation takes a
/// [PuzzleState] and returns a new one, or the *same instance* when the
/// request is not allowed.
class PuzzleEngine {
  const PuzzleEngine({
    this.validator = const PuzzleValidator(),
    this.history = const MoveHistoryManager(),
  });

  final PuzzleValidator validator;
  final MoveHistoryManager history;

  /// Starts a puzzle from an arrangement of bolts.
  PuzzleState start({
    required int levelId,
    required List<Bolt> bolts,
    PuzzleRules rules = PuzzleRules.standard,
  }) {
    final settled = _settle(bolts, rules, completedBefore: 0);
    return PuzzleState(
      levelId: levelId,
      bolts: settled,
      initialBolts: settled,
      rules: rules,
    );
  }

  // --- Selection -------------------------------------------------------------

  bool canSelect(PuzzleState s, int boltId) =>
      validator.checkSource(s, boltId) == MoveCheck.valid;

  PuzzleState selectBolt(PuzzleState s, int boltId) =>
      canSelect(s, boltId) ? s.copyWith(selectedBoltId: () => boltId) : s;

  PuzzleState clearSelection(PuzzleState s) =>
      s.selectedBoltId == null ? s : s.copyWith(selectedBoltId: () => null);

  // --- Moves -----------------------------------------------------------------

  bool isValidMove(PuzzleState s, int sourceId, int destinationId) =>
      validator.checkMove(s, sourceId, destinationId) == MoveCheck.valid;

  /// How many nuts a move carries: the run of matching nuts on top of
  /// [sourceId], limited by the space on [destinationId]. Nuts that are still
  /// hidden or frozen stay behind. 0 when the move is not allowed.
  int movableCount(PuzzleState s, int sourceId, int destinationId) {
    if (!isValidMove(s, sourceId, destinationId)) return 0;
    final nuts = s.boltById(sourceId)!.nuts;
    final target = s.boltById(destinationId)!;
    final room = target.capacity - target.nuts.length;
    var count = 1;
    while (count < room && count < nuts.length) {
      final next = nuts[nuts.length - 1 - count];
      if (next.colorId != nuts.last.colorId ||
          next.isMystery ||
          next.isLocked) {
        break;
      }
      count++;
    }
    return count;
  }

  /// Moves the top nut of [sourceId] together with the matching nuts directly
  /// below it (see [movableCount]). Counts as one move.
  PuzzleState moveNuts(PuzzleState s, int sourceId, int destinationId) {
    final count = movableCount(s, sourceId, destinationId);
    if (count == 0) return s;
    final source = s.boltById(sourceId)!.nuts;
    final stay = source.length - count;
    final carried = source.sublist(stay).reversed.toList();
    final completedBefore = validator.completedColorCount(s.bolts);
    final moved = [
      for (final b in s.bolts)
        if (b.id == sourceId)
          b.copyWith(nuts: b.nuts.sublist(0, stay))
        else if (b.id == destinationId)
          b.copyWith(nuts: [...b.nuts, ...carried])
        else
          b,
    ];
    final next = s.copyWith(
      bolts: _settle(moved, s.rules, completedBefore: completedBefore),
      selectedBoltId: () => null,
      moveCount: s.moveCount + 1,
      undoHistory: history.record(
        s.undoHistory,
        Move(
          sourceBoltId: sourceId,
          destinationBoltId: destinationId,
          movedNutIds: [for (final n in carried) n.id],
          previousState: getPuzzleSnapshot(clearSelection(s)),
        ),
      ),
    );
    return next.copyWith(isCompleted: checkLevelCompletion(next));
  }

  /// Plays solver [moves], which look through mystery covers. Where a hidden
  /// nut splits a run, the same move is repeated once the nut is uncovered.
  /// The moves really needed are in the returned state's history.
  PuzzleState playSolution(PuzzleState s, List<MoveOption> moves) {
    for (final m in moves) {
      final color = s.boltById(m.sourceBoltId)?.topNut?.colorId;
      while (s.boltById(m.sourceBoltId)?.topNut?.colorId == color) {
        final next = moveNuts(s, m.sourceBoltId, m.destinationBoltId);
        if (identical(next, s)) break;
        s = next;
      }
    }
    return s;
  }

  /// Restores the exact board, hidden colours and locks before the last move.
  /// The selection is cleared so no nut is left lifted.
  PuzzleState undoMove(PuzzleState s) {
    final last = history.latest(s.undoHistory);
    if (last == null || s.isCompleted || s.isPaused) return s;
    return s.copyWith(
      bolts: last.previousState.bolts,
      moveCount: last.previousState.moveCount,
      selectedBoltId: () => last.previousState.selectedBoltId,
      undoHistory: history.removeLatest(s.undoHistory),
      isCompleted: false,
    );
  }

  /// Back to the starting arrangement. Added bolts stay for the whole attempt.
  PuzzleState restartLevel(PuzzleState s) => PuzzleState(
    levelId: s.levelId,
    rules: s.rules,
    bolts: s.initialBolts,
    initialBolts: s.initialBolts,
  );

  /// Adds one empty temporary bolt, at most [maxExtra] per attempt. It stays
  /// until the level is left or finished; undo and restart both keep it.
  PuzzleState addExtraBolt(PuzzleState s, {int maxExtra = 1, int? capacity}) {
    if (s.isCompleted || s.isPaused || s.extraBoltCount >= maxExtra) return s;
    final nextId = s.bolts.map((b) => b.id).reduce((a, b) => a > b ? a : b) + 1;
    final bolt = Bolt(
      id: nextId,
      nuts: const [],
      capacity:
          capacity ??
          s.bolts.map((b) => b.capacity).reduce((a, b) => a < b ? a : b),
      isTemporary: true,
    );
    return s.copyWith(
      bolts: List.unmodifiable([...s.bolts, bolt]),
      initialBolts: List.unmodifiable([...s.initialBolts, bolt]),
      undoHistory: history.withExtraBolt(s.undoHistory, bolt),
    );
  }

  PuzzleState setPaused(PuzzleState s, bool paused) =>
      s.isPaused == paused ? s : s.copyWith(isPaused: paused);

  // --- Queries ---------------------------------------------------------------

  bool checkLevelCompletion(PuzzleState s) => validator.isSolved(
    s.bolts,
    expectedCounts: validator.colorCounts(s.initialBolts),
  );

  List<MoveOption> getAvailableMoves(PuzzleState s) => [
    for (final from in s.bolts)
      if (canSelect(s, from.id))
        for (final to in s.bolts)
          if (isValidMove(s, from.id, to.id)) MoveOption(from.id, to.id),
  ];

  List<int> validDestinations(PuzzleState s, int sourceId) => [
    for (final b in s.bolts)
      if (isValidMove(s, sourceId, b.id)) b.id,
  ];

  // --- Snapshots -------------------------------------------------------------

  PuzzleSnapshot getPuzzleSnapshot(PuzzleState s) => PuzzleSnapshot(
    levelId: s.levelId,
    bolts: s.bolts,
    moveCount: s.moveCount,
    selectedBoltId: s.selectedBoltId,
    isCompleted: s.isCompleted,
  );

  /// Rebuilds a puzzle from [snapshot]. [initial] is the fresh level, including
  /// any extra bolts. When [moves] replays to exactly the snapshot, the undo
  /// history is rebuilt too; otherwise the board is restored without it.
  PuzzleState restorePuzzleSnapshot(
    PuzzleState initial,
    PuzzleSnapshot snapshot, {
    List<MoveOption> moves = const [],
  }) {
    if (initial.levelId != snapshot.levelId) return initial;
    var replay = initial;
    for (final m in moves) {
      replay = moveNuts(replay, m.sourceBoltId, m.destinationBoltId);
    }
    final matches =
        getPuzzleSnapshot(replay) ==
        getPuzzleSnapshot(
          initial.copyWith(
            bolts: snapshot.bolts,
            moveCount: snapshot.moveCount,
            isCompleted: snapshot.isCompleted,
            selectedBoltId: () => null,
          ),
        );
    return initial.copyWith(
      bolts: snapshot.bolts,
      moveCount: snapshot.moveCount,
      selectedBoltId: () => snapshot.selectedBoltId,
      isCompleted: snapshot.isCompleted,
      undoHistory: matches ? replay.undoHistory : const [],
    );
  }

  // --- Board settling --------------------------------------------------------

  /// Applies consequences of a board change: unlocks and colour reveals.
  List<Bolt> _settle(
    List<Bolt> bolts,
    PuzzleRules rules, {
    required int completedBefore,
  }) {
    final counts = validator.colorCounts(bolts);
    final completed = validator.completedColorCount(bolts);
    final extraReveal =
        rules.revealRule == MysteryRevealRule.gradual &&
        completed > completedBefore;
    return List.unmodifiable([
      for (final b in bolts)
        _settleBolt(
          b,
          completed: completed,
          boltDone: validator.isBoltComplete(b, counts),
          extraReveal: extraReveal,
        ),
    ]);
  }

  Bolt _settleBolt(
    Bolt b, {
    required int completed,
    required bool boltDone,
    required bool extraReveal,
  }) {
    var changed = false;
    var bonus = extraReveal ? 1 : 0;
    final nuts = List<Nut>.of(b.nuts);
    for (var i = nuts.length - 1; i >= 0; i--) {
      var n = nuts[i];
      if (n.isLocked && completed >= n.unlockAt) {
        n = n.copyWith(isLocked: false);
      }
      if (n.isMystery) {
        final isTop = i == nuts.length - 1;
        if (isTop || boltDone) {
          n = n.copyWith(isMystery: false);
        } else if (bonus > 0) {
          bonus--;
          n = n.copyWith(isMystery: false);
        }
      }
      if (!identical(n, nuts[i])) {
        nuts[i] = n;
        changed = true;
      }
    }
    final unlock = b.isLocked && completed >= b.unlockAt;
    if (!changed && !unlock) return b;
    return b.copyWith(
      nuts: changed ? nuts : null,
      isLocked: unlock ? false : null,
    );
  }
}
