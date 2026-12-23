import '../../../core/constants/game_constants.dart';

/// Spendable rewards, plus the record of which levels already paid out.
class Wallet {
  const Wallet({
    this.coins = GameConstants.startingCoins,
    this.screws = 0,
    this.rewardedLevels = const {},
  });

  final int coins;

  /// Colourful screws: the building material for the island.
  final int screws;
  final Set<int> rewardedLevels;

  Wallet copyWith({int? coins, int? screws, Set<int>? rewardedLevels}) =>
      Wallet(
        coins: coins ?? this.coins,
        screws: screws ?? this.screws,
        rewardedLevels: rewardedLevels ?? this.rewardedLevels,
      );

  Map<String, dynamic> toJson() => {
    'coins': coins,
    'screws': screws,
    'rewarded': rewardedLevels.toList()..sort(),
  };

  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
    coins: j['coins'] as int,
    screws: j['screws'] as int,
    rewardedLevels: (j['rewarded'] as List).cast<int>().toSet(),
  );
}

abstract interface class WalletRepository {
  Wallet load();
  Future<void> save(Wallet wallet);
  Future<void> clear();
}
