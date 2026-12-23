import 'move.dart';
import 'puzzle_snapshot.dart';

/// An unfinished attempt, stored after every change so nothing is lost if the
/// app is killed.
class SavedGame {
  const SavedGame({
    required this.snapshot,
    required this.levelSignature,
    required this.moves,
    required this.undosLeft,
  });

  final PuzzleSnapshot snapshot;

  /// Must match the current level data, otherwise the save is ignored.
  final String levelSignature;

  /// Moves since the start; replayed to rebuild the undo history.
  final List<MoveOption> moves;
  final int undosLeft;

  Map<String, dynamic> toJson() => {
    'board': snapshot.toJson(),
    'signature': levelSignature,
    'moves': moves.join(' '),
    'undos': undosLeft,
  };

  factory SavedGame.fromJson(Map<String, dynamic> j) => SavedGame(
    snapshot: PuzzleSnapshot.fromJson(j['board'] as Map<String, dynamic>),
    levelSignature: j['signature'] as String,
    moves: [
      for (final m in (j['moves'] as String).split(' '))
        if (m.isNotEmpty)
          MoveOption(
            int.parse(m.split('>').first),
            int.parse(m.split('>').last),
          ),
    ],
    undosLeft: j['undos'] as int,
  );
}
