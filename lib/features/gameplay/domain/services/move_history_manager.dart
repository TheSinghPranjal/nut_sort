import '../entities/bolt.dart';
import '../entities/move.dart';

/// Pure operations on the undo history. Lists are never mutated in place.
class MoveHistoryManager {
  const MoveHistoryManager();

  List<Move> record(List<Move> history, Move move) =>
      List.unmodifiable([...history, move]);

  Move? latest(List<Move> history) => history.isEmpty ? null : history.last;

  List<Move> removeLatest(List<Move> history) => history.isEmpty
      ? history
      : List.unmodifiable(history.take(history.length - 1));

  /// A bolt added mid-game belongs to the whole attempt, so it is added
  /// (empty) to every recorded state. Undo therefore never removes it.
  List<Move> withExtraBolt(List<Move> history, Bolt bolt) => List.unmodifiable([
    for (final m in history)
      Move(
        sourceBoltId: m.sourceBoltId,
        destinationBoltId: m.destinationBoltId,
        movedNutIds: m.movedNutIds,
        previousState: m.previousState.withBolt(bolt),
      ),
  ]);

  /// Compact form used for saving; the engine can replay it.
  List<MoveOption> toOptions(List<Move> history) => [
    for (final m in history) MoveOption(m.sourceBoltId, m.destinationBoltId),
  ];
}
