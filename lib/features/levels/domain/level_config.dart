import '../../gameplay/domain/entities/bolt.dart';
import '../../gameplay/domain/entities/move.dart';
import '../../gameplay/domain/entities/nut.dart';
import '../../gameplay/domain/entities/puzzle_rules.dart';

enum Difficulty {
  beginner,
  easy,
  medium,
  intermediate,
  advanced,
  hard,
  expert,
  master,
  legend,
  mythic,
  immortal,
}

/// Extra mechanics a level can combine.
enum LevelMechanic {
  mystery,
  colorReveal,
  tallBolts,
  lockedBolt,
  frozenNuts,
  limitedMoves,
}

/// Immutable definition of one level, as stored in assets/levels/levels.json.
class LevelConfig {
  LevelConfig({
    required this.id,
    required this.difficulty,
    required this.bolts,
    required this.solution,
    required this.solvedStacks,
    this.rules = PuzzleRules.standard,
    this.isChallenge = false,
  });

  final int id;
  final Difficulty difficulty;

  /// Starting arrangement.
  final List<Bolt> bolts;

  /// A verified winning line, one entry per move the player makes.
  final List<MoveOption> solution;

  /// Expected final board: colours per bolt, bottom to top, after [solution].
  final List<List<int>> solvedStacks;
  final PuzzleRules rules;
  final bool isChallenge;

  int get boltCount => bolts.length;
  int get emptyBoltCount => bolts.where((b) => b.isEmpty).length;
  int get nutCount => bolts.fold(0, (sum, b) => sum + b.nuts.length);
  int get maxCapacity =>
      bolts.map((b) => b.capacity).reduce((a, b) => a > b ? a : b);
  int get minCapacity =>
      bolts.map((b) => b.capacity).reduce((a, b) => a < b ? a : b);
  late final int colorCount = {
    for (final b in bolts)
      for (final n in b.nuts) n.colorId,
  }.length;

  /// Moves in the verified solution; the basis for star ratings.
  int get parMoves => solution.length;

  late final Set<LevelMechanic> mechanics = {
    if (bolts.any((b) => b.nuts.any((n) => n.isMystery)))
      rules.revealRule == MysteryRevealRule.gradual
          ? LevelMechanic.colorReveal
          : LevelMechanic.mystery,
    if (maxCapacity > minCapacity) LevelMechanic.tallBolts,
    if (bolts.any((b) => b.unlockAt > 0)) LevelMechanic.lockedBolt,
    if (bolts.any((b) => b.nuts.any((n) => n.unlockAt > 0)))
      LevelMechanic.frozenNuts,
    if (rules.moveLimit != null) LevelMechanic.limitedMoves,
  };

  /// Detects a changed level after an app update, so a saved board is only
  /// resumed on the arrangement it was started from.
  late final String signature = bolts
      .map(
        (b) =>
            '${b.capacity}.${b.unlockAt}:'
            '${b.nuts.map((n) => '${n.colorId}.${n.unlockAt}').join(',')}',
      )
      .join('|');

  Map<String, dynamic> toJson() => {
    'id': id,
    'difficulty': difficulty.name,
    if (isChallenge) 'challenge': true,
    if (rules.moveLimit != null) 'moveLimit': rules.moveLimit,
    if (rules.revealRule != MysteryRevealRule.onTop)
      'reveal': rules.revealRule.name,
    'bolts': [
      for (final b in bolts)
        {
          'cap': b.capacity,
          if (b.unlockAt > 0) 'unlockAt': b.unlockAt,
          'nuts': [for (final n in b.nuts) n.colorId],
          if (b.nuts.any((n) => n.isMystery))
            'mystery': [
              for (var i = 0; i < b.nuts.length; i++)
                if (b.nuts[i].isMystery) i,
            ],
          if (b.nuts.any((n) => n.unlockAt > 0))
            'frozen': {
              for (var i = 0; i < b.nuts.length; i++)
                if (b.nuts[i].unlockAt > 0) '$i': b.nuts[i].unlockAt,
            },
        },
    ],
    'solution': solution.join(' '),
    'solved': solvedStacks,
  };

  factory LevelConfig.fromJson(Map<String, dynamic> j) {
    var nutId = 0;
    final bolts = <Bolt>[];
    for (final raw in j['bolts'] as List) {
      final b = raw as Map<String, dynamic>;
      final colors = (b['nuts'] as List).cast<int>();
      final mystery = {...?(b['mystery'] as List?)?.cast<int>()};
      final frozen = (b['frozen'] as Map<String, dynamic>?) ?? const {};
      bolts.add(
        Bolt(
          id: bolts.length,
          capacity: b['cap'] as int,
          unlockAt: b['unlockAt'] as int? ?? 0,
          nuts: List.unmodifiable([
            for (var i = 0; i < colors.length; i++)
              Nut(
                id: nutId++,
                colorId: colors[i],
                isMystery: mystery.contains(i),
                unlockAt: frozen['$i'] as int? ?? 0,
              ),
          ]),
        ),
      );
    }
    return LevelConfig(
      id: j['id'] as int,
      difficulty: Difficulty.values.byName(j['difficulty'] as String),
      isChallenge: j['challenge'] == true,
      rules: PuzzleRules(
        moveLimit: j['moveLimit'] as int?,
        revealRule: j['reveal'] == null
            ? MysteryRevealRule.onTop
            : MysteryRevealRule.values.byName(j['reveal'] as String),
      ),
      bolts: List.unmodifiable(bolts),
      solution: [
        for (final m in (j['solution'] as String).split(' '))
          MoveOption(
            int.parse(m.split('>').first),
            int.parse(m.split('>').last),
          ),
      ],
      solvedStacks: [
        for (final s in j['solved'] as List) (s as List).cast<int>(),
      ],
    );
  }
}
