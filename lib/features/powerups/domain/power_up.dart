import '../../../core/constants/game_constants.dart';

enum PowerUp {
  undo(cost: GameConstants.undoPackCost, pack: GameConstants.undoPackSize),
  addBolt(cost: GameConstants.extraBoltCost, pack: 1),
  hint(cost: GameConstants.hintCost, pack: GameConstants.hintPackSize);

  const PowerUp({required this.cost, required this.pack});

  /// Price in coins for [pack] uses. One rewarded ad buys the same amount.
  final int cost;
  final int pack;
}

/// Uses the player owns across levels. Undo is counted per attempt instead,
/// because every attempt starts with a free set.
class PowerUpInventory {
  const PowerUpInventory({
    this.hints = GameConstants.startingHints,
    this.extraBolts = GameConstants.startingExtraBolts,
  });

  final int hints;
  final int extraBolts;

  Map<String, dynamic> toJson() => {'hints': hints, 'bolts': extraBolts};

  factory PowerUpInventory.fromJson(Map<String, dynamic> j) =>
      PowerUpInventory(hints: j['hints'] as int, extraBolts: j['bolts'] as int);
}

abstract interface class PowerUpRepository {
  PowerUpInventory load();
  Future<void> save(PowerUpInventory inventory);
  Future<void> clear();
}
