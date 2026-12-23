import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants/game_constants.dart';
import '../domain/level_config.dart';
import '../domain/level_repository.dart';

/// Reads the pre-verified campaign bundled with the app.
class AssetLevelRepository implements LevelRepository {
  const AssetLevelRepository({this.bundle});

  final AssetBundle? bundle;

  @override
  Future<List<LevelConfig>> loadLevels() async {
    final raw = await (bundle ?? rootBundle).loadString(
      GameConstants.levelsAsset,
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return [
      for (final l in json['levels'] as List)
        LevelConfig.fromJson(l as Map<String, dynamic>),
    ];
  }
}
