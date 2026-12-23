import 'package:nut_sort/features/gameplay/domain/entities/bolt.dart';
import 'package:nut_sort/features/gameplay/domain/entities/nut.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_rules.dart';
import 'package:nut_sort/features/gameplay/domain/entities/puzzle_state.dart';
import 'package:nut_sort/features/gameplay/domain/services/puzzle_engine.dart';

/// A bolt written as colour digits, bottom to top: `bolt(0, '011')`.
Bolt bolt(
  int id,
  String colors, {
  int cap = 4,
  int firstNut = 0,
  int unlockAt = 0,
}) => Bolt(
  id: id,
  capacity: cap,
  unlockAt: unlockAt,
  nuts: [
    for (var i = 0; i < colors.length; i++)
      Nut(id: firstNut + i, colorId: int.parse(colors[i])),
  ],
);

PuzzleState board(List<String> stacks, {int cap = 4}) => customBoard([
  for (var i = 0; i < stacks.length; i++)
    bolt(i, stacks[i], cap: cap, firstNut: i * 10),
]);

PuzzleState customBoard(
  List<Bolt> bolts, {
  PuzzleRules rules = PuzzleRules.standard,
}) => const PuzzleEngine().start(levelId: 1, bolts: bolts, rules: rules);

List<String> colors(PuzzleState s) => [
  for (final b in s.bolts) b.nuts.map((n) => n.colorId).join(),
];
