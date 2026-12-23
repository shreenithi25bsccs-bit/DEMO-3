import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/creator_scenes.dart';

/// Paints the saved scene for Dream Room, Garden or Cute Pet artworks.
void paintCreatorScene(
  Canvas canvas,
  Size size,
  String kind,
  List<String> items,
  String? themeId,
) {
  final data = creatorDataFor(kind);
  var theme = data.themes.first;
  for (final preset in data.themes) {
    if (preset.name == themeId) {
      theme = preset;
      break;
    }
  }

  final rect = Offset.zero & size;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        colors: [theme.top, theme.bottom],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect),
  );

  // Soft ground / floor area.
  final groundHeight = size.height * (kind == 'dream_room' ? 0.28 : 0.34);
  final groundRect = Rect.fromLTWH(
    0,
    size.height - groundHeight,
    size.width,
    groundHeight,
  );
  canvas.drawRect(
    groundRect,
    Paint()..color = theme.ground.withValues(alpha: 0.85),
  );

  if (kind == 'dream_room') {
    // Window and rug for a cosy room feel.
    final window = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.10,
        size.width * 0.22,
        size.height * 0.24,
      ),
      Radius.circular(size.width * 0.02),
    );
    canvas.drawRRect(
      window,
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.drawRRect(
      window,
      Paint()
        ..color = theme.accent.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, size.width * 0.008),
    );
    final rug = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.78),
      width: size.width * 0.44,
      height: size.height * 0.14,
    );
    canvas.drawOval(rug, Paint()..color = theme.accent.withValues(alpha: 0.22));
  } else if (kind == 'garden') {
    // Rolling hill and a friendly sun.
    final hill = Path()
      ..moveTo(0, size.height * 0.66)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.56,
        size.width * 0.6,
        size.height * 0.66,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.74,
        size.width,
        size.height * 0.62,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      hill,
      Paint()..color = theme.ground.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.16),
      size.width * 0.08,
      Paint()..color = const Color(0xFFFFF59D),
    );
  } else if (kind == 'pet') {
    // Playful soft bubbles.
    for (var i = 0; i < 5; i++) {
      final angle = i * math.pi / 2.5;
      canvas.drawCircle(
        Offset(
          size.width * (0.5 + 0.36 * math.cos(angle)),
          size.height * (0.42 + 0.28 * math.sin(angle)),
        ),
        size.width * 0.05,
        Paint()..color = Colors.white.withValues(alpha: 0.28),
      );
    }
  }

  if (items.isEmpty) return;

  final count = items.length;
  final cols = count == 1 ? 1 : (count <= 4 ? 2 : 3);
  final rows = math.max(1, (count / cols).ceil());
  final top = size.height * 0.12;
  final bottom = size.height * 0.88;
  final left = size.width * 0.12;
  final right = size.width * 0.88;
  final cellW = (right - left) / cols;
  final cellH = (bottom - top) / rows;
  final fontSize = math.min(cellW, cellH) * 0.68;

  for (var i = 0; i < count; i++) {
    final row = i ~/ cols;
    final col = i % cols;
    final rowCount = row == rows - 1 ? count - row * cols : cols;
    final rowLeft = left + ((cols - rowCount) * cellW / 2);
    final center = Offset(
      rowLeft + (col + 0.5) * cellW,
      top + (row + 0.5) * cellH,
    );
    final painter = TextPainter(
      text: TextSpan(
        text: items[i],
        style: TextStyle(fontSize: math.max(12, fontSize)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }
}
