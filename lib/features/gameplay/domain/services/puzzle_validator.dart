import '../entities/bolt.dart';
import '../entities/puzzle_state.dart';

/// Why a move is or is not allowed.
enum MoveCheck {
  valid,
  gameOver,
  paused,
  outOfMoves,
  unknownBolt,
  sameBolt,
  sourceEmpty,
  sourceLocked,
  nutLocked,
  destinationLocked,
  destinationFull,
  colorMismatch,
}

/// Rule checks shared by the engine, tools and tests. Never mutates anything.
class PuzzleValidator {
  const PuzzleValidator();

  MoveCheck checkSource(PuzzleState s, int boltId) {
    if (s.isCompleted) return MoveCheck.gameOver;
    if (s.isPaused) return MoveCheck.paused;
    if (s.isOutOfMoves) return MoveCheck.outOfMoves;
    final bolt = s.boltById(boltId);
    if (bolt == null) return MoveCheck.unknownBolt;
    if (bolt.isLocked) return MoveCheck.sourceLocked;
    if (bolt.isEmpty) return MoveCheck.sourceEmpty;
    if (bolt.topNut!.isLocked) return MoveCheck.nutLocked;
    return MoveCheck.valid;
  }

  MoveCheck checkMove(PuzzleState s, int sourceId, int destinationId) {
    final source = checkSource(s, sourceId);
    if (source != MoveCheck.valid) return source;
    if (sourceId == destinationId) return MoveCheck.sameBolt;
    final dest = s.boltById(destinationId);
    if (dest == null) return MoveCheck.unknownBolt;
    if (dest.isLocked) return MoveCheck.destinationLocked;
    if (dest.isFull) return MoveCheck.destinationFull;
    if (dest.isNotEmpty &&
        dest.topNut!.colorId != s.boltById(sourceId)!.topNut!.colorId) {
      return MoveCheck.colorMismatch;
    }
    return MoveCheck.valid;
  }

  /// Number of nuts of each colour on the board.
  Map<int, int> colorCounts(Iterable<Bolt> bolts) {
    final counts = <int, int>{};
    for (final b in bolts) {
      for (final n in b.nuts) {
        counts[n.colorId] = (counts[n.colorId] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// A bolt is complete when it holds every nut of one colour and nothing else.
  bool isBoltComplete(Bolt bolt, Map<int, int> counts) =>
      bolt.isSingleColor && bolt.nuts.length == counts[bolt.nuts.first.colorId];

  int completedColorCount(Iterable<Bolt> bolts) {
    final counts = colorCounts(bolts);
    return bolts.where((b) => isBoltComplete(b, counts)).length;
  }

  /// True when every colour is gathered on its own bolt, nothing is locked and
  /// (when [expectedCounts] is given) no nut went missing.
  bool isSolved(Iterable<Bolt> bolts, {Map<int, int>? expectedCounts}) {
    final counts = colorCounts(bolts);
    if (counts.isEmpty) return false;
    if (expectedCounts != null) {
      if (expectedCounts.length != counts.length) return false;
      for (final e in expectedCounts.entries) {
        if (counts[e.key] != e.value) return false;
      }
    }
    for (final b in bolts) {
      if (b.isEmpty) continue;
      if (b.isLocked || b.nuts.length > b.capacity) return false;
      if (b.nuts.any((n) => n.isLocked)) return false;
      if (!isBoltComplete(b, counts)) return false;
    }
    return true;
  }
}
