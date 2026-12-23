import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/nut.dart';
import '../../domain/services/puzzle_validator.dart';
import '../../domain/usecases/tutorial_guide.dart';
import '../providers/board_event.dart';
import '../providers/game_controller.dart';
import '../providers/game_session.dart';
import 'animated_bolt.dart';
import 'board_layout.dart';
import 'guide_arrow.dart';
import 'nut_flight.dart';

/// Draws the bolts and turns board events into motion. It contains no rules:
/// input goes to GameController, and what it shows is always derived from the
/// current session.
class GameBoard extends ConsumerStatefulWidget {
  const GameBoard({super.key, required this.levelId});

  final int levelId;

  @override
  ConsumerState<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends ConsumerState<GameBoard>
    with TickerProviderStateMixin {
  static const _validator = PuzzleValidator();
  static const _guide = TutorialGuide();

  /// Matching nuts follow each other at this distance.
  static const _stagger = Duration(milliseconds: 95);

  final List<NutFlight> _flights = [];
  final Map<int, int> _shakes = {};
  final Map<int, int> _landings = {};
  final Set<int> _entering = {};
  final ValueNotifier<Offset?> _dragPosition = ValueNotifier(null);
  int? _dragSource;

  /// Where a dropped nut was released; its flight starts there.
  Offset? _releasePoint;
  int _handledSeq = 0;
  BoardLayout? _layout;

  GameController get _controller =>
      ref.read(gameControllerProvider(widget.levelId).notifier);
  GameSession get _session => ref.read(gameControllerProvider(widget.levelId));

  @override
  void initState() {
    super.initState();
    _handledSeq = _session.events.lastOrNull?.seq ?? 0;
  }

  @override
  void dispose() {
    for (final f in _flights) {
      f.dispose();
    }
    _dragPosition.dispose();
    super.dispose();
  }

  // --- Events ----------------------------------------------------------------

  void _onEvents(List<BoardEvent> events) {
    for (final event in events) {
      if (event.seq <= _handledSeq) continue;
      _handledSeq = event.seq;
      switch (event) {
        case NutMovedEvent():
          _startFlight(event);
        case InvalidMoveEvent(:final boltId):
          _shakes[boltId] = event.seq;
        case BoltAddedEvent(:final boltId):
          _entering.add(boltId);
        case BoardResetEvent():
          for (final f in _flights) {
            f.dispose();
          }
          _flights.clear();
          _cancelDrag();
        case BoltCompletedEvent():
          break; // The crown follows from the board state once the nut lands.
      }
    }
    setState(() {});
  }

  void _startFlight(NutMovedEvent event) {
    final layout = _layout;
    final bolts = _session.puzzle.bolts;
    final from = bolts.indexWhere((b) => b.id == event.fromBoltId);
    final to = bolts.indexWhere((b) => b.id == event.toBoltId);
    if (layout == null ||
        from < 0 ||
        to < 0 ||
        to >= layout.slots.length ||
        from >= layout.slots.length) {
      _controller.onNutLanded(event);
      return;
    }
    final source = layout.slots[from];
    final release = _releasePoint;
    _releasePoint = null;
    final path = FlightPath(
      start:
          release ??
          (event.wasLifted
              ? source.liftedCenter
              : source.nutCenter(event.fromSlot)),
      source: source,
      target: layout.slots[to],
      targetSlot: event.toSlot,
      fromHand: release != null,
    );
    final quick = MediaQuery.disableAnimationsOf(context);
    final flight = NutFlight(
      event,
      path,
      this,
      duration: quick ? const Duration(milliseconds: 60) : path.duration,
      delay: quick ? Duration.zero : _stagger * event.order,
    );
    _flights.add(flight);
    flight.controller.forward().whenComplete(() => _land(flight));
  }

  void _land(NutFlight flight) {
    if (!mounted || !_flights.remove(flight)) return;
    setState(() => _landings[flight.event.toBoltId] = flight.event.seq);
    flight.dispose();
    _controller.onNutLanded(flight.event);
  }

  // --- Drag and drop ---------------------------------------------------------

  /// Keeps the dragged nut visible just above the finger.
  Offset _aboveFinger(Offset p) => p - Offset(0, _layout!.radius * .9);

  void _onPanStart(DragStartDetails d) {
    final layout = _layout;
    final index = layout?.hitTest(d.localPosition);
    if (index == null) return;
    final boltId = _session.puzzle.bolts[index].id;
    if (!_controller.beginDrag(boltId)) return;
    _dragPosition.value = _aboveFinger(d.localPosition);
    setState(() => _dragSource = boltId);
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_dragSource != null) {
      _dragPosition.value = _aboveFinger(d.localPosition);
    }
  }

  void _onPanEnd(DragEndDetails _) {
    final source = _dragSource, at = _dragPosition.value;
    if (source == null || at == null) return;
    // The nut covers more than the finger does, so test both points.
    final layout = _layout!;
    final index =
        layout.hitTest(at) ?? layout.hitTest(at + Offset(0, layout.radius));
    _releasePoint = at;
    final moved = _controller.endDrag(
      source,
      index == null ? null : _session.puzzle.bolts[index].id,
    );
    if (!moved) _releasePoint = null;
    setState(_cancelDrag);
  }

  void _onPanCancel() {
    final source = _dragSource;
    if (source == null) return;
    _controller.endDrag(source, null);
    setState(_cancelDrag);
  }

  void _cancelDrag() {
    _dragSource = null;
    _dragPosition.value = null;
  }

  // --- Build -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    ref.listen(
      gameControllerProvider(widget.levelId).select((s) => s.events),
      (_, events) => _onEvents(events),
    );
    final session = ref.watch(gameControllerProvider(widget.levelId));
    final puzzle = session.puzzle;
    final bolts = puzzle.bolts;
    final counts = _validator.colorCounts(bolts);
    final targets = _controller.validDestinations();
    final guided = {
      ?_guide.nextTap(session.level, puzzle),
      ?session.hint?.sourceBoltId,
      ?session.hint?.destinationBoltId,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = BoardLayout.compute(constraints.biggest, [
          for (final b in bolts) b.capacity,
        ]);
        _layout = layout;
        return GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          onPanCancel: _onPanCancel,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < bolts.length; i++)
                _positioned(
                  layout.slots[i],
                  key: ValueKey('bolt-${bolts[i].id}'),
                  child: _bolt(
                    i,
                    session,
                    layout.slots[i],
                    complete: _validator.isBoltComplete(bolts[i], counts),
                    highlight: guided.contains(bolts[i].id)
                        ? BoltHighlight.guide
                        : targets.contains(bolts[i].id)
                        ? BoltHighlight.target
                        : BoltHighlight.none,
                  ),
                ),
              if (_flights.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('flights'),
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: NutFlightsPainter([..._flights]),
                      ),
                    ),
                  ),
                ),
              if (_draggedNut(session) case final nut?)
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: DraggedNutPainter(
                          _dragPosition,
                          layout.radius,
                          nut.colorId,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_flights.isEmpty && _dragSource == null)
                for (var i = 0; i < bolts.length; i++)
                  if (guided.contains(bolts[i].id))
                    _arrow(
                      layout.slots[i],
                      layout.radius,
                      lifted: puzzle.selectedBoltId == bolts[i].id,
                    ),
            ],
          ),
        );
      },
    );
  }

  Nut? _draggedNut(GameSession s) =>
      _dragSource == null ? null : s.puzzle.boltById(_dragSource!)?.topNut;

  /// Bolts glide to their new places when one is added.
  Widget _positioned(
    BoltSlot slot, {
    required Key key,
    required Widget child,
  }) => AnimatedPositioned(
    key: key,
    duration: const Duration(milliseconds: 360),
    curve: Curves.easeOutCubic,
    left: slot.cell.left,
    top: slot.cell.top,
    width: slot.cell.width,
    height: slot.cell.height,
    child: child,
  );

  Widget _bolt(
    int index,
    GameSession session,
    BoltSlot slot, {
    required bool complete,
    required BoltHighlight highlight,
  }) {
    final bolt = session.puzzle.bolts[index];
    final incoming = {
      for (final f in _flights)
        if (f.event.toBoltId == bolt.id) f.event.nutId,
    };
    return AnimatedBolt(
      number: index + 1,
      bolt: bolt,
      geometry: slot.geometry,
      hiddenNutIds: incoming,
      isSelected: session.puzzle.selectedBoltId == bolt.id,
      isDragging: _dragSource == bolt.id,
      isComplete: complete && incoming.isEmpty,
      highlight: highlight,
      shakeSeq: _shakes[bolt.id] ?? 0,
      landSeq: _landings[bolt.id] ?? 0,
      animateEntrance: _entering.contains(bolt.id),
      onTap: () => _controller.tapBolt(bolt.id),
    );
  }

  Widget _arrow(BoltSlot slot, double radius, {required bool lifted}) {
    final size = radius * 1.05;
    final tip =
        slot.origin.dy + slot.geometry.tipY - radius * (lifted ? .7 : .1);
    return Positioned(
      left: slot.origin.dx - size / 2,
      top: tip - size,
      child: GuideArrow(size: size),
    );
  }
}
