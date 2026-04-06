import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

// ─── Branded Background Painter ───────────────────────────────────────────────
class SenseBackgroundPainter extends CustomPainter {
  final double animValue; // 0.0 – 1.0 pulsing anim

  SenseBackgroundPainter({required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    _drawGradientOrbs(canvas, size);
    _drawECGGrid(canvas, size);
    _drawNeuralNodes(canvas, size);
    _drawHeadSilhouette(canvas, size);
    _drawCircuitPaths(canvas, size);
    _drawAnimatedPulse(canvas, size);
  }

  void _drawGradientOrbs(Canvas canvas, Size size) {
    // Top-right cyan orb
    _drawOrb(canvas,
      center: Offset(size.width * 0.88, size.height * 0.12),
      radius: size.width * 0.35,
      colors: [SC.cyan.withOpacity(0.07), Colors.transparent],
    );
    // Bottom-left violet orb
    _drawOrb(canvas,
      center: Offset(size.width * 0.08, size.height * 0.82),
      radius: size.width * 0.28,
      colors: [SC.violet.withOpacity(0.06), Colors.transparent],
    );
    // Center-top indigo orb
    _drawOrb(canvas,
      center: Offset(size.width * 0.5, 0),
      radius: size.width * 0.3,
      colors: [SC.indigo.withOpacity(0.04), Colors.transparent],
    );
  }

  void _drawOrb(Canvas canvas, {
    required Offset center,
    required double radius,
    required List<Color> colors,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(colors: colors).createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    canvas.drawCircle(center, radius, paint);
  }

  void _drawECGGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SC.cyan.withOpacity(0.05)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int row = 0; row < 4; row++) {
      final y = size.height * (0.18 + row * 0.22);
      final xOffset = (row % 2 == 0) ? 0.0 : size.width * 0.1;
      final path = Path();
      double x = xOffset;
      path.moveTo(x, y);

      while (x < size.width + 80) {
        path.lineTo(x + 18, y);
        path.lineTo(x + 22, y - 7);
        path.lineTo(x + 24, y + 14);
        path.lineTo(x + 27, y - 12);
        path.lineTo(x + 30, y + 5);
        path.lineTo(x + 33, y);
        path.lineTo(x + 70, y);
        x += 70;
      }
      canvas.drawPath(path, paint);
    }
  }

  void _drawNeuralNodes(Canvas canvas, Size size) {
    final nodePaint = Paint()
      ..color = SC.indigo.withOpacity(0.06)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = SC.indigo.withOpacity(0.03)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final nodes = [
      Offset(size.width * 0.04, size.height * 0.25),
      Offset(size.width * 0.10, size.height * 0.40),
      Offset(size.width * 0.05, size.height * 0.55),
      Offset(size.width * 0.14, size.height * 0.68),
      Offset(size.width * 0.90, size.height * 0.35),
      Offset(size.width * 0.96, size.height * 0.50),
      Offset(size.width * 0.88, size.height * 0.65),
      Offset(size.width * 0.94, size.height * 0.78),
    ];

    for (int i = 0; i < nodes.length - 1; i++) {
      canvas.drawLine(nodes[i], nodes[i + 1], linePaint);
    }
    // Cross connections
    if (nodes.length > 4) {
      canvas.drawLine(nodes[1], nodes[2], linePaint);
    }

    for (int i = 0; i < nodes.length; i++) {
      final r = i % 2 == 0 ? 3.5 : 2.5;
      canvas.drawCircle(nodes[i], r, nodePaint);
      // hollow ring
      canvas.drawCircle(nodes[i], r + 4,
        Paint()
          ..color = SC.indigo.withOpacity(0.025)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6,
      );
    }
  }

  void _drawHeadSilhouette(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SC.indigo.withOpacity(0.028)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width * 0.87;
    final cy = size.height * 0.28;
    final s = size.height * 0.22;

    final path = Path();
    // Head shape (profile)
    path.moveTo(cx, cy - s * 0.85);
    path.cubicTo(cx + s * 0.45, cy - s * 0.85, cx + s * 0.65, cy - s * 0.3, cx + s * 0.65, cy + s * 0.05);
    path.cubicTo(cx + s * 0.65, cy + s * 0.45, cx + s * 0.35, cy + s * 0.75, cx + s * 0.15, cy + s * 0.85);
    path.cubicTo(cx, cy + s * 0.9, cx - s * 0.1, cy + s * 0.65, cx - s * 0.12, cy + s * 0.45);
    path.cubicTo(cx - s * 0.35, cy + s * 0.35, cx - s * 0.45, cy + s * 0.05, cx - s * 0.38, cy - s * 0.25);
    path.cubicTo(cx - s * 0.3, cy - s * 0.65, cx - s * 0.1, cy - s * 0.85, cx, cy - s * 0.85);
    canvas.drawPath(path, paint);

    // Headband line
    final bandPaint = Paint()
      ..color = SC.cyan.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - s * 0.38, cy - s * 0.12),
      Offset(cx + s * 0.62, cy - s * 0.12),
      bandPaint,
    );

    // ECG on headband
    final ecgPaint = Paint()
      ..color = SC.cyan.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final ecgPath = Path();
    ecgPath.moveTo(cx + s * 0.1, cy - s * 0.12);
    ecgPath.lineTo(cx + s * 0.2, cy - s * 0.12);
    ecgPath.lineTo(cx + s * 0.22, cy - s * 0.22);
    ecgPath.lineTo(cx + s * 0.25, cy - s * 0.02);
    ecgPath.lineTo(cx + s * 0.28, cy - s * 0.18);
    ecgPath.lineTo(cx + s * 0.31, cy - s * 0.12);
    ecgPath.lineTo(cx + s * 0.45, cy - s * 0.12);
    canvas.drawPath(ecgPath, ecgPaint);

    // Circuit dots
    final dotPaint = Paint()..color = SC.violet.withOpacity(0.05)..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx - s * 0.2, cy + s * 0.1), 3, dotPaint);
    canvas.drawCircle(Offset(cx - s * 0.15, cy - s * 0.35), 2.5, dotPaint);
    canvas.drawCircle(Offset(cx + s * 0.0, cy + s * 0.5), 2, dotPaint);
  }

  void _drawCircuitPaths(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SC.violet.withOpacity(0.05)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    // Bottom-left circuit
    final path = Path();
    path.moveTo(0, size.height * 0.78);
    path.lineTo(size.width * 0.06, size.height * 0.78);
    path.lineTo(size.width * 0.06, size.height * 0.72);
    path.lineTo(size.width * 0.14, size.height * 0.72);
    path.lineTo(size.width * 0.14, size.height * 0.66);
    path.lineTo(size.width * 0.22, size.height * 0.66);
    canvas.drawPath(path, paint);

    // Bottom-right circuit
    final path2 = Path();
    path2.moveTo(size.width, size.height * 0.85);
    path2.lineTo(size.width * 0.94, size.height * 0.85);
    path2.lineTo(size.width * 0.94, size.height * 0.92);
    path2.lineTo(size.width * 0.86, size.height * 0.92);
    canvas.drawPath(path2, paint);

    // Dots at junctions
    final dotPaint = Paint()
      ..color = SC.violet.withOpacity(0.07)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.06, size.height * 0.72), 3, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.14, size.height * 0.66), 3, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.94, size.height * 0.85), 3, dotPaint);
  }

  void _drawAnimatedPulse(Canvas canvas, Size size) {
    // Subtle expanding ring from center-right area
    final center = Offset(size.width * 0.85, size.height * 0.5);
    final maxR = size.width * 0.15;
    final r = maxR * animValue;
    final opacity = (1 - animValue) * 0.04;

    canvas.drawCircle(center, r,
      Paint()
        ..color = SC.cyan.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(SenseBackgroundPainter old) =>
      old.animValue != animValue;
}

// ─── Radial Pulse Painter ─────────────────────────────────────────────────────
class PulsePainter extends CustomPainter {
  final double animValue;
  final Color color;
  final int ringCount;

  PulsePainter({
    required this.animValue,
    required this.color,
    this.ringCount = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;

    for (int i = 0; i < ringCount; i++) {
      final offset = i / ringCount;
      final progress = (animValue + offset) % 1.0;
      final r = maxR * progress;
      final opacity = (1 - progress) * 0.5;

      canvas.drawCircle(center, r,
        Paint()
          ..color = color.withOpacity(opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 + (1 - progress) * 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(PulsePainter old) => old.animValue != animValue;
}

// ─── ECG Line Painter ─────────────────────────────────────────────────────────
class EcgPainter extends CustomPainter {
  final double progress; // 0.0 – 1.0
  final Color color;
  final double strokeWidth;

  EcgPainter({
    required this.progress,
    required this.color,
    this.strokeWidth = 2.0,
  });

  static const List<List<double>> _waveSegments = [
    [0.0, 0.5],
    [0.08, 0.5],
    [0.12, 0.22],
    [0.16, 0.78],
    [0.20, 0.15],
    [0.24, 0.68],
    [0.28, 0.5],
    [0.40, 0.5],
    [0.44, 0.35],
    [0.48, 0.5],
    [0.58, 0.5],
    [0.62, 0.22],
    [0.66, 0.78],
    [0.70, 0.15],
    [0.74, 0.68],
    [0.78, 0.5],
    [1.0, 0.5],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final clippedProgress = progress.clamp(0.0, 1.0);
    final path = Path();
    bool started = false;

    for (int i = 0; i < _waveSegments.length; i++) {
      final seg = _waveSegments[i];
      final xNorm = seg[0];
      final yNorm = seg[1];

      if (xNorm > clippedProgress) break;

      final x = xNorm * size.width;
      final y = yNorm * size.height;

      if (!started) {
        path.moveTo(x, y);
        started = true;
      } else {
        path.lineTo(x, y);
      }
    }

    if (started) canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(EcgPainter old) => old.progress != progress;
}

// ─── Sparkline Painter ────────────────────────────────────────────────────────
class SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool filled;

  SparklinePainter({
    required this.data,
    required this.color,
    this.filled = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final minV = data.reduce(math.min);
    final maxV = data.reduce(math.max);
    final range = (maxV - minV).abs();
    final safeRange = range < 0.001 ? 1.0 : range;

    final pts = List.generate(data.length, (i) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - ((data[i] - minV) / safeRange) * size.height * 0.85 - size.height * 0.075;
      return Offset(x, y);
    });

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Smooth the path
    final path = Path();
    path.moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      final p0 = pts[i - 1];
      final p1 = pts[i];
      final cp1 = Offset((p0.dx + p1.dx) / 2, p0.dy);
      final cp2 = Offset((p0.dx + p1.dx) / 2, p1.dy);
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
    }

    if (filled) {
      final fillPath = Path.from(path);
      fillPath.lineTo(pts.last.dx, size.height);
      fillPath.lineTo(pts.first.dx, size.height);
      fillPath.close();

      canvas.drawPath(fillPath,
        Paint()
          ..shader = LinearGradient(
            colors: [color.withOpacity(0.2), color.withOpacity(0.0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Offset.zero & size)
          ..style = PaintingStyle.fill,
      );
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(SparklinePainter old) => old.data != data;
}

// ─── Emotion Orbit Painter ────────────────────────────────────────────────────
class EmotionOrbitPainter extends CustomPainter {
  final double rotation;
  final Color color;

  EmotionOrbitPainter({required this.rotation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.46;

    // Dashed orbit ring
    final paint = Paint()
      ..color = color.withOpacity(0.15)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.translate(-center.dx, -center.dy);

    // Draw dashed circle
    const dashCount = 60;
    for (int i = 0; i < dashCount; i++) {
      if (i % 3 == 0) continue;
      final startAngle = (i / dashCount) * 2 * math.pi;
      final sweepAngle = (1 / dashCount) * 2 * math.pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: maxR),
        startAngle, sweepAngle, false, paint,
      );
    }

    // Dot orbiting
    final dotX = center.dx + maxR * math.cos(0);
    final dotY = center.dy + maxR * math.sin(0);
    canvas.drawCircle(Offset(dotX, dotY), 4,
      Paint()..color = color.withOpacity(0.5)..style = PaintingStyle.fill);

    canvas.restore();
  }

  @override
  bool shouldRepaint(EmotionOrbitPainter old) => old.rotation != rotation;
}
