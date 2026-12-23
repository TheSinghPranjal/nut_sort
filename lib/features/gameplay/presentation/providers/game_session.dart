import '../../../levels/domain/level_config.dart';
import '../../../rewards/domain/reward_policy.dart';
import '../../domain/entities/move.dart';
import '../../domain/entities/puzzle_state.dart';
import 'board_event.dart';

enum HintStatus { none, thinking, shown, deadEnd, unknown }

class LevelResult {
  const LevelResult({
    required this.moves,
    required this.stars,
    required this.reward,
    required this.hasNextLevel,
  });

  final int moves;
  final int stars;

  /// Empty when this level had already paid out.
  final LevelReward reward;
  final bool hasNextLevel;
}

/// Everything the gameplay screen shows for one attempt at a level.
class GameSession {
  const GameSession({
    required this.level,
    required this.puzzle,
    required this.undosLeft,
    this.events = const [],
    this.hint,
    this.hintStatus = HintStatus.none,
    this.isStuck = false,
    this.result,
    this.resultReady = false,
  });

  final LevelConfig level;
  final PuzzleState puzzle;
  final int undosLeft;

  /// Most recent board events, oldest first (bounded).
  final List<BoardEvent> events;
  final MoveOption? hint;
  final HintStatus hintStatus;

  /// No legal move is left.
  final bool isStuck;
  final LevelResult? result;

  /// The winning nut has landed, so the victory popup may open.
  final bool resultReady;

  bool get canUndo => puzzle.undoHistory.isNotEmpty && !puzzle.isCompleted;

  GameSession copyWith({
    PuzzleState? puzzle,
    int? undosLeft,
    List<BoardEvent>? events,
    MoveOption? Function()? hint,
    HintStatus? hintStatus,
    bool? isStuck,
    LevelResult? result,
    bool? resultReady,
  }) => GameSession(
    level: level,
    puzzle: puzzle ?? this.puzzle,
    undosLeft: undosLeft ?? this.undosLeft,
    events: events ?? this.events,
    hint: hint == null ? this.hint : hint(),
    hintStatus: hintStatus ?? this.hintStatus,
    isStuck: isStuck ?? this.isStuck,
    result: result ?? this.result,
    resultReady: resultReady ?? this.resultReady,
  );
}
