import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_assets.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// The illustrated night meadow behind the home and gameplay screens.
///
/// The picture is dark in every appearance, so everything on top of it uses
/// [AppPalette.meadow] even in light mode.
class MeadowBackground extends StatefulWidget {
  const MeadowBackground({super.key, required this.child});

  final Widget child;

  @override
  State<MeadowBackground> createState() => _MeadowBackgroundState();
}

class _MeadowBackgroundState extends State<MeadowBackground> {
  static final _theme = buildAppTheme(AppPalette.meadow);

  ImageStream? _stream;
  ImageInfo? _picture;
  late final _listener = ImageStreamListener((info, _) {
    setState(() {
      _picture?.dispose();
      _picture = info;
    });
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final stream = const AssetImage(
      AppAssets.meadow,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _picture?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: _theme,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppPalette.meadow.overlayStyle,
      child: DefaultTextStyle(
        style: AppText.medium(14, color: AppPalette.meadow.text),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _MeadowPainter(_picture?.image),
                isComplex: true,
              ),
            ),
            widget.child,
          ],
        ),
      ),
    ),
  );
}

/// Fits the picture to any screen without cropping the scenery at its sides:
/// on screens narrower than the picture, the plain sky in the middle is
/// squeezed while the leaves, clouds and fences keep their proportions.
class _MeadowPainter extends CustomPainter {
  const _MeadowPainter(this.image);

  final ui.Image? image;

  static const _columns = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Shown for the instant before the picture is decoded.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B0F78), Color(0xFF5A1BD0), Color(0xFF3412A8)],
        ).createShader(rect),
    );
    final image = this.image;
    if (image == null || size.isEmpty) return;

    final iw = image.width.toDouble(), ih = image.height.toDouble();
    final scale = math.max(size.height / ih, size.width / iw);
    final squeeze = math.max(0.0, iw * scale - size.width);
    // On wide screens the sky is cropped, never the grass.
    final top = ih - size.height / scale;

    final positions = Float32List((_columns + 1) * 4);
    final texture = Float32List((_columns + 1) * 4);
    for (var i = 0; i <= _columns; i++) {
      final x = size.width * i / _columns;
      final t = i / _columns;
      // Slope is 1 at both edges and eases to its maximum in the middle.
      final shift = t - math.sin(2 * math.pi * t) / (2 * math.pi);
      final u = (x + squeeze * shift) / scale;
      positions.setAll(i * 4, [x, 0, x, size.height]);
      texture.setAll(i * 4, [u, top, u, ih]);
    }
    canvas.drawVertices(
      ui.Vertices.raw(
        ui.VertexMode.triangleStrip,
        positions,
        textureCoordinates: texture,
      ),
      BlendMode.srcOver,
      Paint()
        ..shader = ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          Matrix4.identity().storage,
          filterQuality: FilterQuality.medium,
        ),
    );
  }

  @override
  bool shouldRepaint(_MeadowPainter old) => old.image != image;
}
