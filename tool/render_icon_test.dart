import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/theme/app_colors.dart';
import 'package:nut_sort/shared/art/bolt_art.dart';
import 'package:nut_sort/shared/art/nut_art.dart';

/// Draws the app icon with the game's own artwork and writes every size the
/// platforms need:  flutter test tool/render_icon_test.dart
///
/// This is the previous icon. The current one comes from
/// tool/generate_icons.py, and running this file overwrites it.
void main() {
  Future<void> png(
    String path,
    int size,
    void Function(Canvas canvas, double size) draw,
  ) async {
    // Draw at 1024 and scale, so every size shows the same picture.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(size / 1024);
    draw(canvas, 1024);
    final image = await recorder.endRecording().toImage(size, size);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  }

  void background(Canvas canvas, double s) {
    final rect = Rect.fromLTWH(0, 0, s, s);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B6BFF), Color(0xFF5A35D6), Color(0xFF2C1780)],
        ).createShader(rect),
    );
    final glow = Rect.fromCircle(
      center: Offset(s / 2, s * .44),
      radius: s * .5,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x99D9C9FF), Color(0x00D9C9FF)],
        ).createShader(glow),
    );
  }

  void hardware(Canvas canvas, double s, double scale) {
    final g = BoltGeometry(radius: s * .30 * scale, capacity: 3);
    final origin = Offset(s / 2, s / 2 + (g.height * .5 - g.radius * .2));
    BoltArt.paintBack(canvas, origin, g);
    for (final (i, color) in const [4, 2, 0].indexed) {
      NutArt.paint(
        canvas,
        center: origin + Offset(0, g.slotY(i)),
        radius: g.radius,
        color: AppColors.nuts[color],
      );
    }
    BoltArt.paintShaftFront(canvas, origin, g, g.slotY(2));
  }

  void full(Canvas canvas, double s) {
    background(canvas, s);
    hardware(canvas, s, .8);
  }

  testWidgets('icons', (tester) async {
    await tester.runAsync(() async {
      await png('assets/branding/icon_1024.png', 1024, full);
      await png('assets/branding/play_store_512.png', 512, full);

      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final (points, scales) in const [
        ('20x20', [1, 2, 3]),
        ('29x29', [1, 2, 3]),
        ('40x40', [1, 2, 3]),
        ('60x60', [2, 3]),
        ('76x76', [1, 2]),
        ('83.5x83.5', [2]),
        ('1024x1024', [1]),
      ]) {
        for (final scale in scales) {
          final size = (double.parse(points.split('x').first) * scale).round();
          await png('$ios/Icon-App-$points@${scale}x.png', size, full);
        }
      }

      const res = 'android/app/src/main/res';
      for (final (density, k) in const [
        ('mdpi', 1.0),
        ('hdpi', 1.5),
        ('xhdpi', 2.0),
        ('xxhdpi', 3.0),
        ('xxxhdpi', 4.0),
      ]) {
        await png(
          '$res/mipmap-$density/ic_launcher.png',
          (48 * k).round(),
          full,
        );
        final layer = (108 * k).round();
        await png(
          '$res/mipmap-$density/ic_launcher_background.png',
          layer,
          background,
        );
        // Launchers crop the outer third, so the art stays in the safe zone.
        await png(
          '$res/mipmap-$density/ic_launcher_foreground.png',
          layer,
          (c, s) => hardware(c, s, .54),
        );
      }
      File('$res/mipmap-anydpi-v26/ic_launcher.xml')
        ..createSync(recursive: true)
        ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''');
    });
  });
}
