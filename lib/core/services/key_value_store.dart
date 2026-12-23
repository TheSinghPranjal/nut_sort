import 'package:hive_ce_flutter/hive_flutter.dart';

/// Minimal durable storage used by SaveGameManager.
abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class HiveKeyValueStore implements KeyValueStore {
  HiveKeyValueStore._(this._box);

  static const _boxName = 'nut_sort_save';
  final Box<String> _box;

  static Future<HiveKeyValueStore> open() async {
    await Hive.initFlutter();
    return HiveKeyValueStore._(await Hive.openBox<String>(_boxName));
  }

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);
}

/// Used by tests, and as a fallback when the device storage cannot be opened.
class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> data = {};

  @override
  String? read(String key) => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;

  @override
  Future<void> delete(String key) async => data.remove(key);
}
