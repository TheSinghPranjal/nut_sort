// Builds assets/levels/levels.json:
//   dart run tool/generate_levels.dart             # rebuild every level
//   dart run tool/generate_levels.dart --from 101  # keep 1-100, rebuild rest
//
// Kept levels keep their arrangement; their solution and move limit are worked
// out again, so run this after changing the rules of the game.
//
// Deterministic: the same plan and seed always produce the same file. Levels
// after 100 are built on all CPU cores; each depends only on its own seed.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:nut_sort/features/levels/domain/level_config.dart';
import 'package:nut_sort/features/levels/domain/level_generator.dart';

import 'level_plan.dart';

const _seed = 20261214;
const _maxAttempts = 60000;
const _output = 'assets/levels/levels.json';

/// Levels up to here are small enough to collide, so they are built in order.
const _lastSequential = 100;

Future<void> main(List<String> args) async {
  final plan = buildLevelPlan();
  final flag = args.indexOf('--from');
  final from = flag < 0 ? 1 : int.parse(args[flag + 1]);
  final kept = from == 1
      ? <LevelConfig>[]
      : [
          for (final l in _shipped().take(from - 1))
            LevelGenerator.resolve(plan[l.id - 1], l.bolts) ??
                (throw StateError('Level ${l.id} has no solution')),
        ];
  if (from < 1 || kept.length != from - 1) {
    throw ArgumentError('--from must follow directly after existing levels');
  }

  final levels = [...kept];
  final seen = {for (final l in kept) LevelGenerator.canonicalKey(l.bolts)};
  for (final p in plan.where((p) => p.id >= from && p.id <= _lastSequential)) {
    final level = _build(p, seen);
    seen.add(LevelGenerator.canonicalKey(level.bolts));
    levels.add(level);
  }

  final queue = plan.where((p) => p.id >= from && p.id > _lastSequential);
  final next = queue.iterator;
  final built = <int, LevelConfig>{};
  Future<void> worker() async {
    while (next.moveNext()) {
      final p = next.current;
      built[p.id] = await _buildInBackground(p);
      if (built.length % 50 == 0) print('${built.length}/${queue.length}');
    }
  }

  await Future.wait([
    for (var i = 0; i < Platform.numberOfProcessors; i++) worker(),
  ]);
  for (final p in queue) {
    final level = built[p.id]!;
    if (!seen.add(LevelGenerator.canonicalKey(level.bolts))) {
      throw StateError('Level ${p.id} duplicates an earlier level');
    }
    levels.add(level);
  }

  final body = levels.map((l) => jsonEncode(l.toJson())).join(',\n');
  File(_output).writeAsStringSync('{"version":1,"levels":[\n$body\n]}\n');
  print('Wrote ${levels.length} levels.');
}

/// Top-level so the isolate captures nothing but the blueprint.
Future<LevelConfig> _buildInBackground(LevelBlueprint p) =>
    Isolate.run(() => _build(p, const {}));

List<LevelConfig> _shipped() {
  final json = jsonDecode(File(_output).readAsStringSync()) as Map;
  return [
    for (final l in json['levels'] as List)
      LevelConfig.fromJson(l as Map<String, dynamic>),
  ];
}

LevelConfig _build(LevelBlueprint plan, Set<String> seen) {
  final generator = LevelGenerator(_seed + plan.id * 7919);
  final candidates = plan.id <= _lastSequential ? 60 : 16;
  final pool = <LevelConfig>[];
  for (var i = 0; i < _maxAttempts && pool.length < candidates; i++) {
    final level = generator.tryGenerate(
      plan,
      existing: seen,
      maxSolverNodes: 20000,
    );
    if (level != null) pool.add(level);
  }
  if (pool.isEmpty) {
    throw StateError('Level ${plan.id}: no solvable arrangement found');
  }
  // Later levels in a band take longer solutions from the candidate pool.
  pool.sort((a, b) => a.parMoves.compareTo(b.parMoves));
  return pool[((pool.length - 1) * _quantile(plan.id)).round()];
}

double _quantile(int id) {
  // (first level, quantile there, quantile at the end of the band)
  const bands = [
    (1, .2, .9),
    (11, .2, .9),
    (21, .2, .9),
    (36, .2, .9),
    (51, .2, .9),
    (66, .2, .9),
    (81, .2, .9),
    (101, .5, .8),
    (501, .6, .9),
    (1001, .7, 1.0),
    (1501, .8, 1.0),
    (2001, 1.0, 1.0),
  ];
  final band = bands.lastIndexWhere((b) => b.$1 <= id);
  final (first, low, high) = bands[band];
  final t = (id - first) / (bands[band + 1].$1 - first - 1);
  return min(1, low + (high - low) * t);
}
