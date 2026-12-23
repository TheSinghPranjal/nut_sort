import 'package:nut_sort/core/constants/game_constants.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_rules.dart';
import 'package:nut_sort/features/levels/domain/level_config.dart';
import 'package:nut_sort/features/levels/domain/level_generator.dart';

/// The campaign curve: which mechanics appear when, and how full each board is.
/// Levels 1-100 are planned one by one, 101-2000 by pack recipes. The generator
/// turns every entry into a proven arrangement.
List<LevelBlueprint> buildLevelPlan() => [
  for (var id = 1; id <= GameConstants.totalLevels; id++) _blueprint(id),
];

LevelBlueprint _blueprint(int id) {
  if (id <= 10) return _beginner(id);
  if (id <= 20) return _easy(id);
  if (id <= 35) return _medium(id);
  if (id <= 50) return _intermediate(id);
  if (id <= 65) return _advanced(id);
  if (id <= 80) return _hard(id);
  if (id <= 100) return _expert(id);
  if (id <= 500) return _master(id);
  if (id <= 1000) return _legend(id);
  if (id <= 1500) return _mythic(id);
  return _immortal(id);
}

LevelBlueprint _beginner(int id) {
  // (colours, empty bolts, capacity, min moves, max moves, style)
  const rev = ScrambleStyle.reverseMoves, deal = ScrambleStyle.deal;
  final (c, e, cap, lo, hi, style) = const [
    (2, 1, 3, 2, 3, rev),
    (2, 1, 3, 3, 5, deal),
    (2, 1, 4, 5, 6, deal),
    (2, 2, 4, 6, 8, deal),
    (3, 1, 3, 5, 7, deal),
    (3, 1, 4, 4, 7, rev),
    (3, 1, 4, 7, 8, deal),
    (3, 1, 4, 8, 9, deal),
    (3, 1, 4, 9, 10, deal),
    (3, 1, 4, 10, 11, deal),
  ][id - 1];
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.beginner,
    colors: c,
    emptyBolts: e,
    capacity: cap,
    minPar: lo,
    maxPar: hi,
    style: style,
  );
}

LevelBlueprint _easy(int id) {
  final roomy = id == 12 || id == 15;
  final small = id == 11 || roomy;
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.easy,
    colors: small ? 3 : 4,
    emptyBolts: roomy ? 2 : 1,
    minPar: 10,
  );
}

LevelBlueprint _medium(int id) {
  final locked = const {28, 31, 34}.contains(id);
  final roomy = locked || const {22, 26}.contains(id);
  final challenge = id == 30 || id == 35;
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.medium,
    colors: roomy || id == 21 || id == 24 ? 4 : 5,
    emptyBolts: roomy ? 2 : 1,
    lockedBoltAt: locked ? 1 : 0,
    moveSlack: challenge ? 1.6 : null,
    isChallenge: challenge,
    minPar: 13,
  );
}

LevelBlueprint _intermediate(int id) {
  final tall = const {36: 1, 37: 1, 39: 2, 41: 2, 43: 2, 45: 2, 47: 3, 50: 3};
  final tight = const {38, 42, 44, 48, 50}.contains(id); // 6 colours, 1 empty
  final roomy = const {37, 39, 41, 43, 46, 47}.contains(id);
  final challenge = id == 40 || id == 45 || id == 50;
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.intermediate,
    colors: tight ? 6 : 5,
    emptyBolts: roomy ? 2 : 1,
    tallColors: tall[id] ?? 0,
    lockedBoltAt: id == 46 ? 2 : 0,
    moveSlack: challenge ? 1.55 : null,
    isChallenge: challenge,
    minPar: 17,
  );
}

LevelBlueprint _advanced(int id) {
  const mystery = {
    51: .15,
    52: .2,
    53: .25,
    55: .3,
    57: .3,
    59: .35,
    60: .4,
    62: .4,
    64: .45,
    65: .5,
  };
  const frozen = {56: 1, 58: 2, 61: 2, 63: 2, 65: 1};
  final seven = const {54, 60}.contains(id);
  final challenge = id == 55 || id == 60 || id == 65;
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.advanced,
    colors: seven ? 7 : 6,
    emptyBolts: seven || id == 59 || id == 62 ? 1 : 2,
    tallColors:
        const {52: 1, 55: 2, 57: 2, 58: 2, 61: 3, 63: 3, 64: 4, 65: 4}[id] ?? 0,
    frozenNuts: frozen[id] ?? 0,
    lockedBoltAt: id == 63 ? 1 : 0,
    mysteryRatio: mystery[id] ?? 0,
    moveSlack: challenge ? 1.55 : null,
    isChallenge: challenge,
    minPar: 20,
  );
}

LevelBlueprint _hard(int id) {
  const mystery = {
    66: .4,
    68: .45,
    70: .5,
    71: .5,
    73: .5,
    75: .55,
    77: .55,
    79: .6,
    80: .6,
  };
  final tight = const {69, 74, 78}.contains(id); // one empty bolt
  final challenge = id == 70 || id == 75 || id == 80;
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.hard,
    colors: id == 78 ? 8 : 7,
    emptyBolts: tight ? 1 : 2,
    tallColors: const {67: 2, 70: 2, 72: 3, 76: 3, 79: 2, 80: 3}[id] ?? 0,
    lockedBoltAt: const {71: 1, 76: 1}[id] ?? 0,
    frozenNuts: const {68: 1, 72: 2, 75: 2, 77: 2}[id] ?? 0,
    mysteryRatio: mystery[id] ?? 0,
    revealRule: id.isOdd && mystery.containsKey(id)
        ? MysteryRevealRule.gradual
        : MysteryRevealRule.onTop,
    moveSlack: challenge ? 1.5 : null,
    isChallenge: challenge,
    minPar: 24,
  );
}

LevelBlueprint _expert(int id) {
  final nine = id >= 90 || id == 86;
  final tight = id == 84 || id == 89; // 8 colours with a single empty bolt
  final hidden = id % 3 != 0;
  final challenge = id % 5 == 0;
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.expert,
    colors: nine ? 9 : 8,
    emptyBolts: tight ? 1 : 2,
    tallColors: id == 100
        ? 5
        : tight
        ? 0
        : const [0, 2, 3, 0, 4][id % 5],
    lockedBoltAt: const {83: 1, 87: 1, 93: 2, 98: 2, 100: 1}[id] ?? 0,
    frozenNuts: const {82: 2, 88: 2, 91: 3, 94: 2, 96: 3, 99: 3}[id] ?? 0,
    mysteryRatio: hidden ? .5 + (id - 81) * .015 : 0,
    revealRule: id.isEven && hidden
        ? MysteryRevealRule.gradual
        : MysteryRevealRule.onTop,
    moveSlack: challenge ? 1.5 : null,
    isChallenge: challenge,
    minPar: 28,
  );
}

// The packs repeat a ten-level rhythm so neighbouring levels feel different:
//   0     giant board (its tallest bolts), with a move limit
//   3, 7  tight board: a single empty bolt
//   4, 8  frozen nuts and/or a locked bolt
//   5     tall board, with a move limit
//   rest  dense board mixing both bolt heights
// Nine colours is the whole palette, so packs grow harder through taller bolts,
// more hidden nuts, more locks and tighter move limits.

/// Position inside a pack, 0 at its first level and 1 at its last.
double _t(int id, int first, int last) => (id - first) / (last - first);

/// Hides [ratio] of the covered nuts, except on every [every]th level.
/// Alternates both reveal rules.
(double, MysteryRevealRule) _mystery(int id, double ratio, int every) => (
  id % every == 0 ? 0 : ratio,
  id ~/ 2 % 2 == 0 ? MysteryRevealRule.onTop : MysteryRevealRule.gradual,
);

LevelBlueprint _master(int id) {
  final t = _t(id, 101, 500);
  final (ratio, reveal) = _mystery(id, .45 + .15 * t, 2);
  final (c, e, cap, tall, frozen, lock, par) = switch (id % 10) {
    0 => (7, 2, 5, 3, 0, 0, 40),
    3 || 7 => (8, 1, 4, 0, 0, 0, 30),
    4 => (8, 2, 4, 2, 3, 0, 32),
    8 => (8, 2, 4, 2, 0, 1, 32),
    5 => (8, 2, 5, 0, 0, 0, 42),
    _ => (t < .5 && id.isOdd ? 8 : 9, 2, 4, 2 + id % 3, 0, 0, 34),
  };
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.master,
    colors: c,
    emptyBolts: e,
    capacity: cap,
    tallColors: tall,
    tallCapacity: cap + 1,
    frozenNuts: frozen,
    lockedBoltAt: lock,
    mysteryRatio: ratio,
    revealRule: reveal,
    moveSlack: id % 5 == 0 ? 1.5 : null,
    isChallenge: id % 5 == 0,
    minPar: par,
  );
}

LevelBlueprint _legend(int id) {
  final t = _t(id, 501, 1000);
  final (ratio, reveal) = _mystery(id, .55 + .1 * t, t < .5 ? 3 : 4);
  final (c, e, cap, tall, frozen, lock, par) = switch (id % 10) {
    0 => (t < .5 ? 7 : 8, 2, 6, 0, 0, 0, 55),
    3 || 7 => (t < .5 ? 8 : 9, 1, 4, 0, 0, 0, 32),
    4 => (9, 2, 4, 5, 3, 0, 42),
    8 => (9, 2, 4, 5, 0, 1, 42),
    5 => (9, 2, 5, 0, 0, 0, 50),
    _ => (9, 2, 4, t < .5 ? 5 : 6, 0, 0, 42),
  };
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.legend,
    colors: c,
    emptyBolts: e,
    capacity: cap,
    tallColors: tall,
    tallCapacity: cap + 1 > 6 ? 6 : cap + 1,
    frozenNuts: frozen,
    lockedBoltAt: lock,
    mysteryRatio: ratio,
    revealRule: reveal,
    moveSlack: id % 5 == 0 ? 1.5 : null,
    isChallenge: id % 5 == 0,
    minPar: par,
  );
}

LevelBlueprint _mythic(int id) {
  final t = _t(id, 1001, 1500);
  final (ratio, reveal) = _mystery(id, .65 + .1 * t, t < .5 ? 6 : 10);
  final (c, e, cap, tall, frozen, lock, par) = switch (id % 10) {
    0 => (t < .5 ? 8 : 9, 2, 6, 0, 0, 0, 65),
    3 || 7 => (9, 1, 4, 0, 0, 0, 36),
    4 => (9, 2, 5, 1, 4, 0, 52),
    8 => (9, 2, 5, 1, 0, 1, 52),
    5 => (9, 2, 5, 4, 0, 0, 58),
    _ => (9, 2, 5, t < .5 ? 1 : 2, 0, 0, 54),
  };
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.mythic,
    colors: c,
    emptyBolts: e,
    capacity: cap,
    tallColors: tall,
    tallCapacity: cap + 1 > 6 ? 6 : cap + 1,
    frozenNuts: frozen,
    lockedBoltAt: lock,
    mysteryRatio: ratio,
    revealRule: reveal,
    moveSlack: id % 5 == 0 ? 1.45 : null,
    isChallenge: id % 5 == 0,
    minPar: par,
  );
}

LevelBlueprint _immortal(int id) {
  final t = _t(id, 1501, 2000);
  final (ratio, reveal) = _mystery(id, .75 + .1 * t, 20);
  final (c, e, cap, tall, frozen, lock, par) = switch (id % 10) {
    0 => (9, 2, 6, 0, t < .5 ? 0 : 2, 0, 72),
    3 || 7 => (9, 1, 4, t < .5 ? 1 : 2, 0, 0, 38),
    4 => (9, 2, 5, 4, 5, 0, 60),
    8 => (9, 2, 5, 4, 2, 1, 60),
    5 => (9, 2, 5, 7, 0, 0, 66),
    _ => (9, 2, 5, t < .5 ? 4 : 5, 0, 0, 60),
  };
  return LevelBlueprint(
    id: id,
    difficulty: Difficulty.immortal,
    colors: c,
    emptyBolts: e,
    capacity: cap,
    tallColors: tall,
    tallCapacity: cap + 1 > 6 ? 6 : cap + 1,
    frozenNuts: frozen,
    lockedBoltAt: lock,
    mysteryRatio: ratio,
    revealRule: reveal,
    moveSlack: id % 5 == 0 ? 1.4 : null,
    isChallenge: id % 5 == 0,
    minPar: par,
  );
}
