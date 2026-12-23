import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/draw_colors.dart';

/// One mandala design users can colour in.
class MandalaDesign {
  final String id;
  final String name;
  final String emoji;

  const MandalaDesign({
    required this.id,
    required this.name,
    required this.emoji,
  });
}

const List<MandalaDesign> kMandalaDesigns = [
  MandalaDesign(id: 'lotus', name: 'Lotus Bloom', emoji: '🪷'),
  MandalaDesign(id: 'sunburst', name: 'Sunburst', emoji: '☀️'),
  MandalaDesign(id: 'garden', name: 'Flower Garden', emoji: '🌸'),
  MandalaDesign(id: 'star', name: 'Star Mandala', emoji: '⭐'),
];

/// A closed, clickable region of a mandala.
class MandalaRegion {
  final Path path;
  const MandalaRegion(this.path);
}

double mandalaRadius(Size size) => math.min(size.width, size.height) / 2 * 0.93;

/// Number of colour-in regions for a design (same at every canvas size).
int mandalaRegionCount(String designId) =>
    buildMandalaRegions(designId, Offset.zero, 1).length;

/// Builds all colour-in regions for [designId], centred at [center].
List<MandalaRegion> buildMandalaRegions(
  String designId,
  Offset center,
  double r,
) {
  if (r <= 0) return const [];
  switch (designId) {
    case 'sunburst':
      return _sunburst(center, r);
    case 'garden':
      return _flowerGarden(center, r);
    case 'star':
      return _starMandala(center, r);
    case 'lotus':
    default:
      return _lotusBloom(center, r);
  }
}

List<MandalaRegion> _lotusBloom(Offset c, double r) {
  final regions = <MandalaRegion>[MandalaRegion(_circlePath(c, r * 0.12))];
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 8);
    regions.add(
      MandalaRegion(_petalPath(c, angle, r * 0.12, r * 0.40, r * 0.17)),
    );
  }
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + (i + 0.5) * (2 * math.pi / 8);
    regions.add(
      MandalaRegion(_petalPath(c, angle, r * 0.40, r * 0.72, r * 0.30)),
    );
  }
  regions.add(MandalaRegion(_ringPath(c, r * 0.86, r * 0.74)));
  regions.addAll(_dotRegions(c, 16, r * 0.92, r * 0.035));
  return regions;
}

List<MandalaRegion> _sunburst(Offset c, double r) {
  final regions = <MandalaRegion>[MandalaRegion(_circlePath(c, r * 0.14))];
  for (var i = 0; i < 12; i++) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 12);
    regions.add(
      MandalaRegion(_diamondPath(c, angle, r * 0.16, r * 0.48, r * 0.075)),
    );
  }
  regions.addAll(
    _dotRegions(c, 12, r * 0.57, r * 0.072, phase: -math.pi / 2 + math.pi / 12),
  );
  regions.add(MandalaRegion(_ringPath(c, r * 0.74, r * 0.68)));
  for (var i = 0; i < 12; i++) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 12);
    regions.add(
      MandalaRegion(_petalPath(c, angle, r * 0.77, r * 0.97, r * 0.14)),
    );
  }
  return regions;
}

List<MandalaRegion> _flowerGarden(Offset c, double r) {
  final regions = <MandalaRegion>[MandalaRegion(_circlePath(c, r * 0.10))];
  for (var i = 0; i < 6; i++) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 6);
    regions.add(
      MandalaRegion(_petalPath(c, angle, r * 0.10, r * 0.38, r * 0.22)),
    );
  }
  regions.addAll(
    _dotRegions(c, 6, r * 0.47, r * 0.055, phase: -math.pi / 2 + math.pi / 6),
  );
  for (var i = 0; i < 12; i++) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 12);
    regions.add(
      MandalaRegion(_petalPath(c, angle, r * 0.54, r * 0.74, r * 0.16)),
    );
  }
  regions.add(MandalaRegion(_ringPath(c, r * 0.88, r * 0.79)));
  regions.addAll(_dotRegions(c, 12, r * 0.94, r * 0.035));
  return regions;
}

List<MandalaRegion> _starMandala(Offset c, double r) {
  final regions = <MandalaRegion>[MandalaRegion(_circlePath(c, r * 0.12))];
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 8);
    regions.add(
      MandalaRegion(_diamondPath(c, angle, r * 0.30, r * 0.72, r * 0.10)),
    );
  }
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + (i + 0.5) * (2 * math.pi / 8);
    regions.add(
      MandalaRegion(_petalPath(c, angle, r * 0.22, r * 0.46, r * 0.16)),
    );
  }
  regions.add(MandalaRegion(_ringPath(c, r * 0.86, r * 0.78)));
  regions.addAll(_dotRegions(c, 16, r * 0.93, r * 0.035));
  return regions;
}

Path _circlePath(Offset center, double radius) =>
    Path()..addOval(Rect.fromCircle(center: center, radius: radius));

Path _ringPath(Offset center, double outer, double inner) {
  return Path()
    ..fillType = PathFillType.evenOdd
    ..addOval(Rect.fromCircle(center: center, radius: outer))
    ..addOval(Rect.fromCircle(center: center, radius: inner));
}

Path _petalPath(
  Offset center,
  double angle,
  double inner,
  double outer,
  double bulge,
) {
  final dir = Offset(math.cos(angle), math.sin(angle));
  final perp = Offset(-dir.dy, dir.dx);
  final base = center + dir * inner;
  final tip = center + dir * outer;
  final mid = center + dir * ((inner + outer) / 2);
  final left = mid + perp * bulge;
  final right = mid - perp * bulge;
  return Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(left.dx, left.dy, tip.dx, tip.dy)
    ..quadraticBezierTo(right.dx, right.dy, base.dx, base.dy)
    ..close();
}

Path _diamondPath(
  Offset center,
  double angle,
  double inner,
  double outer,
  double halfWidth,
) {
  final dir = Offset(math.cos(angle), math.sin(angle));
  final perp = Offset(-dir.dy, dir.dx);
  final innerPoint = center + dir * inner;
  final outerPoint = center + dir * outer;
  final mid = center + dir * ((inner + outer) / 2);
  final left = mid + perp * halfWidth;
  final right = mid - perp * halfWidth;
  return Path()
    ..moveTo(innerPoint.dx, innerPoint.dy)
    ..lineTo(left.dx, left.dy)
    ..lineTo(outerPoint.dx, outerPoint.dy)
    ..lineTo(right.dx, right.dy)
    ..close();
}

List<MandalaRegion> _dotRegions(
  Offset center,
  int count,
  double ringRadius,
  double dotRadius, {
  double phase = 0,
}) {
  return [
    for (var i = 0; i < count; i++)
      MandalaRegion(
        _circlePath(
          center +
              Offset(
                    math.cos(phase + i * 2 * math.pi / count),
                    math.sin(phase + i * 2 * math.pi / count),
                  ) *
                  ringRadius,
          dotRadius,
        ),
      ),
  ];
}

/// Paints a mandala design with any region fills (region index -> colour).
void paintMandala(
  Canvas canvas,
  Size size,
  String designId,
  Map<int, Color> fills,
) {
  canvas.drawRect(Offset.zero & size, Paint()..color = kPaperColor);
  if (size.isEmpty) return;

  final center = Offset(size.width / 2, size.height / 2);
  final radius = mandalaRadius(size);
  final regions = buildMandalaRegions(designId, center, radius);

  final fillPaint = Paint()..style = PaintingStyle.fill;
  final outline = Paint()
    ..color = kInkColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.4, radius * 0.008)
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  for (var i = 0; i < regions.length; i++) {
    fillPaint.color = fills[i] ?? kPaperColor;
    canvas.drawPath(regions[i].path, fillPaint);
    canvas.drawPath(regions[i].path, outline);
  }
}

/// CustomPainter wrapper used by Mandala Studio.
class MandalaPainter extends CustomPainter {
  final String designId;
  final Map<int, Color> fills;

  const MandalaPainter({required this.designId, required this.fills});

  @override
  void paint(Canvas canvas, Size size) {
    paintMandala(canvas, size, designId, fills);
  }

  @override
  bool shouldRepaint(covariant MandalaPainter oldDelegate) => true;
}
