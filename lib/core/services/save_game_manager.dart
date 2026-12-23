import 'dart:convert';

import 'key_value_store.dart';

typedef Json = Map<String, dynamic>;

/// Upgrades a document's data from version N to N + 1.
typedef Migration = Json Function(Json data);

/// The independent documents that make up a save game.
enum SaveDocument { progress, wallet, powerUps, island, session }

/// Reads and writes versioned JSON documents.
///
/// Each document is stored as `{"v": version, "data": {...}}`. Old versions are
/// upgraded step by step through [migrations]. A document that cannot be read
/// (damaged, or written by a newer app) is copied to a `.backup` key before
/// anything can overwrite it.
class SaveGameManager {
  SaveGameManager(this._store, {Map<SaveDocument, List<Migration>>? migrations})
    : _migrations = migrations ?? const {};

  final KeyValueStore _store;

  /// `migrations[doc][n]` upgrades version n+1 to n+2.
  final Map<SaveDocument, List<Migration>> _migrations;

  int versionOf(SaveDocument doc) => 1 + (_migrations[doc]?.length ?? 0);

  /// Loads [doc] and parses it, or returns null when missing or unreadable.
  T? load<T>(SaveDocument doc, T Function(Json data) parse) {
    final raw = _store.read(doc.name);
    if (raw == null) return null;
    try {
      final envelope = jsonDecode(raw) as Json;
      var version = envelope['v'] as int;
      var data = envelope['data'] as Json;
      if (version > versionOf(doc)) throw const FormatException('newer save');
      while (version < versionOf(doc)) {
        data = _migrations[doc]![version - 1](data);
        version++;
      }
      return parse(data);
    } catch (_) {
      _store.write('${doc.name}.backup', raw);
      return null;
    }
  }

  Future<void> save(SaveDocument doc, Json data) =>
      _store.write(doc.name, jsonEncode({'v': versionOf(doc), 'data': data}));

  Future<void> clear(SaveDocument doc) => _store.delete(doc.name);
}
