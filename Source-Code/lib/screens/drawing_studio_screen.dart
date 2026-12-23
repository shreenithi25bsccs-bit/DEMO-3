import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../models/daily_design.dart';
import '../models/drawing.dart';
import '../state/app_scope.dart';
import '../theme/draw_colors.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/colour_palette.dart';
import '../widgets/daily_design_card.dart';
import '../widgets/mood_log_sheet.dart';
import '../widgets/mood_tracker_card.dart';
import '../widgets/profile_switcher.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/studio_history_panel.dart';
import 'gallery_screen.dart';

/// A free-drawing studio that works with a mouse or finger.
class DrawingStudioScreen extends StatefulWidget {
  final DailyDesign? dailyDesign;

  const DrawingStudioScreen({super.key, this.dailyDesign});

  @override
  State<DrawingStudioScreen> createState() => _DrawingStudioScreenState();
}

class _DrawingStudioScreenState extends State<DrawingStudioScreen> {
  final List<DrawingStroke> _strokes = [];
  DrawingStroke? _current;

  DrawTool _tool = DrawTool.pencil;
  DrawTool _lastPaintTool = DrawTool.pencil;
  Color _color = kPalette.first;

  final Map<DrawTool, double> _sizes = {
    DrawTool.pencil: 3,
    DrawTool.brush: 14,
    DrawTool.eraser: 28,
  };

  static const Map<DrawTool, double> _minSizes = {
    DrawTool.pencil: 1,
    DrawTool.brush: 2,
    DrawTool.eraser: 6,
  };

  static const Map<DrawTool, double> _maxSizes = {
    DrawTool.pencil: 10,
    DrawTool.brush: 40,
    DrawTool.eraser: 60,
  };

  Size _canvasSize = Size.zero;
  bool _saving = false;

  double get _activeSize => _sizes[_tool]!;
  double get _minSize => _minSizes[_tool]!;
  double get _maxSize => _maxSizes[_tool]!;

  bool get _hasStrokes => _strokes.isNotEmpty;

  void _selectTool(DrawTool tool) {
    setState(() {
      _tool = tool;
      if (tool != DrawTool.eraser) {
        _lastPaintTool = tool;
      }
    });
  }

  void _selectColor(Color color) {
    setState(() {
      _color = color;
      // Choosing a colour brings you back to drawing from the eraser.
      if (_tool == DrawTool.eraser) {
        _tool = _lastPaintTool;
      }
    });
  }

  Future<void> _pickCustomColour() async {
    final picked = await showColorPickerSheet(context, initialColor: _color);
    if (picked == null || !mounted) return;
    _selectColor(picked);
  }

  void _setActiveSize(double value) {
    setState(() {
      _sizes[_tool] = value.clamp(_minSize, _maxSize);
    });
  }

  void _onPointerDown(PointerDownEvent event) {
    final stroke = DrawingStroke(
      points: [event.localPosition],
      color: _color,
      width: _activeSize,
      tool: _tool,
    );
    setState(() {
      _strokes.add(stroke);
      _current = stroke;
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    final current = _current;
    if (current == null) return;
    setState(() {
      current.points.add(event.localPosition);
    });
  }

  void _onPointerUp(PointerEvent event) {
    if (_current == null) return;
    setState(() => _current = null);
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() {
      _current = null;
      _strokes.removeLast();
    });
  }

  Future<void> _save() async {
    if (_saving || _strokes.isEmpty || _canvasSize.isEmpty) return;
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      final artwork = await app.saveDrawing(
        strokes: _strokes,
        canvasSize: _canvasSize,
      );
      if (!mounted) return;
      setState(() => _saving = false);

      // Short friendly check-in right after the drawing is saved.
      final entry = await showDrawingReflectionSheet(
        context,
        artworkTitle: artwork.title,
      );
      if (!mounted) return;
      var journalAdded = false;
      if (entry != null) {
        await app.addEntry(entry);
        journalAdded = true;
      }
      if (!mounted) return;
      final viewInGallery = await showActivityCompletedDialog(
        context,
        kindNoun: 'drawing',
        artworkTitle: artwork.title,
        journalAdded: journalAdded,
      );
      if (!mounted) return;
      if (viewInGallery) {
        navigator.push(
          MaterialPageRoute(
            builder: (_) => ArtworkDetailScreen(artwork: artwork),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Could not save right now. Your drawing is still safe on the canvas.',
            ),
          ),
        );
    }
  }

  Future<void> _startNewDrawing() async {
    if (_saving) return;
    if (_hasStrokes) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start a new drawing?'),
          content: const Text(
            'This opens a fresh blank canvas. Everything you already saved stays safe in My Gallery — no old drawing is changed or deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep drawing'),
            ),
            FilledButton(
              key: const Key('confirm-new-drawing-button'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Start new'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _strokes.clear();
      _current = null;
      _tool = DrawTool.pencil;
      _lastPaintTool = DrawTool.pencil;
      _color = kPalette.first;
      _sizes[DrawTool.pencil] = 3;
      _sizes[DrawTool.brush] = 14;
      _sizes[DrawTool.eraser] = 28;
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Fresh blank canvas ready ✨ Your old drawings are safe.',
          ),
        ),
      );
  }

  Future<void> _clear() async {
    if (_strokes.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear your drawing?'),
        content: const Text(
          'This clears the canvas only. Anything you already saved stays safe in My Gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep drawing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear canvas'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _strokes.clear();
        _current = null;
      });
    }
  }

  void _openArtwork(SavedArtwork artwork) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ArtworkDetailScreen(artwork: artwork)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return SaveShortcut(
      onSave: _save,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Drawing Studio'),
          actions: [
            IconButton(
              key: const Key('mood-tracker-button'),
              tooltip: 'Mood tracker',
              onPressed: () => showMoodTrackerSheet(
                context,
                activityId: 'drawing:studio',
                hobbyId: 'drawing',
                activityLabel: 'Drawing Studio session',
              ),
              icon: const Icon(Icons.mood_rounded),
            ),
            if (!wide)
              Builder(
                builder: (btnContext) => IconButton(
                  key: const Key('history-panel-button'),
                  tooltip: 'Old drawings',
                  onPressed: () => Scaffold.of(btnContext).openEndDrawer(),
                  icon: const Icon(Icons.collections_bookmark_outlined),
                ),
              ),
            IconButton(
              key: const Key('undo-button'),
              tooltip: 'Undo last stroke',
              onPressed: _hasStrokes ? _undo : null,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              key: const Key('clear-button'),
              tooltip: 'Clear canvas',
              onPressed: _hasStrokes ? _clear : null,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ),
        endDrawer: wide
            ? null
            : Drawer(
                width: 310,
                child: Builder(
                  builder: (drawerContext) => SafeArea(
                    child: StudioHistoryPanel(
                      kind: 'drawing',
                      onClose: () => Navigator.of(drawerContext).pop(),
                      onSelect: (artwork) {
                        Navigator.of(drawerContext).pop();
                        _openArtwork(artwork);
                      },
                    ),
                  ),
                ),
              ),
        body: SafeArea(
          top: false,
          child: StudioHistoryLayout(
            kind: 'drawing',
            wide: wide,
            onSelect: _openArtwork,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.mouse_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Draw freely with your mouse or finger — just click and drag.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const ProfileSwitchChip(),
                    ],
                  ),
                ),
                if (widget.dailyDesign != null)
                  DailyDesignBanner(design: widget.dailyDesign!),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Container(
                          decoration: BoxDecoration(
                            color: kPaperColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.06),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.10),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              _canvasSize = Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              );
                              return MouseRegion(
                                cursor: SystemMouseCursors.precise,
                                child: Listener(
                                  key: const Key('drawing-canvas'),
                                  behavior: HitTestBehavior.opaque,
                                  onPointerDown: _onPointerDown,
                                  onPointerMove: _onPointerMove,
                                  onPointerUp: _onPointerUp,
                                  onPointerCancel: _onPointerUp,
                                  child: SizedBox.expand(
                                    child: CustomPaint(
                                      painter: _DrawingPainter(_strokes),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _Toolbar(
          tool: _tool,
          onTool: _selectTool,
          color: _color,
          onColor: _selectColor,
          onCustomColour: _pickCustomColour,
          size: _activeSize,
          minSize: _minSize,
          maxSize: _maxSize,
          onSize: _setActiveSize,
          canSave: _hasStrokes && !_saving,
          saving: _saving,
          onSave: _save,
          onNew: _startNewDrawing,
          canStartNew: !_saving,
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  final DrawTool tool;
  final ValueChanged<DrawTool> onTool;
  final Color color;
  final ValueChanged<Color> onColor;
  final VoidCallback onCustomColour;
  final double size;
  final double minSize;
  final double maxSize;
  final ValueChanged<double> onSize;
  final bool canSave;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onNew;
  final bool canStartNew;

  const _Toolbar({
    required this.tool,
    required this.onTool,
    required this.color,
    required this.onColor,
    required this.onCustomColour,
    required this.size,
    required this.minSize,
    required this.maxSize,
    required this.onSize,
    required this.canSave,
    required this.saving,
    required this.onSave,
    required this.onNew,
    required this.canStartNew,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sizeLabel = switch (tool) {
      DrawTool.pencil => 'Pencil size',
      DrawTool.brush => 'Brush size',
      DrawTool.eraser => 'Eraser size',
    };
    final previewDiameter = size.clamp(4.0, 32.0);
    final divisions = math.max(
      1,
      ((maxSize - minSize) / (tool == DrawTool.pencil ? 1 : 2)).round(),
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ToolButton(
                        key: const Key('tool-pencil'),
                        icon: Icons.edit_rounded,
                        label: 'Pencil',
                        selected: tool == DrawTool.pencil,
                        onTap: () => onTool(DrawTool.pencil),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ToolButton(
                        key: const Key('tool-brush'),
                        icon: Icons.brush_rounded,
                        label: 'Brush',
                        selected: tool == DrawTool.brush,
                        onTap: () => onTool(DrawTool.brush),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ToolButton(
                        key: const Key('tool-eraser'),
                        icon: Icons.auto_fix_normal_rounded,
                        label: 'Eraser',
                        selected: tool == DrawTool.eraser,
                        onTap: () => onTool(DrawTool.eraser),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 58,
                      child: Text(
                        'Colours',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ColourPalette(
                        selected: tool == DrawTool.eraser ? null : color,
                        onSelected: onColor,
                        onCustom: onCustomColour,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sizeLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${size.round()} px',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        key: const Key('size-slider'),
                        value: size.clamp(minSize, maxSize),
                        min: minSize,
                        max: maxSize,
                        divisions: divisions,
                        label: '${size.round()} px',
                        onChanged: onSize,
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.6,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        key: const Key('brush-preview'),
                        width: previewDiameter,
                        height: previewDiameter,
                        decoration: BoxDecoration(
                          color: tool == DrawTool.eraser ? kPaperColor : color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: tool == DrawTool.eraser
                                ? scheme.outline
                                : Colors.black12,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    OutlinedButton.icon(
                      key: const Key('new-drawing-button'),
                      onPressed: canStartNew ? onNew : null,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New drawing'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('save-button'),
                        onPressed: canSave ? onSave : null,
                        icon: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_alt_rounded),
                        label: Text(saving ? 'Saving…' : 'Save to My Gallery'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer
          : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 21,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints the paper and all strokes. Eraser strokes use [BlendMode.clear]
/// inside one shared layer, so they truly erase instead of painting over.
class _DrawingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;

  _DrawingPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final paper = Offset.zero & size;
    canvas.drawRect(paper, Paint()..color = kPaperColor);
    canvas.saveLayer(paper, Paint());

    for (final stroke in strokes) {
      switch (stroke.tool) {
        case DrawTool.pencil:
          final pencil = Paint()
            ..color = stroke.color.withValues(alpha: 0.86)
            ..strokeWidth = stroke.width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _drawStroke(canvas, stroke, pencil);
        case DrawTool.brush:
          final halo = Paint()
            ..color = stroke.color.withValues(alpha: 0.22)
            ..strokeWidth = stroke.width * 1.35
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _drawStroke(canvas, stroke, halo);
          final body = Paint()
            ..color = stroke.color
            ..strokeWidth = stroke.width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _drawStroke(canvas, stroke, body);
        case DrawTool.eraser:
          final eraser = Paint()
            ..blendMode = BlendMode.clear
            ..strokeWidth = stroke.width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..isAntiAlias = true;
          _drawStroke(canvas, stroke, eraser);
      }
    }

    canvas.restore();
  }

  void _drawStroke(Canvas canvas, DrawingStroke stroke, Paint paint) {
    final points = stroke.points;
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
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
