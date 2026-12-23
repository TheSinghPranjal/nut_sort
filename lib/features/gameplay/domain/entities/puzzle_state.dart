import 'bolt.dart';
import 'move.dart';
import 'puzzle_rules.dart';

/// Full immutable state of a puzzle in play. Only PuzzleEngine creates new
/// versions of it.
class PuzzleState {
  const PuzzleState({
    required this.levelId,
    required this.bolts,
    required this.initialBolts,
    this.rules = PuzzleRules.standard,
    this.selectedBoltId,
    this.moveCount = 0,
    this.undoHistory = const [],
    this.isCompleted = false,
    this.isPaused = false,
  });

  final int levelId;
  final List<Bolt> bolts;

  /// Starting arrangement, including any bolts added by power-ups.
  final List<Bolt> initialBolts;
  final PuzzleRules rules;
  final int? selectedBoltId;
  final int moveCount;
  final List<Move> undoHistory;
  final bool isCompleted;
  final bool isPaused;

  bool get isOutOfMoves =>
      !isCompleted && rules.moveLimit != null && moveCount >= rules.moveLimit!;

  int? get movesLeft =>
      rules.moveLimit == null ? null : rules.moveLimit! - moveCount;

  Bolt? boltById(int id) {
    for (final b in bolts) {
      if (b.id == id) return b;
    }
    return null;
  }

  int get extraBoltCount => initialBolts.where((b) => b.isTemporary).length;

  PuzzleState copyWith({
    List<Bolt>? bolts,
    List<Bolt>? initialBolts,
    int? Function()? selectedBoltId,
    int? moveCount,
    List<Move>? undoHistory,
    bool? isCompleted,
    bool? isPaused,
  }) => PuzzleState(
    levelId: levelId,
    rules: rules,
    bolts: bolts ?? this.bolts,
    initialBolts: initialBolts ?? this.initialBolts,
    selectedBoltId: selectedBoltId == null
        ? this.selectedBoltId
        : selectedBoltId(),
    moveCount: moveCount ?? this.moveCount,
    undoHistory: undoHistory ?? this.undoHistory,
    isCompleted: isCompleted ?? this.isCompleted,
    isPaused: isPaused ?? this.isPaused,
  );
}
