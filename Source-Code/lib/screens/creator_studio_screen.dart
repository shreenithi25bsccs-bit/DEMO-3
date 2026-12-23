import 'package:flutter/material.dart';

import '../data/creator_scenes.dart';
import '../models/daily_design.dart';
import '../state/app_scope.dart';
import '../widgets/activity_completed_dialog.dart';
import '../widgets/creator_scene_painter.dart';
import '../widgets/hobby_quiz.dart';
import '../widgets/save_shortcut.dart';
import 'gallery_screen.dart';

/// A friendly scene builder used by Dream Room Designer, Garden Creator and
/// Cute Pet Creator. Works nicely with touch on mobile and with a mouse on a
/// laptop thanks to the responsive preview + controls layout.
class CreatorStudioScreen extends StatefulWidget {
  final String kind;
  final DailyDesign? dailyDesign;

  const CreatorStudioScreen({super.key, required this.kind, this.dailyDesign});

  @override
  State<CreatorStudioScreen> createState() => _CreatorStudioScreenState();
}

class _CreatorStudioScreenState extends State<CreatorStudioScreen> {
  late CreatorKindData _data;
  final List<String> _selected = [];
  int _themeIndex = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _data = creatorDataFor(widget.kind);
    final design = widget.dailyDesign;
    if (design != null) {
      _themeIndex = (design.day - 1) % _data.themes.length;
      final starter = design.day % _data.stickers.length;
      _selected.add(_data.stickers[starter]);
      if (_data.stickers.length > 1) {
        _selected.add(_data.stickers[(starter + 1) % _data.stickers.length]);
      }
    }
  }

  CreatorThemePreset get _theme => _data.themes[_themeIndex];

  void _toggleSticker(String emoji) {
    setState(() {
      if (_selected.contains(emoji)) {
        _selected.remove(emoji);
      } else {
        _selected.add(emoji);
      }
    });
  }

  void _clear() {
    if (_selected.isEmpty) return;
    setState(() => _selected.clear());
  }

  Future<void> _save() async {
    if (_saving || _selected.isEmpty) return;
    final app = AppScope.of(context);
    final navigator = Navigator.of(context);
    final beforeEntries = app.entries.length;

    setState(() => _saving = true);
    try {
      final artwork = await app.saveCreatorArtwork(
        kind: widget.kind,
        scene: List<String>.from(_selected),
        themeName: _theme.name,
      );
      if (!mounted) return;
      setState(() => _saving = false);

      // Same friendly post-save quiz used by the other studios.
      await openHobbyQuiz(context, widget.kind);
      if (!mounted) return;

      final journalAdded = app.entries.length > beforeEntries;
      final seeGallery = await showActivityCompletedDialog(
        context,
        kindNoun: _data.noun,
        artworkTitle: artwork.title,
        journalAdded: journalAdded,
      );
      if (!mounted) return;
      if (seeGallery) {
        navigator.push(
          MaterialPageRoute(builder: (_) => const GalleryScreen()),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Could not save right now. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSave = _selected.isNotEmpty && !_saving;

    return SaveShortcut(
      onSave: _save,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_data.studioTitle),
          actions: [
            IconButton(
              key: const Key('creator-clear-button'),
              tooltip: 'Clear scene',
              onPressed: _selected.isEmpty ? null : _clear,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
            IconButton(
              key: const Key('creator-save-button'),
              tooltip: 'Save to My Gallery',
              onPressed: canSave ? _save : null,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final preview = _Preview(
                kind: widget.kind,
                theme: _theme,
                selected: _selected,
              );
              final controls = _buildControls(context, scheme, wide);
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 16, 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 620),
                            child: preview,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 380,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        border: Border(
                          left: BorderSide(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                        child: controls,
                      ),
                    ),
                  ],
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: preview,
                      ),
                    ),
                    const SizedBox(height: 16),
                    controls,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, ColorScheme scheme, bool wide) {
    final theme = Theme.of(context);
    return Column(
      key: Key('creator-controls-${widget.kind}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _data.hint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '1. Pick a background theme',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _data.themes.length; i++)
              ChoiceChip(
                key: Key('creator-theme-${widget.kind}-$i'),
                label: Text(_data.themes[i].name),
                selected: _themeIndex == i,
                onSelected: (_) => setState(() => _themeIndex = i),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          '2. Tap to add or remove',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < _data.stickers.length; i++)
              _StickerButton(
                key: Key('creator-sticker-${widget.kind}-$i'),
                emoji: _data.stickers[i],
                selected: _selected.contains(_data.stickers[i]),
                onTap: () => _toggleSticker(_data.stickers[i]),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          _selected.isEmpty
              ? 'Pick at least one item to bring your scene to life.'
              : '${_selected.length} item${_selected.length == 1 ? '' : 's'} in your scene',
          key: Key('creator-count-${widget.kind}'),
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          key: Key('creator-save-main-${widget.kind}'),
          onPressed: canSave ? _save : null,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_rounded),
          label: Text(_saving ? 'Saving…' : 'Save to My Gallery'),
        ),
        if (wide) ...[
          const SizedBox(height: 8),
          Text(
            'Tip: Ctrl + S also saves on a laptop.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  bool get canSave => _selected.isNotEmpty && !_saving;
}

class _StickerButton extends StatelessWidget {
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  const _StickerButton({
    super.key,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 28)),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final String kind;
  final CreatorThemePreset theme;
  final List<String> selected;

  const _Preview({
    required this.kind,
    required this.theme,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                key: Key('creator-canvas-$kind'),
                painter: _ScenePainter(
                  kind: kind,
                  items: selected,
                  themeName: theme.name,
                ),
              ),
            ),
            if (selected.isEmpty)
              Positioned.fill(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Your scene will appear here ✨',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final String kind;
  final List<String> items;
  final String themeName;

  const _ScenePainter({
    required this.kind,
    required this.items,
    required this.themeName,
  });

  @override
  void paint(Canvas canvas, Size size) {
    paintCreatorScene(canvas, size, kind, items, themeName);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.themeName != themeName ||
      oldDelegate.items.join(',') != items.join(',');
}
