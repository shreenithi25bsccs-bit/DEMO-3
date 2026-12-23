import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../models/daily_design.dart';
import '../state/app_scope.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/colour_palette.dart';
import '../widgets/daily_design_card.dart';
import '../widgets/makeup_painter.dart';
import '../widgets/makeup_quiz_sheet.dart';
import '../widgets/mood_tracker_card.dart';
import '../widgets/profile_switcher.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/studio_history_panel.dart';
import 'gallery_screen.dart';

/// The makeup features users can try on the face template.
enum MakeupFeature { lips, eyeshadow, blush }

extension MakeupFeatureInfo on MakeupFeature {
  String get label => switch (this) {
    MakeupFeature.lips => '💋',
    MakeupFeature.eyeshadow => '👁️',
    MakeupFeature.blush => '🌸',
  };

  String get emoji => switch (this) {
    MakeupFeature.lips => '💋',
    MakeupFeature.eyeshadow => '👁️',
    MakeupFeature.blush => '🌸',
  };
}

/// A ready-made colour combo for a quick look.
class MakeupLook {
  final String id;
  final String name;
  final String emoji;
  final Color lips;
  final Color eyeshadow;
  final Color blush;

  const MakeupLook({
    required this.id,
    required this.name,
    required this.emoji,
    required this.lips,
    required this.eyeshadow,
    required this.blush,
  });
}

const List<MakeupLook> kMakeupLooks = [
  MakeupLook(
    id: 'fresh',
    name: 'Fresh',
    emoji: '🌿',
    lips: Color(0xFFE57373),
    eyeshadow: Color(0xFFCE93D8),
    blush: Color(0xFFF8BBD0),
  ),
  MakeupLook(
    id: 'party',
    name: 'Party',
    emoji: '🎉',
    lips: Color(0xFFD81B60),
    eyeshadow: Color(0xFF7E57C2),
    blush: Color(0xFFF06292),
  ),
  MakeupLook(
    id: 'bold',
    name: 'Bold',
    emoji: '🔥',
    lips: Color(0xFFC62828),
    eyeshadow: Color(0xFF6A1B9A),
    blush: Color(0xFFFF8A65),
  ),
];

/// Which feature lives at [point] on the face template, if any.
MakeupFeature? makeupFeatureAt(Offset point, Size size) {
  if (size.isEmpty) return null;
  final c = Offset(size.width / 2, size.height / 2);
  final r = makeupFaceRadius(size);

  // Lips
  final lips = Rect.fromCenter(
    center: c.translate(0, 0.41 * r),
    width: 0.52 * r,
    height: 0.30 * r,
  );
  if (lips.contains(point)) return MakeupFeature.lips;

  // Eyes / eyeshadow
  for (final sign in [-1.0, 1.0]) {
    final eye = c.translate(sign * 0.29 * r, -0.14 * r);
    if ((point - eye).distance <= 0.21 * r) return MakeupFeature.eyeshadow;
  }

  // Cheeks / blush
  for (final sign in [-1.0, 1.0]) {
    final cheek = c.translate(sign * 0.37 * r, 0.14 * r);
    if ((point - cheek).distance <= 0.19 * r) return MakeupFeature.blush;
  }
  return null;
}

/// A fun face template studio: try lipstick, eyeshadow and blush in any colour.
class MakeupStudioScreen extends StatefulWidget {
  final DailyDesign? dailyDesign;

  const MakeupStudioScreen({super.key, this.dailyDesign});

  @override
  State<MakeupStudioScreen> createState() => _MakeupStudioScreenState();
}

class _MakeupStudioScreenState extends State<MakeupStudioScreen> {
  MakeupFeature _feature = MakeupFeature.lips;
  final Map<MakeupFeature, Color> _applied = {};
  Size _canvasSize = Size.zero;
  bool _saving = false;

  Color? get _activeColor => _applied[_feature];
  bool get _hasAny => _applied.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _applyDailyDesign(notify: false);
  }

  void _applyDailyDesign({bool notify = true}) {
    final design = widget.dailyDesign;
    if (design == null || !design.isMakeup) return;
    void apply() {
      _applied[MakeupFeature.lips] = design.lips!;
      _applied[MakeupFeature.eyeshadow] = design.eyeshadow!;
      _applied[MakeupFeature.blush] = design.blush!;
    }

    if (notify) {
      setState(apply);
    } else {
      apply();
    }
  }

  void _selectFeature(MakeupFeature feature) {
    setState(() => _feature = feature);
  }

  void _applyColor(Color color) {
    setState(() => _applied[_feature] = color);
  }

  Future<void> _pickCustomColour() async {
    final picked = await showColorPickerSheet(
      context,
      initialColor: _activeColor ?? const Color(0xFFD81B60),
    );
    if (picked == null || !mounted) return;
    _applyColor(picked);
  }

  void _applyLook(MakeupLook look) {
    setState(() {
      _applied[MakeupFeature.lips] = look.lips;
      _applied[MakeupFeature.eyeshadow] = look.eyeshadow;
      _applied[MakeupFeature.blush] = look.blush;
    });
  }

  void _resetLook() {
    if (_applied.isEmpty) return;
    setState(() => _applied.clear());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Fresh face! ✨ Pick a feature and try a colour.'),
        ),
      );
  }

  void _handleFaceTap(TapDownDetails details) {
    if (_canvasSize.isEmpty) return;
    final feature = makeupFeatureAt(details.localPosition, _canvasSize);
    if (feature != null && feature != _feature) {
      setState(() => _feature = feature);
    }
  }

  Future<void> _startNewMakeup() async {
    if (_saving) return;
    if (_hasAny) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start a new makeup design?'),
          content: const Text(
            'This opens a fresh blank face template for a new design. Everything you already saved stays safe in My Gallery — no old makeup look is changed or removed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep this look'),
            ),
            FilledButton(
              key: const Key('confirm-new-makeup-button'),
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
      _applied.clear();
      _feature = MakeupFeature.lips;
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Fresh face ready ✨ Your old makeup designs are safe.'),
        ),
      );
  }

  Future<void> _save() async {
    if (_saving || _applied.isEmpty) return;
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      final artwork = await app.saveMakeup(
        makeup: {
          for (final entry in _applied.entries) entry.key.name: entry.value,
        },
      );
      if (!mounted) return;
      setState(() => _saving = false);

      // Friendly check-in right after the makeup look is saved.
      final entry = await showMakeupReflectionSheet(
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
        kindNoun: 'makeup look',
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
              'Could not save right now. Your look is still safe on the face.',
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
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return SaveShortcut(
      onSave: _save,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Makeup Studio'),
          actions: [
            IconButton(
              key: const Key('mood-tracker-button'),
              tooltip: 'Mood tracker',
              onPressed: () => showMoodTrackerSheet(
                context,
                activityId: 'makeup:studio',
                hobbyId: 'makeup',
                activityLabel: 'Makeup Studio session',
              ),
              icon: const Icon(Icons.mood_rounded),
            ),
            if (!wide)
              Builder(
                builder: (btnContext) => IconButton(
                  key: const Key('history-panel-button'),
                  tooltip: 'Old makeup looks',
                  onPressed: () => Scaffold.of(btnContext).openEndDrawer(),
                  icon: const Icon(Icons.collections_bookmark_outlined),
                ),
              ),
            IconButton(
              key: const Key('reset-look-button'),
              tooltip: 'Reset look',
              onPressed: _hasAny ? _resetLook : null,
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
                      kind: 'makeup',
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
            kind: 'makeup',
            wide: wide,
            onSelect: _openArtwork,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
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
                          'Pick a feature, then tap a colour — or tap the face to switch features.',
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
                  DailyDesignBanner(
                    design: widget.dailyDesign!,
                    onApply: () => _applyDailyDesign(),
                    applyLabel: 'Apply look',
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 470,
                          maxHeight: 470,
                        ),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1F4),
                              borderRadius: BorderRadius.circular(28),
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
                                _canvasSize = size;
                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    key: const Key('makeup-canvas'),
                                    behavior: HitTestBehavior.opaque,
                                    onTapDown: _handleFaceTap,
                                    child: CustomPaint(
                                      painter: MakeupFacePainter(
                                        lipstick: _applied[MakeupFeature.lips],
                                        eyeshadow:
                                            _applied[MakeupFeature.eyeshadow],
                                        blush: _applied[MakeupFeature.blush],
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
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (final feature in MakeupFeature.values) ...[
                          if (feature != MakeupFeature.values.first)
                            const SizedBox(width: 8),
                          Expanded(
                            child: _FeatureButton(
                              feature: feature,
                              selected: _feature == feature,
                              appliedColour: _applied[feature],
                              onTap: () => _selectFeature(feature),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox(
                          width: 62,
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
                            selected: _activeColor,
                            onSelected: _applyColor,
                            onCustom: _pickCustomColour,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Quick looks',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                for (final look in kMakeupLooks)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _LookPill(
                                      look: look,
                                      onTap: () => _applyLook(look),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          key: const Key('new-makeup-button'),
                          onPressed: _saving ? null : _startNewMakeup,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New makeup'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('makeup-save-button'),
                            onPressed: !_hasAny || _saving ? null : _save,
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
                              _saving ? 'Saving…' : 'Save look to My Gallery',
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

class _FeatureButton extends StatelessWidget {
  final MakeupFeature feature;
  final bool selected;
  final Color? appliedColour;
  final VoidCallback onTap;

  const _FeatureButton({
    required this.feature,
    required this.selected,
    required this.appliedColour,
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
        key: Key('feature-${feature.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(feature.emoji, style: const TextStyle(fontSize: 18)),
                  if (appliedColour != null) ...[
                    const SizedBox(width: 5),
                    Container(
                      key: Key('applied-${feature.name}'),
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: appliedColour,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                feature.label,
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

class _LookPill extends StatelessWidget {
  final MakeupLook look;
  final VoidCallback onTap;

  const _LookPill({required this.look, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('look-${look.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(look.emoji, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 5),
              Text(
                look.name,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
