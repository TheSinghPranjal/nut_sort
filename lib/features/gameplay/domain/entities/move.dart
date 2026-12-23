import 'puzzle_snapshot.dart';

/// A possible or planned move between two bolts. It carries the whole run of
/// matching nuts on top of the source, as far as they fit.
class MoveOption {
  const MoveOption(this.sourceBoltId, this.destinationBoltId);

  final int sourceBoltId;
  final int destinationBoltId;

  @override
  bool operator ==(Object other) =>
      other is MoveOption &&
      other.sourceBoltId == sourceBoltId &&
      other.destinationBoltId == destinationBoltId;

  @override
  int get hashCode => Object.hash(sourceBoltId, destinationBoltId);

  @override
  String toString() => '$sourceBoltId>$destinationBoltId';
}

/// A move that was performed, with everything needed to reverse it.
class Move {
  const Move({
    required this.sourceBoltId,
    required this.destinationBoltId,
    required this.movedNutIds,
    required this.previousState,
  });

  final int sourceBoltId;
  final int destinationBoltId;

  /// In the order they left the source: its top nut first.
  final List<int> movedNutIds;
  final PuzzleSnapshot previousState;
}
