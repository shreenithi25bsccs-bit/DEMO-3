import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../state/app_scope.dart';
import '../theme/draw_colors.dart';
import '../utils/formatters.dart';
import 'artwork_view.dart';

/// Docks [StudioHistoryPanel] beside the studio [child] on wide screens.
/// On narrow screens the studio shows the panel in its end drawer instead.
class StudioHistoryLayout extends StatelessWidget {
  final String kind;
  final bool wide;
  final ValueChanged<SavedArtwork> onSelect;
  final Widget child;

  const StudioHistoryLayout({
    super.key,
    required this.kind,
    required this.wide,
    required this.onSelect,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!wide) return child;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: child),
        Container(
          width: 272,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: StudioHistoryPanel(kind: kind, onSelect: onSelect),
        ),
      ],
    );
  }
}

/// A side panel that shows previously saved artworks of one studio kind,
/// while the user keeps creating something new.
class StudioHistoryPanel extends StatelessWidget {
  /// 'drawing', 'mandala' or 'makeup'.
  final String kind;
  final ValueChanged<SavedArtwork> onSelect;
  final VoidCallback? onClose;

  const StudioHistoryPanel({
    super.key,
    required this.kind,
    required this.onSelect,
    this.onClose,
  });

  String get _title => switch (kind) {
    'mandala' => 'Old mandalas',
    'makeup' => 'Old makeup looks',
    _ => 'Old drawings',
  };

  String get _noun => switch (kind) {
    'mandala' => 'mandala',
    'makeup' => 'makeup look',
    _ => 'drawing',
  };

  IconData get _icon => switch (kind) {
    'mandala' => Icons.auto_awesome_rounded,
    'makeup' => Icons.face_retouching_natural_rounded,
    _ => Icons.brush_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = AppScope.of(context);
    final previous = app.gallery
        .where((artwork) => artwork.kind == kind)
        .toList();

    return Container(
      key: Key('history-panel-$kind'),
      color: scheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _icon,
                    size: 19,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${app.activeProfile.name} · ${previous.length} saved · tap to peek',
                        key: Key('history-panel-profile-$kind'),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onClose != null)
                  IconButton(
                    tooltip: 'Close old artwork panel',
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          Expanded(
            child: previous.isEmpty
                ? _EmptyHistory(noun: _noun)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                    itemCount: previous.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final artwork = previous[index];
                      return _HistoryTile(
                        artwork: artwork,
                        onTap: () => onSelect(artwork),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  final String noun;

  const _EmptyHistory({required this.noun});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      children: [
        Icon(
          Icons.history_rounded,
          size: 40,
          color: scheme.primary.withValues(alpha: 0.7),
        ),
        const SizedBox(height: 10),
        Text(
          'Nothing saved yet',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Save your first $noun and it will sit here beside you while you make something new.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final SavedArtwork artwork;
  final VoidCallback onTap;

  const _HistoryTile({required this.artwork, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('history-item-${artwork.id}'),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: kPaperColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.06),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: artwork.aspectRatio,
                    child: CustomPaint(
                      painter: ArtworkPainter(artwork),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      artwork.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      formatSavedDate(artwork.createdAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.visibility_rounded,
                          size: 12,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Tap to view',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
