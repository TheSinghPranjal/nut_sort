import 'bolt.dart';

/// Complete, serialisable picture of the board at one moment.
class PuzzleSnapshot {
  const PuzzleSnapshot({
    required this.levelId,
    required this.bolts,
    required this.moveCount,
    this.selectedBoltId,
    this.isCompleted = false,
  });

  final int levelId;
  final List<Bolt> bolts;
  final int moveCount;
  final int? selectedBoltId;
  final bool isCompleted;

  PuzzleSnapshot withBolt(Bolt bolt) => PuzzleSnapshot(
    levelId: levelId,
    bolts: List.unmodifiable([...bolts, bolt]),
    moveCount: moveCount,
    selectedBoltId: selectedBoltId,
    isCompleted: isCompleted,
  );

  Map<String, dynamic> toJson() => {
    'level': levelId,
    'bolts': [for (final b in bolts) b.toJson()],
    'moves': moveCount,
    if (selectedBoltId != null) 'selected': selectedBoltId,
    if (isCompleted) 'done': true,
  };

  factory PuzzleSnapshot.fromJson(Map<String, dynamic> j) => PuzzleSnapshot(
    levelId: j['level'] as int,
    bolts: List.unmodifiable([
      for (final b in j['bolts'] as List)
        Bolt.fromJson(Map<String, dynamic>.from(b as Map)),
    ]),
    moveCount: j['moves'] as int,
    selectedBoltId: j['selected'] as int?,
    isCompleted: j['done'] == true,
  );

  @override
  bool operator ==(Object other) {
    if (other is! PuzzleSnapshot ||
        other.levelId != levelId ||
        other.moveCount != moveCount ||
        other.selectedBoltId != selectedBoltId ||
        other.isCompleted != isCompleted ||
        other.bolts.length != bolts.length) {
      return false;
    }
    for (var i = 0; i < bolts.length; i++) {
      if (bolts[i] != other.bolts[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    levelId,
    moveCount,
    selectedBoltId,
    isCompleted,
    Object.hashAll(bolts),
  );
}
