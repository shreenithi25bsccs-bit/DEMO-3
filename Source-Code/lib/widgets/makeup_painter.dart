import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Radius of the face template inside [size].
double makeupFaceRadius(Size size) =>
    math.min(size.width, size.height) / 2 * 0.86;

/// Paints the friendly face template with any makeup applied on top.
void paintFace(
  Canvas canvas,
  Size size, {
  Color? lipstick,
  Color? eyeshadow,
  Color? blush,
}) {
  if (size.isEmpty) return;
  final c = Offset(size.width / 2, size.height / 2);
  final r = makeupFaceRadius(size);

  const skin = Color(0xFFF3C6A5);
  const skinShadow = Color(0xFFE5B491);
  const hair = Color(0xFF4A3428);
  const softLine = Color(0xFF3A2B22);

  // Vanity backdrop
  final backdrop = Paint()
    ..shader = const LinearGradient(
      colors: [Color(0xFFFFF1F4), Color(0xFFF1ECFF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Offset.zero & size);
  canvas.drawRect(Offset.zero & size, backdrop);

  // Soft halo behind the face
  canvas.drawCircle(
    c.translate(0, -0.05 * r),
    r * 1.04,
    Paint()..color = Colors.white.withValues(alpha: 0.55),
  );

  // Hair: bun, back hair and side locks
  final hairPaint = Paint()..color = hair;
  canvas.drawCircle(c.translate(0, -0.86 * r), 0.26 * r, hairPaint);
  canvas.drawOval(
    Rect.fromCenter(
      center: c.translate(0, -0.22 * r),
      width: 1.58 * r,
      height: 1.50 * r,
    ),
    hairPaint,
  );
  for (final sign in [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(sign * 0.60 * r, 0.16 * r),
        width: 0.42 * r,
        height: 0.98 * r,
      ),
      hairPaint,
    );
  }

  // Shoulders / top
  canvas.drawOval(
    Rect.fromCenter(
      center: c.translate(0, 1.20 * r),
      width: 2.0 * r,
      height: 0.82 * r,
    ),
    Paint()..color = const Color(0xFFB7B4F5),
  );

  // Neck
  final neck = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: c.translate(0, 0.74 * r),
      width: 0.42 * r,
      height: 0.52 * r,
    ),
    Radius.circular(0.18 * r),
  );
  canvas.drawRRect(neck, Paint()..color = skinShadow);

  // Ears
  final skinPaint = Paint()..color = skin;
  for (final sign in [-1.0, 1.0]) {
    canvas.drawCircle(c.translate(sign * 0.65 * r, 0.0), 0.115 * r, skinPaint);
  }

  // Face
  final faceRect = Rect.fromCenter(
    center: c.translate(0, -0.06 * r),
    width: 1.30 * r,
    height: 1.58 * r,
  );
  canvas.drawOval(faceRect, skinPaint);
  canvas.drawOval(
    faceRect,
    Paint()
      ..color = const Color(0xFFE0AD8B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4,
  );

  // Earrings
  for (final sign in [-1.0, 1.0]) {
    canvas.drawCircle(
      c.translate(sign * 0.675 * r, 0.10 * r),
      0.032 * r,
      Paint()..color = const Color(0xFFE8B84B),
    );
  }

  // Blush
  if (blush != null) {
    for (final sign in [-1.0, 1.0]) {
      final cheek = c.translate(sign * 0.37 * r, 0.14 * r);
      final blushPaint = Paint()
        ..shader = RadialGradient(
          colors: [blush.withValues(alpha: 0.72), blush.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: cheek, radius: 0.21 * r));
      canvas.drawCircle(cheek, 0.21 * r, blushPaint);
    }
  }

  // Eyes
  for (final sign in [-1.0, 1.0]) {
    final eye = c.translate(sign * 0.29 * r, -0.14 * r);
    final left = eye.translate(-0.155 * r, 0);
    final right = eye.translate(0.155 * r, 0);

    // Eyeshadow crescent above the eye
    if (eyeshadow != null) {
      final lid = Path()
        ..moveTo(left.dx, left.dy)
        ..quadraticBezierTo(eye.dx, eye.dy - 0.24 * r, right.dx, right.dy)
        ..quadraticBezierTo(eye.dx, eye.dy - 0.05 * r, left.dx, left.dy)
        ..close();
      canvas.drawPath(lid, Paint()..color = eyeshadow.withValues(alpha: 0.62));
    }

    // Eye white
    final white = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(eye.dx, eye.dy - 0.13 * r, right.dx, right.dy)
      ..quadraticBezierTo(eye.dx, eye.dy + 0.10 * r, left.dx, left.dy)
      ..close();
    canvas.drawPath(white, Paint()..color = const Color(0xFFFFFBF8));

    // Iris, pupil and sparkle, clipped to the eye shape
    canvas.save();
    canvas.clipPath(white);
    canvas.drawCircle(eye, 0.065 * r, Paint()..color = const Color(0xFF6B4A32));
    canvas.drawCircle(eye, 0.033 * r, Paint()..color = const Color(0xFF2A1B14));
    canvas.drawCircle(
      eye.translate(-0.02 * r, -0.024 * r),
      0.016 * r,
      Paint()..color = Colors.white,
    );
    canvas.restore();

    // Upper lash line
    final lash = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(eye.dx, eye.dy - 0.15 * r, right.dx, right.dy);
    canvas.drawPath(
      lash,
      Paint()
        ..color = softLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, 0.028 * r)
        ..strokeCap = StrokeCap.round,
    );
  }

  // Eyebrows
  final browPaint = Paint()
    ..color = hair
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(2.4, 0.045 * r)
    ..strokeCap = StrokeCap.round;
  for (final sign in [-1.0, 1.0]) {
    final inner = c.translate(sign * 0.14 * r, -0.31 * r);
    final outer = c.translate(sign * 0.46 * r, -0.285 * r);
    final control = c.translate(sign * 0.30 * r, -0.395 * r);
    final brow = Path()
      ..moveTo(inner.dx, inner.dy)
      ..quadraticBezierTo(control.dx, control.dy, outer.dx, outer.dy);
    canvas.drawPath(brow, browPaint);
  }

  // Nose
  final nose = Path()
    ..moveTo(c.dx - 0.045 * r, c.dy + 0.10 * r)
    ..quadraticBezierTo(
      c.dx - 0.085 * r,
      c.dy + 0.20 * r,
      c.dx + 0.02 * r,
      c.dy + 0.195 * r,
    );
  canvas.drawPath(
    nose,
    Paint()
      ..color = const Color(0xFFC98F6B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, 0.022 * r)
      ..strokeCap = StrokeCap.round,
  );

  // Lips
  final lipColour = lipstick ?? const Color(0xFFE5AFA9);
  final lipLine = Paint()
    ..color = const Color(0xFFB47872)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.0, 0.012 * r)
    ..strokeJoin = StrokeJoin.round;

  final l = c.translate(-0.19 * r, 0.40 * r);
  final rr = c.translate(0.19 * r, 0.40 * r);

  final upper = Path()
    ..moveTo(l.dx, l.dy)
    ..quadraticBezierTo(
      c.dx - 0.11 * r,
      c.dy + 0.325 * r,
      c.dx - 0.04 * r,
      c.dy + 0.355 * r,
    )
    ..quadraticBezierTo(
      c.dx,
      c.dy + 0.342 * r,
      c.dx + 0.04 * r,
      c.dy + 0.355 * r,
    )
    ..quadraticBezierTo(c.dx + 0.11 * r, c.dy + 0.325 * r, rr.dx, rr.dy)
    ..quadraticBezierTo(c.dx, c.dy + 0.41 * r, l.dx, l.dy)
    ..close();

  final lower = Path()
    ..moveTo(l.dx, l.dy)
    ..quadraticBezierTo(c.dx, c.dy + 0.41 * r, rr.dx, rr.dy)
    ..quadraticBezierTo(c.dx, c.dy + 0.515 * r, l.dx, l.dy)
    ..close();

  final lipFill = Paint()..color = lipColour;
  canvas.drawPath(upper, lipFill);
  canvas.drawPath(lower, lipFill);
  canvas.drawPath(upper, lipLine);
  canvas.drawPath(lower, lipLine);

  if (lipstick != null) {
    // A little shine on the lower lip.
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(0, 0.455 * r),
        width: 0.14 * r,
        height: 0.028 * r,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.30),
    );
  }
}

/// CustomPainter wrapper used by Makeup Studio.
class MakeupFacePainter extends CustomPainter {
  final Color? lipstick;
  final Color? eyeshadow;
  final Color? blush;

  const MakeupFacePainter({this.lipstick, this.eyeshadow, this.blush});

  @override
  void paint(Canvas canvas, Size size) {
    paintFace(
      canvas,
      size,
      lipstick: lipstick,
      eyeshadow: eyeshadow,
      blush: blush,
    );
  }

  @override
  bool shouldRepaint(covariant MakeupFacePainter oldDelegate) =>
      oldDelegate.lipstick != lipstick ||
      oldDelegate.eyeshadow != eyeshadow ||
      oldDelegate.blush != blush;
}
