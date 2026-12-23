import 'dart:ui';

/// The drawing tools available in the studio.
enum DrawTool { pencil, brush, eraser }

/// One continuous stroke drawn by the user, in canvas pixel coordinates.
class DrawingStroke {
  final List<Offset> points;
  final Color color;
  final double width;
  final DrawTool tool;

  DrawingStroke({
    required this.points,
    required this.color,
    required this.width,
    required this.tool,
  });
}
