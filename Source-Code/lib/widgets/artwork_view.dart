import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/draw_colors.dart';
import '../data/creator_scenes.dart';
import 'creator_scene_painter.dart';
import 'makeup_painter.dart';
import 'mandala_painter.dart';

/// Draws a saved artwork (drawing, mandala or makeup look) at any size.
class ArtworkPainter extends CustomPainter {
  final SavedArtwork artwork;

  ArtworkPainter(this.artwork);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    if (artwork.kind == 'makeup') {
      Color? colour(String feature) {
        final value = artwork.makeup[feature];
        return value == null ? null : Color(value);
      }

      paintFace(
        canvas,
        size,
        lipstick: colour('lips'),
        eyeshadow: colour('eyeshadow'),
        blush: colour('blush'),
      );
      return;
    }

    if (isCreatorKind(artwork.kind)) {
      paintCreatorScene(
        canvas,
        size,
        artwork.kind,
        artwork.scene,
        artwork.sceneTheme,
      );
      return;
    }

    if (artwork.kind == 'mandala') {
      paintMandala(canvas, size, artwork.designId ?? kMandalaDesigns.first.id, {
        for (final entry in artwork.fills.entries)
          entry.key: Color(entry.value),
      });
      return;
    }

    final paper = Offset.zero & size;
    canvas.drawRect(paper, Paint()..color = kPaperColor);
    if (artwork.kind != 'drawing') return;

    canvas.saveLayer(paper, Paint());
    for (final stroke in artwork.strokes) {
      final scaled = [
        for (final p in stroke.points)
          Offset(p.dx * size.width, p.dy * size.height),
      ];
      final color = Color(stroke.colorValue);
      final width = math.max(0.7, stroke.width * size.width);

      switch (stroke.tool) {
        case 'eraser':
          final eraser = Paint()
            ..blendMode = BlendMode.clear
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _draw(canvas, scaled, eraser);
        case 'brush':
          final halo = Paint()
            ..color = color.withValues(alpha: 0.22)
            ..strokeWidth = width * 1.35
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _draw(canvas, scaled, halo);
          final body = Paint()
            ..color = color
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _draw(canvas, scaled, body);
        default: // pencil
          final pencil = Paint()
            ..color = color.withValues(alpha: 0.86)
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _draw(canvas, scaled, pencil);
      }
    }
    canvas.restore();
  }

  void _draw(Canvas canvas, List<Offset> points, Paint paint) {
    if (points.isEmpty) return;
    if (points.length == 1) {
      final dot = Paint()
        ..color = paint.color
        ..blendMode = paint.blendMode
        ..isAntiAlias = true;
      canvas.drawCircle(points.first, paint.strokeWidth / 2, dot);
      return;
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final mid = Offset(
        (current.dx + next.dx) / 2,
        (current.dy + next.dy) / 2,
      );
      path.quadraticBezierTo(current.dx, current.dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ArtworkPainter oldDelegate) =>
      oldDelegate.artwork.id != artwork.id;
}
