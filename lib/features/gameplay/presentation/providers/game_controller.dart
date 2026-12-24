import 'dart:async';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_manager.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../levels/domain/level_config.dart';
import '../../../levels/presentation/providers/level_providers.dart';
import '../../../powerups/presentation/providers/power_up_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../domain/entities/bolt.dart';
import '../../domain/entities/puzzle_state.dart';
import '../../domain/entities/saved_game.dart';
import '../../domain/repositories/saved_game_repository.dart';
import '../../domain/services/puzzle_engine.dart';
import '../../domain/services/puzzle_solver.dart';
import '../../domain/usecases/find_hint.dart';
import 'board_event.dart';
import 'game_session.dart';

/// Provided by the composition root (app/bootstrap.dart).
final savedGameRepositoryProvider = Provider<SavedGameRepository>(
  (ref) =>
      throw UnimplementedError('savedGameRepositoryProvider not overridden'),
);

/// Runs the solver away from the UI thread. Tests replace it with a direct call.
final hintFinderProvider = Provider<Future<HintResult> Function(List<Bolt>)>(
  (ref) => _findHintInBackground,
);

// Top-level so the closure captures nothing but the (sendable) bolts.
Future<HintResult> _findHintInBackground(List<Bolt> bolts) =>
    Isolate.run(() => findHint(bolts));

final gameControllerProvider = NotifierProvider.autoDispose
    .family<GameController, GameSession, int>(GameController.new);

/// Outcome of a power-up button press; the UI explains the failures.
enum PowerUpOutcome {
  applied,
  busy,
  nothingToUndo,
  needsMore,
  limitReached,
  lockedUntilLevel,
}

/// Connects player input to PuzzleEngine for one level, and publishes sound,
/// haptics, rewards and saves. All rules live in the domain layer.
class GameController extends AutoDisposeFamilyNotifier<GameSession, int> {
  static const _engine = PuzzleEngine();
  static const _maxEvents = 24;

  /// A nut whose landing was never reported is released after this long, so an
  /// interrupted animation cannot lock the board.
  static const _flightTimeout = Duration(milliseconds: 1200);

  int _seq = 0;
  int _hintToken = 0;
  final Map<int, DateTime> _inFlight = {};

  @override
  GameSession build(int levelId) {
    ref.onDispose(() => _hintToken++);
    final level = ref.watch(levelManagerProvider).level(levelId);
    final resumed = _resume(level);
    if (resumed != null) return resumed;
    return _fresh(level);
  }

  AudioManager get _audio => ref.read(audioManagerProvider);
  HapticService get _haptics => ref.read(hapticServiceProvider);
  SavedGameRepository get _saves => ref.read(savedGameRepositoryProvider);

  // --- Lifecycle -------------------------------------------------------------

  PuzzleState _startPuzzle(LevelConfig level) =>
      _engine.start(levelId: level.id, bolts: level.bolts, rules: level.rules);

  GameSession _fresh(LevelConfig level) => GameSession(
    level: level,
    puzzle: _startPuzzle(level),
    undosLeft: GameConstants.freeUndosPerAttempt,
    events: [BoardResetEvent(++_seq)],
  );

  GameSession? _resume(LevelConfig level) {
    final saved = _saves.load(level.id);
    if (saved == null ||
        saved.snapshot.isCompleted ||
        saved.levelSignature != level.signature) {
      return null;
    }
    var initial = _startPuzzle(level);
    for (final b in saved.snapshot.bolts.where((b) => b.isTemporary)) {
      initial = _engine.addExtraBolt(
        initial,
        maxExtra: GameConstants.maxExtraBolts,
        capacity: b.capacity,
      );
    }
    final puzzle = _engine.clearSelection(
      _engine.restorePuzzleSnapshot(
        initial,
        saved.snapshot,
        moves: saved.moves,
      ),
    );
    return GameSession(
      level: level,
      puzzle: puzzle,
      undosLeft: saved.undosLeft,
      events: [BoardResetEvent(++_seq)],
      isStuck: _isStuck(puzzle),
    );
  }

  /// Marks the level as the one "Continue" returns to, and saves its board.
  void open() {
    ref.read(progressProvider.notifier).markPlayed(state.level.id);
    _persist();
  }

  void restart() {
    if (state.puzzle.isCompleted) return;
    _cancelHint();
    _inFlight.clear();
    state = GameSession(
      level: state.level,
      puzzle: _engine.restartLevel(state.puzzle),
      undosLeft: GameConstants.freeUndosPerAttempt,
      events: _withEvent(BoardResetEvent(++_seq)),
    );
    _audio.play(Sfx.undo);
    _persist();
  }

  /// Plays a finished level again from the beginning.
  void replay() {
    _cancelHint();
    _inFlight.clear();
    state = _fresh(state.level);
    open();
  }

  void setPaused(bool paused) =>
      state = state.copyWith(puzzle: _engine.setPaused(state.puzzle, paused));

  // --- Input -----------------------------------------------------------------

  void tapBolt(int boltId) {
    final s = state.puzzle;
    if (s.isCompleted || s.isPaused) return;
    final selected = s.selectedBoltId;
    if (selected == null) {
      if (!_select(boltId) && !(s.boltById(boltId)?.isEmpty ?? true)) {
        _reject(boltId);
      }
    } else if (selected == boltId) {
      deselect();
    } else if (_engine.isValidMove(s, selected, boltId)) {
      _move(selected, boltId);
    } else {
      // Not a legal target: shake it, and pick up its own top nut if it has
      // one, so the player can carry on from there.
      _reject(boltId);
      if (_canPickUp(boltId)) {
        state = state.copyWith(
          puzzle: _engine.selectBolt(state.puzzle, boltId),
        );
      }
    }
  }

  /// Starts a drag. Returns false when the bolt has no nut to pick up.
  bool beginDrag(int boltId) => _select(boltId);

  /// Ends a drag over [targetBoltId] (null when dropped outside every bolt).
  /// Returns true when the drop was a legal move.
  bool endDrag(int sourceBoltId, int? targetBoltId) {
    if (state.puzzle.selectedBoltId != sourceBoltId) return false;
    if (targetBoltId != null &&
        targetBoltId != sourceBoltId &&
        _engine.isValidMove(state.puzzle, sourceBoltId, targetBoltId)) {
      _move(sourceBoltId, targetBoltId);
      return true;
    }
    if (targetBoltId != null && targetBoltId != sourceBoltId) {
      _reject(targetBoltId);
    }
    state = state.copyWith(puzzle: _engine.clearSelection(state.puzzle));
    return false;
  }

  void deselect() {
    if (state.puzzle.selectedBoltId == null) return;
    state = state.copyWith(puzzle: _engine.clearSelection(state.puzzle));
    _audio.play(Sfx.tap);
  }

  Set<int> validDestinations() {
    final from = state.puzzle.selectedBoltId;
    return from == null
        ? const {}
        : _engine.validDestinations(state.puzzle, from).toSet();
  }

  /// A nut in the air cannot be picked up again.
  bool _canPickUp(int boltId) {
    if (!_engine.canSelect(state.puzzle, boltId)) return false;
    _releaseStaleFlights();
    return !_inFlight.containsKey(state.puzzle.boltById(boltId)!.topNut!.id);
  }

  void _releaseStaleFlights() {
    final now = DateTime.now();
    _inFlight.removeWhere((_, since) => now.difference(since) > _flightTimeout);
  }

  bool _select(int boltId) {
    if (!_canPickUp(boltId)) return false;
    state = state.copyWith(puzzle: _engine.selectBolt(state.puzzle, boltId));
    _audio.play(Sfx.select);
    _haptics.play(Haptic.selection);
    return true;
  }

  void _reject(int boltId) {
    state = state.copyWith(
      events: _withEvent(InvalidMoveEvent(++_seq, boltId)),
    );
    _audio.play(Sfx.invalid);
    _haptics.play(Haptic.light);
  }

  void _move(int from, int to) {
    final before = state.puzzle;
    final after = _engine.moveNuts(before, from, to);
    if (identical(before, after)) return;
    _cancelHint();
    final counts = _engine.validator.colorCounts(after.bolts);
    final target = after.boltById(to)!;
    final colorDone = _engine.validator.isBoltComplete(target, counts);
    state = state.copyWith(
      puzzle: after,
      isStuck: _isStuck(after),
      events: _withEvents([
        ..._launch(before, from, to, after.undoHistory.last.movedNutIds.length),
        if (colorDone) BoltCompletedEvent(++_seq, to),
      ]),
    );
    _audio.play(Sfx.lift);
    if (after.isCompleted) {
      _finish(after);
    } else {
      _persist();
    }
  }

  /// Puts the top [count] nuts of [from] in the air, top nut first.
  List<NutMovedEvent> _launch(PuzzleState before, int from, int to, int count) {
    final source = before.boltById(from)!.nuts;
    final landing = before.boltById(to)!.nuts.length;
    final now = DateTime.now();
    return [
      for (var i = 0; i < count; i++)
        () {
          final nut = source[source.length - 1 - i];
          _inFlight[nut.id] = now;
          return NutMovedEvent(
            ++_seq,
            nutId: nut.id,
            colorId: nut.colorId,
            fromBoltId: from,
            toBoltId: to,
            fromSlot: source.length - 1 - i,
            toSlot: landing + i,
            wasLifted: i == 0 && before.selectedBoltId == from,
            order: i,
          );
        }(),
    ];
  }

  /// The board reports each landing so sounds match what is on screen.
  void onNutLanded(NutMovedEvent event) {
    _inFlight.remove(event.nutId);
    _releaseStaleFlights();
    _audio.play(Sfx.land);
    _haptics.play(Haptic.light);
    final completed = state.events.whereType<BoltCompletedEvent>().any(
      (e) => e.boltId == event.toBoltId && e.seq == event.seq + 1,
    );
    if (state.puzzle.isCompleted) {
      if (state.resultReady || _inFlight.isNotEmpty) return;
      state = state.copyWith(resultReady: true);
      _audio.play(Sfx.victory);
      _haptics.play(Haptic.success);
    } else if (completed) {
      _audio.play(Sfx.boltComplete);
      _haptics.play(Haptic.medium);
    }
  }

  /// Rewards and progress are stored immediately, before any animation, so a
  /// win survives the app being closed during the celebration.
  void _finish(PuzzleState won) {
    final manager = ref.read(levelManagerProvider);
    final stars = manager.starsFor(state.level, won.moveCount);
    ref
        .read(progressProvider.notifier)
        .completeLevel(state.level.id, stars: stars, moves: won.moveCount);
    final reward = ref
        .read(walletProvider.notifier)
        .claimLevel(state.level, stars);
    unawaited(_saves.clear(state.level.id));
    state = state.copyWith(
      result: LevelResult(
        moves: won.moveCount,
        stars: stars,
        reward: reward,
        hasNextLevel: manager.nextLevel(state.level.id) != null,
      ),
    );
  }

  // --- Power-ups -------------------------------------------------------------

  PowerUpOutcome undo() {
    final s = state;
    _releaseStaleFlights();
    if (s.puzzle.isCompleted || s.puzzle.isPaused || _inFlight.isNotEmpty) {
      return PowerUpOutcome.busy;
    }
    if (s.undosLeft <= 0) return PowerUpOutcome.needsMore;
    if (!s.canUndo) return PowerUpOutcome.nothingToUndo;
    _cancelHint();
    final move = s.puzzle.undoHistory.last;
    final after = _engine.undoMove(s.puzzle);
    state = state.copyWith(
      puzzle: after,
      undosLeft: s.undosLeft - 1,
      isStuck: _isStuck(after),
      events: _withEvents(
        _launch(
          _engine.clearSelection(s.puzzle),
          move.destinationBoltId,
          move.sourceBoltId,
          move.movedNutIds.length,
        ),
      ),
    );
    _audio.play(Sfx.undo);
    _persist();
    return PowerUpOutcome.applied;
  }

  /// Adds a bought or ad-earned pack of undos to this attempt.
  void grantUndos(int count) {
    state = state.copyWith(undosLeft: state.undosLeft + count);
    _persist();
  }

  PowerUpOutcome addBolt() {
    final s = state;
    if (s.puzzle.isCompleted || s.puzzle.isPaused) return PowerUpOutcome.busy;
    if (s.level.id < GameConstants.extraBoltUnlockLevel) {
      return PowerUpOutcome.lockedUntilLevel;
    }
    if (s.puzzle.extraBoltCount >= GameConstants.maxExtraBolts) {
      return PowerUpOutcome.limitReached;
    }
    if (!ref.read(powerUpProvider.notifier).consumeExtraBolt()) {
      return PowerUpOutcome.needsMore;
    }
    _cancelHint();
    final after = _engine.addExtraBolt(
      s.puzzle,
      maxExtra: GameConstants.maxExtraBolts,
    );
    state = state.copyWith(
      puzzle: after,
      isStuck: _isStuck(after),
      events: _withEvent(BoltAddedEvent(++_seq, after.bolts.last.id)),
    );
    _audio.play(Sfx.addBolt);
    _haptics.play(Haptic.medium);
    _persist();
    return PowerUpOutcome.applied;
  }

  /// Looks for the next move of a real solution. A use is charged only when a
  /// move is actually shown.
  Future<PowerUpOutcome> requestHint() async {
    final s = state;
    if (s.puzzle.isCompleted || s.puzzle.isPaused) return PowerUpOutcome.busy;
    // Checked first: the button offers an ad even while the last hint shows.
    if (ref.read(powerUpProvider).hints <= 0) return PowerUpOutcome.needsMore;
    if (s.hintStatus == HintStatus.thinking ||
        s.hintStatus == HintStatus.shown) {
      return PowerUpOutcome.busy;
    }
    final token = ++_hintToken;
    state = s.copyWith(
      hintStatus: HintStatus.thinking,
      puzzle: _engine.clearSelection(s.puzzle),
    );
    HintResult found;
    try {
      found = await ref.read(hintFinderProvider)(s.puzzle.bolts);
    } catch (_) {
      found = const HintResult(SolveStatus.unknown, null);
    }
    if (token != _hintToken) return PowerUpOutcome.busy; // board has changed
    final move = found.move;
    if (move == null) {
      state = state.copyWith(
        hintStatus: found.status == SolveStatus.unsolvable
            ? HintStatus.deadEnd
            : HintStatus.unknown,
      );
      return PowerUpOutcome.applied;
    }
    ref.read(powerUpProvider.notifier).consumeHint();
    state = state.copyWith(hintStatus: HintStatus.shown, hint: () => move);
    _audio.play(Sfx.hint);
    return PowerUpOutcome.applied;
  }

  /// Plays the shown hint. Only ever called from an explicit button press.
  void playHint() {
    final move = state.hint;
    if (move == null) return;
    if (_engine.isValidMove(
      state.puzzle,
      move.sourceBoltId,
      move.destinationBoltId,
    )) {
      _move(move.sourceBoltId, move.destinationBoltId);
    }
  }

  void dismissHint() => _cancelHint();

  void _cancelHint() {
    _hintToken++;
    if (state.hintStatus == HintStatus.none) return;
    state = state.copyWith(hintStatus: HintStatus.none, hint: () => null);
  }

  // --- Helpers ---------------------------------------------------------------

  bool _isStuck(PuzzleState s) =>
      !s.isCompleted && _engine.getAvailableMoves(s).isEmpty;

  List<BoardEvent> _withEvent(BoardEvent event) => _withEvents([event]);

  List<BoardEvent> _withEvents(List<BoardEvent> events) {
    final all = [...state.events, ...events];
    return all.length > _maxEvents ? all.sublist(all.length - _maxEvents) : all;
  }

  void _persist() {
    final s = state;
    if (s.puzzle.isCompleted) return;
    if (s.puzzle.moveCount == 0 && s.puzzle.extraBoltCount == 0) {
      unawaited(_saves.clear(s.level.id));
      return;
    }
    unawaited(
      _saves.save(
        SavedGame(
          snapshot: _engine.getPuzzleSnapshot(_engine.clearSelection(s.puzzle)),
          levelSignature: s.level.signature,
          moves: _engine.history.toOptions(s.puzzle.undoHistory),
          undosLeft: s.undosLeft,
        ),
      ),
    );
  }
}
