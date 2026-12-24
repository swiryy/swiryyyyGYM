import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ChartPoint {
  final String label;
  final double value;

  const ChartPoint({required this.label, required this.value});
}

class MetricLineChart extends StatelessWidget {
  final List<ChartPoint> points;
  final Color lineColor;
  final String unit;
  final double height;

  const MetricLineChart({
    super.key,
    required this.points,
    this.lineColor = AppColors.accent,
    this.unit = 'кг',
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'Запиши перше тренування — тут з’явиться крива росту',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _MetricLinePainter(
            points: points,
            lineColor: lineColor,
            unit: unit,
          ),
        ),
      ),
    );
  }
}

class _MetricLinePainter extends CustomPainter {
  final List<ChartPoint> points;
  final Color lineColor;
  final String unit;

  _MetricLinePainter({
    required this.points,
    required this.lineColor,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 38.0;
    const rightPad = 14.0;
    const topPad = 16.0;
    const bottomPad = 24.0;

    final chartW = math.max(10.0, size.width - leftPad - rightPad);
    final chartH = math.max(10.0, size.height - topPad - bottomPad);

    double minVal = points.first.value;
    double maxVal = points.first.value;
    for (final p in points) {
      if (p.value < minVal) minVal = p.value;
      if (p.value > maxVal) maxVal = p.value;
    }

    if ((maxVal - minVal).abs() < 0.01) {
      minVal = math.max(0, minVal - 2);
      maxVal = maxVal + 2;
    } else {
      final pad = (maxVal - minVal) * 0.18;
      minVal = math.max(0, minVal - pad);
      maxVal = maxVal + pad;
    }

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 0.8;

    for (int i = 0; i <= 2; i++) {
      final t = i / 2.0;
      final y = topPad + chartH * (1 - t);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );

      final v = minVal + (maxVal - minVal) * t;
      final labelText = v == v.roundToDouble()
          ? v.toInt().toString()
          : v.toStringAsFixed(1);

      final tp = TextPainter(
        text: TextSpan(
          text: labelText,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }

    final coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? leftPad + chartW / 2
          : leftPad + (chartW * i / (points.length - 1));
      final norm = (points[i].value - minVal) / (maxVal - minVal);
      final y = topPad + chartH * (1 - norm);
      coords.add(Offset(x, y));
    }

    if (coords.length >= 2) {
      final fillPath = Path()..moveTo(coords.first.dx, topPad + chartH);
      for (int i = 0; i < coords.length; i++) {
        if (i == 0) {
          fillPath.lineTo(coords[i].dx, coords[i].dy);
        } else {
          final prev = coords[i - 1];
          final cur = coords[i];
          final midX = (prev.dx + cur.dx) / 2;
          fillPath.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
        }
      }
      fillPath
        ..lineTo(coords.last.dx, topPad + chartH)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.22),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));
      canvas.drawPath(fillPath, fillPaint);

      final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        final prev = coords[i - 1];
        final cur = coords[i];
        final midX = (prev.dx + cur.dx) / 2;
        linePath.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
      }

      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // Subtle specular halo on latest point
    final last = coords.last;
    canvas.drawCircle(
      last,
      11,
      Paint()..color = lineColor.withValues(alpha: 0.16),
    );

    final dotFill = Paint()..color = lineColor;
    final dotStroke = Paint()
      ..color = AppColors.bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < coords.length; i++) {
      final r = i == coords.length - 1 ? 4.8 : 3.0;
      canvas.drawCircle(coords[i], r, dotFill);
      canvas.drawCircle(coords[i], r, dotStroke);
    }

    final labelIndices = <int>{0, points.length - 1};
    if (points.length >= 3) {
      labelIndices.add(points.length ~/ 2);
    }
    for (final idx in labelIndices) {
      final c = coords[idx];
      final tp = TextPainter(
        text: TextSpan(
          text: points[idx].label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (c.dx - tp.width / 2)
          .clamp(leftPad, size.width - rightPad - tp.width);
      tp.paint(canvas, Offset(dx, topPad + chartH + 7));
    }
  }

  @override
  bool shouldRepaint(covariant _MetricLinePainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.lineColor != lineColor;
  }
}

/// Precision circular macro gauge (Apple Fitness inspired, monochrome + single accent).
class PrecisionRingGauge extends StatelessWidget {
  final double progress;
  final String valueText;
  final String label;
  final String sublabel;
  final Color ringColor;

  const PrecisionRingGauge({
    super.key,
    required this.progress,
    required this.valueText,
    required this.label,
    required this.sublabel,
    this.ringColor = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        children: [
          SizedBox(
            width: 82,
            height: 82,
            child: CustomPaint(
              painter: _RingPainter(
                progress: progress.clamp(0.0, 1.0),
                color: ringColor,
              ),
              child: Center(
                child: Text(
                  valueText,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            sublabel,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5;

    // Background glass track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5,
    );

    if (progress > 0.005) {
      final sweep = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
