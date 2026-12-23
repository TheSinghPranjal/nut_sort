import 'level_config.dart';

abstract interface class LevelRepository {
  Future<List<LevelConfig>> loadLevels();
}
