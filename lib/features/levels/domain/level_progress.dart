/// The player's position in the campaign.
class LevelProgress {
  const LevelProgress({
    this.unlockedLevel = 1,
    this.lastPlayedLevel = 1,
    this.stars = const {},
    this.bestMoves = const {},
  });

  final int unlockedLevel;
  final int lastPlayedLevel;

  /// Stars per completed level. A level is completed when it has an entry.
  final Map<int, int> stars;
  final Map<int, int> bestMoves;

  int get completedCount => stars.length;
  int get totalStars => stars.values.fold(0, (a, b) => a + b);
  bool isCompleted(int level) => stars.containsKey(level);
  bool isUnlocked(int level) => level >= 1 && level <= unlockedLevel;
  int starsOf(int level) => stars[level] ?? 0;

  LevelProgress played(int level) => LevelProgress(
    unlockedLevel: unlockedLevel,
    lastPlayedLevel: level,
    stars: stars,
    bestMoves: bestMoves,
  );

  /// Records a win, keeping the best result and unlocking the next level.
  LevelProgress completed(
    int level, {
    required int earnedStars,
    required int moves,
    required int totalLevels,
  }) {
    final best = bestMoves[level];
    final next = level < totalLevels ? level + 1 : totalLevels;
    return LevelProgress(
      unlockedLevel: next > unlockedLevel ? next : unlockedLevel,
      lastPlayedLevel: next,
      stars: {
        ...stars,
        level: earnedStars > starsOf(level) ? earnedStars : starsOf(level),
      },
      bestMoves: {
        ...bestMoves,
        level: best == null || moves < best ? moves : best,
      },
    );
  }

  /// Opens the next level when an update added levels after the one that used
  /// to be last.
  LevelProgress extendedTo(int totalLevels) {
    if (unlockedLevel >= totalLevels || !isCompleted(unlockedLevel)) {
      return this;
    }
    final next = unlockedLevel + 1;
    return LevelProgress(
      unlockedLevel: next,
      lastPlayedLevel: lastPlayedLevel == unlockedLevel
          ? next
          : lastPlayedLevel,
      stars: stars,
      bestMoves: bestMoves,
    );
  }

  Map<String, dynamic> toJson() => {
    'unlocked': unlockedLevel,
    'last': lastPlayedLevel,
    'stars': {for (final e in stars.entries) '${e.key}': e.value},
    'best': {for (final e in bestMoves.entries) '${e.key}': e.value},
  };

  factory LevelProgress.fromJson(Map<String, dynamic> j) => LevelProgress(
    unlockedLevel: j['unlocked'] as int,
    lastPlayedLevel: j['last'] as int,
    stars: _intMap(j['stars']),
    bestMoves: _intMap(j['best']),
  );

  static Map<int, int> _intMap(Object? raw) => {
    for (final e in ((raw ?? const {}) as Map).entries)
      int.parse(e.key as String): e.value as int,
  };
}

abstract interface class ProgressRepository {
  LevelProgress load();
  Future<void> save(LevelProgress progress);
  Future<void> clear();
}
