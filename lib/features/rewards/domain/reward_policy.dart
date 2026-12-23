import '../../levels/domain/level_config.dart';

class LevelReward {
  const LevelReward({required this.coins, required this.screws});

  static const none = LevelReward(coins: 0, screws: 0);

  final int coins;
  final int screws;

  bool get isEmpty => coins == 0 && screws == 0;
}

/// Decides what a first-time win is worth.
class RewardPolicy {
  const RewardPolicy();

  LevelReward firstClear(LevelConfig level, int stars) => LevelReward(
    coins:
        20 +
        level.difficulty.index * 5 +
        stars * 5 +
        (level.isChallenge ? 20 : 0),
    screws: 3 + stars + (level.isChallenge ? 4 : 0),
  );
}
