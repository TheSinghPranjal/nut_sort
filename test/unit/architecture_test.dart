import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the layers honest: domain code is pure Dart, and the UI never talks
/// to storage implementations.
void main() {
  Iterable<(String, String)> imports(bool Function(String path) where) sync* {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && where(f.path));
    for (final f in files) {
      for (final line in f.readAsLinesSync()) {
        final match = RegExp(r"^(?:import|export) '([^']+)'").firstMatch(line);
        if (match != null) yield (f.path, match.group(1)!);
      }
    }
  }

  test('domain layers depend on nothing but Dart and other domain code', () {
    final bad = [
      for (final (file, uri) in imports((p) => p.contains('/domain/')))
        if (uri.startsWith('package:') ||
            uri.contains('/data/') ||
            uri.contains('/presentation/') ||
            uri.contains('/shared/') ||
            (uri.contains('/core/') && !uri.contains('/core/constants/')))
          '$file -> $uri',
    ];
    expect(bad, isEmpty);
  });

  test('presentation layers never import data layers', () {
    final bad = [
      for (final (file, uri) in imports((p) => p.contains('/presentation/')))
        if (uri.contains('/data/')) '$file -> $uri',
    ];
    expect(bad, isEmpty);
  });

  test('core and shared never import features', () {
    final bad = [
      for (final (file, uri) in imports(
        (p) => p.startsWith('lib/core/') || p.startsWith('lib/shared/'),
      ))
        if (uri.contains('features/')) '$file -> $uri',
    ];
    expect(bad, isEmpty);
  });
}
