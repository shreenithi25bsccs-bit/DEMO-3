import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../models/daily_design.dart';
import '../state/app_scope.dart';
import '../theme/draw_colors.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/colour_palette.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/daily_design_card.dart';
import '../widgets/mandala_painter.dart';
import '../widgets/mandala_quiz_sheet.dart';
import '../widgets/mood_tracker_card.dart';
import '../widgets/profile_switcher.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/studio_history_panel.dart';
import 'gallery_screen.dart';

class _FillChange {
  final String designId;
  final int regionIndex;
  final Color? previous;

  const _FillChange({
    required this.designId,
    required this.regionIndex,
    required this.previous,
  });
}

/// Colour-in Mandala Art Studio: pick a design, choose colours, click to fill
/// and save each finished mandala to My Gallery.
class MandalaStudioScreen extends StatefulWidget {
  final DailyDesign? dailyDesign;

  const MandalaStudioScreen({super.key, this.dailyDesign});

  @override
  State<MandalaStudioScreen> createState() => _MandalaStudioScreenState();
}

class _MandalaStudioScreenState extends State<MandalaStudioScreen> {
  String _designId = kMandalaDesigns.first.id;
  Color _selectedColor = kPalette[9];
  final Map<String, Map<int, Color>> _fillsByDesign = {};
  final List<_FillChange> _history = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final design = widget.dailyDesign;
    if (design != null) {
      if (design.mandalaDesignId != null) {
        _designId = design.mandalaDesignId!;
      }
      if (design.palette.isNotEmpty) {
        _selectedColor = design.palette.first;
      }
    }
  }

  Map<int, Color> get _currentFills =>
      _fillsByDesign.putIfAbsent(_designId, () => {});

  void _selectDesign(String id) {
    setState(() => _designId = id);
  }

  void _selectColor(Color color) {
    setState(() => _selectedColor = color);
  }

  Future<void> _pickCustomColour() async {
    final picked = await showColorPickerSheet(
      context,
      initialColor: _selectedColor,
    );
    if (picked == null || !mounted) return;
    _selectColor(picked);
  }

  void _handleTap(TapDownDetails details, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = mandalaRadius(size);
    final regions = buildMandalaRegions(_designId, center, radius);
    // Top-most region wins if regions ever touch.
    for (var i = regions.length - 1; i >= 0; i--) {
      if (regions[i].path.contains(details.localPosition)) {
        _fillRegion(i);
        return;
      }
    }
  }

  void _fillRegion(int index) {
    final fills = _currentFills;
    final previous = fills[index];
    if (previous == _selectedColor) return;
    setState(() {
      _history.add(
        _FillChange(
          designId: _designId,
          regionIndex: index,
          previous: previous,
        ),
      );
      fills[index] = _selectedColor;
    });
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      final change = _history.removeLast();
      final fills = _fillsByDesign[change.designId];
      if (fills == null) return;
      if (change.previous == null) {
        fills.remove(change.regionIndex);
      } else {
        fills[change.regionIndex] = change.previous!;
      }
    });
  }

  Future<void> _resetDesign() async {
    final fills = _fillsByDesign[_designId];
    if (fills == null || fills.isEmpty) return;
    final designName = kMandalaDesigns
        .firstWhere((d) => d.id == _designId)
        .name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset $designName?'),
        content: const Text(
          'This clears the colours on this design only. Anything you already saved stays safe in My Gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      fills.clear();
      _history.removeWhere((c) => c.designId == _designId);
    });
  }

  Future<void> _startNewMandala() async {
    if (_saving) return;
    final currentFills = _fillsByDesign[_designId];
    final hasUnsaved = currentFills != null && currentFills.isNotEmpty;

    if (hasUnsaved) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start a new mandala?'),
          content: const Text(
            'This opens a brand-new mandala design on a blank canvas. Everything you already saved stays safe in My Gallery — no old mandala artwork is changed or removed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep colouring'),
            ),
            FilledButton(
              key: const Key('confirm-new-mandala-button'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Start new'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    final currentIndex = kMandalaDesigns.indexWhere(
      (design) => design.id == _designId,
    );
    final nextDesign =
        kMandalaDesigns[(currentIndex + 1) % kMandalaDesigns.length];
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _fillsByDesign.clear();
      _history.clear();
      _designId = nextDesign.id;
      _selectedColor = kPalette[9];
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Fresh ${nextDesign.name} mandala ready ✨ Your old mandalas are safe.',
          ),
        ),
      );
  }

  Future<void> _save() async {
    final fills = _fillsByDesign[_designId];
    if (_saving || fills == null || fills.isEmpty) return;

    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      final artwork = await app.saveMandala(
        designId: _designId,
        fills: Map<int, Color>.from(fills),
      );
      if (!mounted) return;
      setState(() => _saving = false);

      // Small friendly quiz right after the mandala is saved.
      final entry = await showMandalaReflectionSheet(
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
        kindNoun: 'mandala',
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
              'Could not save right now. Your mandala is still safe on the canvas.',
            ),
          ),
        );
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
    final fills = _fillsByDesign[_designId] ?? const <int, Color>{};
    final total = mandalaRegionCount(_designId);
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return SaveShortcut(
      onSave: _save,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mandala Studio'),
          actions: [
            IconButton(
              key: const Key('mood-tracker-button'),
              tooltip: 'Mood tracker',
              onPressed: () => showMoodTrackerSheet(
                context,
                activityId: 'mandala:studio',
                hobbyId: 'mandala',
                activityLabel: 'Mandala Studio session',
              ),
              icon: const Icon(Icons.mood_rounded),
            ),
            if (!wide)
              Builder(
                builder: (btnContext) => IconButton(
                  key: const Key('history-panel-button'),
                  tooltip: 'Old mandalas',
                  onPressed: () => Scaffold.of(btnContext).openEndDrawer(),
                  icon: const Icon(Icons.collections_bookmark_outlined),
                ),
              ),
            IconButton(
              key: const Key('mandala-undo-button'),
              tooltip: 'Undo last fill',
              onPressed: _history.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              key: const Key('mandala-reset-button'),
              tooltip: 'Reset this mandala',
              onPressed: fills.isEmpty ? null : _resetDesign,
              icon: const Icon(Icons.restart_alt_rounded),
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
                      kind: 'mandala',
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
            kind: 'mandala',
            wide: wide,
            onSelect: _openArtwork,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 0, 6),
                  child: SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(right: 16),
                      itemCount: kMandalaDesigns.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final design = kMandalaDesigns[index];
                        return _DesignPill(
                          design: design,
                          selected: design.id == _designId,
                          onTap: () => _selectDesign(design.id),
                        );
                      },
                    ),
                  ),
                ),
                if (widget.dailyDesign != null)
                  DailyDesignBanner(design: widget.dailyDesign!),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 2),
                  child: Row(
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Pick a colour, then click any part of the mandala to fill it.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const ProfileSwitchChip(),
                      const SizedBox(width: 8),
                      Text(
                        '${fills.length} / $total filled',
                        key: const Key('mandala-progress'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 560,
                          maxHeight: 560,
                        ),
                        child: AspectRatio(
                          aspectRatio: 1,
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
                                final size = Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                );
                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    key: const Key('mandala-canvas'),
                                    behavior: HitTestBehavior.opaque,
                                    onTapDown: (details) =>
                                        _handleTap(details, size),
                                    child: CustomPaint(
                                      painter: MandalaPainter(
                                        designId: _designId,
                                        fills: fills,
                                      ),
                                      child: const SizedBox.expand(),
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
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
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
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Colours',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ColourPalette(
                            selected: _selectedColor,
                            onSelected: _selectColor,
                            onCustom: _pickCustomColour,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          key: const Key('new-mandala-button'),
                          onPressed: _saving ? null : _startNewMandala,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New mandala'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('mandala-save-button'),
                            onPressed: fills.isEmpty || _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save_alt_rounded),
                            label: Text(
                              _saving
                                  ? 'Saving…'
                                  : 'Save mandala to My Gallery',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesignPill extends StatelessWidget {
  final MandalaDesign design;
  final bool selected;
  final VoidCallback onTap;

  const _DesignPill({
    required this.design,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: Key('mandala-design-${design.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.6),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(design.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                design.name,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
