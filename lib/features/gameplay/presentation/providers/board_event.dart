/// One-off things that happened on the board. Widgets animate them; the game
/// state is already final when an event is published, so an interrupted
/// animation can never corrupt the puzzle.
sealed class BoardEvent {
  const BoardEvent(this.seq);

  /// Strictly increasing, so each event is played once.
  final int seq;
}

/// One nut of a move. A move of several nuts publishes one event per nut.
class NutMovedEvent extends BoardEvent {
  const NutMovedEvent(
    super.seq, {
    required this.nutId,
    required this.colorId,
    required this.fromBoltId,
    required this.toBoltId,
    required this.fromSlot,
    required this.toSlot,
    required this.wasLifted,
    this.order = 0,
  });

  final int nutId;
  final int colorId;
  final int fromBoltId;
  final int toBoltId;
  final int fromSlot;
  final int toSlot;

  /// The nut was selected, so it starts from its raised position.
  final bool wasLifted;

  /// Place in the group: each nut sets off a little after the one before.
  final int order;
}

class InvalidMoveEvent extends BoardEvent {
  const InvalidMoveEvent(super.seq, this.boltId);
  final int boltId;
}

class BoltAddedEvent extends BoardEvent {
  const BoltAddedEvent(super.seq, this.boltId);
  final int boltId;
}

/// A colour was fully gathered on [boltId]; celebrate once its last nut lands.
class BoltCompletedEvent extends BoardEvent {
  const BoltCompletedEvent(super.seq, this.boltId);
  final int boltId;
}

class BoardResetEvent extends BoardEvent {
  const BoardResetEvent(super.seq);
}
