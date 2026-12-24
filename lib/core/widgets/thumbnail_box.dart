import 'package:material_ui/material_ui.dart';

import '../theme/app_style.dart';

/// Picture for a video or audio file. Shows the real image when there is
/// one, and a drawing while it loads or when it can't be loaded.
class ThumbnailBox extends StatelessWidget {
  const ThumbnailBox({
    super.key,
    required this.seed,
    required this.isAudio,
    this.imageUrl = '',
    this.width,
    this.height,
    this.radius = 14,
  });

  final int seed;
  final bool isAudio;
  final String imageUrl;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final drawing = CustomPaint(
      painter: isAudio ? const _WavePainter() : _ScenePainter(seed),
    );
    // Decode the picture at the size it is shown, not at its full size. A
    // 1280x720 thumbnail costs ~3.6 MB of memory decoded; at 64 px wide it
    // costs a few KB.
    final cacheWidth = width == null
        ? null
        : (width! * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: imageUrl.isEmpty
            ? drawing
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
                filterQuality: FilterQuality.low,
                gaplessPlayback: true,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : drawing,
                errorBuilder: (context, error, stack) => drawing,
              ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.seed);

  final int seed;

  // sky, far ground, near ground
  static const List<List<Color>> _scenes = [
    [Color(0xFFF2B27A), Color(0xFFC4573A), Color(0xFF7A2F2F)], // desert
    [Color(0xFFF2D9A8), Color(0xFFD9A25E), Color(0xFFB9783A)], // bread
    [Color(0xFFCDE7EE), Color(0xFF2E7F96), Color(0xFFE8CF9A)], // sea
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scene = _scenes[seed % _scenes.length];
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = scene[0]);
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.3),
      h * 0.16,
      Paint()..color = AppStyle.yellow,
    );
    final far = Path()
      ..moveTo(0, h * 0.7)
      ..lineTo(w * 0.3, h * 0.42)
      ..lineTo(w * 0.55, h * 0.68)
      ..lineTo(w * 0.75, h * 0.52)
      ..lineTo(w, h * 0.7)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = scene[1]);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.78, w, h * 0.22),
      Paint()..color = scene[2],
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.seed != seed;
}

class _WavePainter extends CustomPainter {
  const _WavePainter();

  static const List<double> _heights = [0.3, 0.6, 0.9, 0.5, 0.75, 0.4, 0.6];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppStyle.brandGreen);
    final barWidth = size.width / (_heights.length * 2 + 1);
    final paint = Paint()
      ..color = AppStyle.yellow
      ..strokeCap = StrokeCap.round
      ..strokeWidth = barWidth;
    for (var i = 0; i < _heights.length; i++) {
      final x = barWidth * (i * 2 + 1.5);
      final half = size.height * 0.36 * _heights[i];
      canvas.drawLine(
        Offset(x, size.height / 2 - half),
        Offset(x, size.height / 2 + half),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => false;
}
