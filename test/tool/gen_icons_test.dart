// Regenerates the brand PNGs in assets/branding/. Skipped in normal runs.
// Run with:  flutter test test/tool/gen_icons_test.dart --dart-define=GEN_ICONS=true
// (Must run via `flutter test`, not `dart run`: it needs dart:ui.)
import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _s = 1024.0;

void _glyph(Canvas c, double scale, {bool shadow = true}) {
  // Glyph designed on a 1024 canvas, scaled around the centre.
  c.save();
  c.translate(_s / 2, _s / 2);
  c.scale(scale);
  c.translate(-_s / 2, -_s / 2);

  // "U" tray
  final u = Path()
    ..moveTo(272, 430)
    ..lineTo(272, 600)
    ..arcToPoint(const Offset(752, 600),
        radius: const Radius.circular(240), clockwise: false)
    ..lineTo(752, 430);
  final uPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 76
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = Colors.white;
  if (shadow) {
    c.drawPath(
        u.shift(const Offset(0, 14)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 76
          ..strokeCap = StrokeCap.round
          ..color = const Color(0x40000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
  }
  c.drawPath(u, uPaint);

  // Arrow
  final arrow = Path()
    ..moveTo(512, 196)
    ..lineTo(512, 560)
    ..moveTo(386, 440)
    ..lineTo(512, 566)
    ..lineTo(638, 440);
  c.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 76
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFFFD23F));
  c.restore();
}

Future<void> _save(String name, void Function(Canvas) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec, const Rect.fromLTWH(0, 0, _s, _s)));
  final img = await rec.endRecording().toImage(_s.toInt(), _s.toInt());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  File('assets/branding/$name').writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  test('generate icons', skip: !const bool.fromEnvironment('GEN_ICONS'), () async {
    await _save('icon.png', (c) {
      final r = const Rect.fromLTWH(0, 0, _s, _s);
      c.drawRect(
          r,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.5),
              radius: 1.3,
              colors: [Color(0xFF138062), Color(0xFF0B5D46), Color(0xFF062F23)],
              stops: [0, 0.5, 1],
            ).createShader(r));
      _glyph(c, 1.0);
    });
    // Adaptive foreground: glyph inside the 66% safe zone.
    await _save('icon_foreground.png', (c) => _glyph(c, 0.62, shadow: false));
    // Splash logo.
    await _save('splash_logo.png', (c) => _glyph(c, 0.9, shadow: false));
  });
}
