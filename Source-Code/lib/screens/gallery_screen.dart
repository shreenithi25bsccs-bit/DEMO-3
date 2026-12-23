import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../state/app_scope.dart';
import '../theme/draw_colors.dart';
import '../utils/artwork_exporter.dart';
import '../utils/formatters.dart';
import '../widgets/artwork_view.dart';
import 'creator_studio_screen.dart';
import 'drawing_studio_screen.dart';
import 'makeup_studio_screen.dart';
import 'mandala_studio_screen.dart';

String _nounFor(String kind) => switch (kind) {
  'mandala' => 'mandala',
  'makeup' => 'makeup look',
  'dream_room' => 'dream room',
  'garden' => 'garden',
  'pet' => 'cute pet',
  _ => 'drawing',
};

String _kindLabel(String kind) => switch (kind) {
  'mandala' => 'Mandala',
  'makeup' => 'Makeup',
  'dream_room' => 'Dream Room',
  'garden' => 'Garden',
  'pet' => 'Cute Pet',
  _ => 'Drawing',
};

String _kindPlural(String kind) => switch (kind) {
  'mandala' => 'mandalas',
  'makeup' => 'makeup looks',
  'dream_room' => 'dream rooms',
  'garden' => 'gardens',
  'pet' => 'cute pets',
  _ => 'drawings',
};

IconData _kindIcon(String kind) => switch (kind) {
  'mandala' => Icons.auto_awesome_rounded,
  'makeup' => Icons.face_retouching_natural_rounded,
  'dream_room' => Icons.weekend_rounded,
  'garden' => Icons.local_florist_rounded,
  'pet' => Icons.pets_rounded,
  _ => Icons.brush_rounded,
};

/// My Gallery — every saved drawing, mandala and makeup look lives here,
/// forever append-only.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _filter = 'all';

  bool _matches(SavedArtwork artwork) =>
      _filter == 'all' || artwork.kind == _filter;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final artworks = app.gallery;
    final profileName = app.activeProfile.name;

    if (artworks.isEmpty) {
      return _EmptyGallery(profileName: profileName);
    }

    final visible = artworks.where(_matches).toList();
    final drawings = artworks.where((a) => a.kind == 'drawing').length;
    final mandalas = artworks.where((a) => a.kind == 'mandala').length;
    final makeup = artworks.where((a) => a.kind == 'makeup').length;
    final dreamRooms = artworks.where((a) => a.kind == 'dream_room').length;
    final gardens = artworks.where((a) => a.kind == 'garden').length;
    final pets = artworks.where((a) => a.kind == 'pet').length;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            sliver: SliverToBoxAdapter(
              child: _GalleryHeader(
                profileName: profileName,
                total: artworks.length,
                drawings: drawings,
                mandalas: mandalas,
                makeup: makeup,
                dreamRooms: dreamRooms,
                gardens: gardens,
                pets: pets,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 0, 14),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(right: 20),
                  children: [
                    _FilterPill(
                      filterKey: 'all',
                      label: 'All',
                      icon: Icons.grid_view_rounded,
                      count: artworks.length,
                      selected: _filter == 'all',
                      onTap: () => setState(() => _filter = 'all'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      filterKey: 'drawing',
                      label: 'Drawings',
                      icon: Icons.brush_rounded,
                      count: drawings,
                      selected: _filter == 'drawing',
                      onTap: () => setState(() => _filter = 'drawing'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      filterKey: 'mandala',
                      label: 'Mandalas',
                      icon: Icons.auto_awesome_rounded,
                      count: mandalas,
                      selected: _filter == 'mandala',
                      onTap: () => setState(() => _filter = 'mandala'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      filterKey: 'makeup',
                      label: 'Makeup',
                      icon: Icons.face_retouching_natural_rounded,
                      count: makeup,
                      selected: _filter == 'makeup',
                      onTap: () => setState(() => _filter = 'makeup'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      filterKey: 'dream_room',
                      label: 'Dream Room',
                      icon: Icons.weekend_rounded,
                      count: dreamRooms,
                      selected: _filter == 'dream_room',
                      onTap: () => setState(() => _filter = 'dream_room'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      filterKey: 'garden',
                      label: 'Garden',
                      icon: Icons.local_florist_rounded,
                      count: gardens,
                      selected: _filter == 'garden',
                      onTap: () => setState(() => _filter = 'garden'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      filterKey: 'pet',
                      label: 'Cute Pet',
                      icon: Icons.pets_rounded,
                      count: pets,
                      selected: _filter == 'pet',
                      onTap: () => setState(() => _filter = 'pet'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (visible.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              sliver: SliverToBoxAdapter(
                child: _EmptyFilter(
                  kind: _filter,
                  onShowAll: () => setState(() => _filter = 'all'),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.74,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _ArtworkTile(artwork: visible[index]),
                  childCount: visible.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GalleryHeader extends StatelessWidget {
  final String profileName;
  final int total;
  final int drawings;
  final int mandalas;
  final int makeup;
  final int dreamRooms;
  final int gardens;
  final int pets;

  const _GalleryHeader({
    required this.profileName,
    required this.total,
    required this.drawings,
    required this.mandalas,
    required this.makeup,
    required this.dreamRooms,
    required this.gardens,
    required this.pets,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onHero = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer,
            Color.lerp(
              scheme.primaryContainer,
              scheme.tertiaryContainer,
              0.65,
            )!,
            scheme.tertiaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.collections_bookmark_rounded, color: onHero),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Gallery',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: onHero,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your happy little collection of creations — kept safe forever.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: onHero.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CountChip(
                key: const Key('gallery-profile-name'),
                icon: Icons.person_rounded,
                label: '$profileName’s artworks',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.photo_library_rounded,
                label: '$total saved',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.brush_rounded,
                label: '$drawings drawings',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.auto_awesome_rounded,
                label: '$mandalas mandalas',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.face_retouching_natural_rounded,
                label: '$makeup makeup',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.weekend_rounded,
                label: '$dreamRooms dream rooms',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.local_florist_rounded,
                label: '$gardens gardens',
                color: onHero,
              ),
              _CountChip(
                icon: Icons.pets_rounded,
                label: '$pets cute pets',
                color: onHero,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _CountChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String filterKey;
  final String label;
  final IconData icon;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.filterKey,
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: Key('gallery-filter-$filterKey'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.onPrimary.withValues(alpha: 0.22)
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFilter extends StatelessWidget {
  final String kind;
  final VoidCallback onShowAll;

  const _EmptyFilter({required this.kind, required this.onShowAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = _kindPlural(kind);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(_kindIcon(kind), size: 40, color: scheme.primary),
          const SizedBox(height: 10),
          Text(
            'No $label yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Save your first one and it will appear right here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: onShowAll,
            icon: const Icon(Icons.grid_view_rounded),
            label: const Text('Show all artwork'),
          ),
        ],
      ),
    );
  }
}

class _EmptyGallery extends StatelessWidget {
  final String profileName;

  const _EmptyGallery({required this.profileName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: [scheme.primaryContainer, scheme.tertiaryContainer],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                const Text('🖼️', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 10),
                Text(
                  'My Gallery',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  key: const Key('gallery-profile-name'),
                  child: Text(
                    '$profileName’s gallery is waiting',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Save a drawing, mandala, makeup look, dream room, garden or cute pet from any studio and it will live here safely for $profileName — with its own little picture and saved date. Every save is a new artwork, and other profiles never see or change it.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DrawingStudioScreen()),
            ),
            icon: const Icon(Icons.brush_rounded),
            label: const Text('Open Drawing Studio'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MandalaStudioScreen()),
            ),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Open Mandala Studio'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MakeupStudioScreen()),
            ),
            icon: const Icon(Icons.face_retouching_natural_rounded),
            label: const Text('Open Makeup Studio'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreatorStudioScreen(kind: 'dream_room'),
              ),
            ),
            icon: const Icon(Icons.weekend_rounded),
            label: const Text('Open Dream Room Studio'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreatorStudioScreen(kind: 'garden'),
              ),
            ),
            icon: const Icon(Icons.local_florist_rounded),
            label: const Text('Open Garden Studio'),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreatorStudioScreen(kind: 'pet'),
              ),
            ),
            icon: const Icon(Icons.pets_rounded),
            label: const Text('Open Cute Pet Studio'),
          ),
        ],
      ),
    );
  }
}

class _ArtworkTile extends StatelessWidget {
  final SavedArtwork artwork;

  const _ArtworkTile({required this.artwork});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('gallery-tile-${artwork.id}'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ArtworkDetailScreen(artwork: artwork),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: kPaperColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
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
                    ),
                    Positioned(
                      top: 7,
                      left: 7,
                      child: _KindBadge(kind: artwork.kind),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                artwork.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Icon(
                    Icons.event_rounded,
                    size: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      formatSavedDate(artwork.createdAt),
                      key: Key('gallery-date-${artwork.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KindBadge extends StatelessWidget {
  final String kind;

  const _KindBadge({required this.kind});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = switch (kind) {
      'mandala' => scheme.tertiaryContainer,
      'makeup' => scheme.secondaryContainer,
      'dream_room' => const Color(0xFFB2DFDB),
      'garden' => const Color(0xFFC8E6C9),
      'pet' => const Color(0xFFFFE0B2),
      _ => scheme.primaryContainer,
    };
    final fg = switch (kind) {
      'mandala' => scheme.onTertiaryContainer,
      'makeup' => scheme.onSecondaryContainer,
      'dream_room' => const Color(0xFF004D40),
      'garden' => const Color(0xFF1B5E20),
      'pet' => const Color(0xFFE65100),
      _ => scheme.onPrimaryContainer,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_kindIcon(kind), size: 12, color: fg),
          const SizedBox(width: 3),
          Text(
            _kindLabel(kind),
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full view of one saved artwork.
class ArtworkDetailScreen extends StatefulWidget {
  final SavedArtwork artwork;

  const ArtworkDetailScreen({super.key, required this.artwork});

  @override
  State<ArtworkDetailScreen> createState() => _ArtworkDetailScreenState();
}

class _ArtworkDetailScreenState extends State<ArtworkDetailScreen> {
  bool _downloading = false;

  SavedArtwork get artwork => widget.artwork;

  Future<void> _confirmDelete(BuildContext context) async {
    final app = AppScope.of(context);
    final noun = _nounFor(artwork.kind);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete this $noun?'),
        content: Text(
          '“${artwork.title}” will be removed from your gallery permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await app.deleteArtwork(artwork.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _download() async {
    if (_downloading) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloading = true);
    try {
      final download = await downloadArtworkImage(artwork);
      if (!mounted) return;
      setState(() => _downloading = false);
      final message = download.savedInBrowser
          ? 'Downloaded “${download.fileName}” ✨ Check your Downloads folder.'
          : 'Downloaded “${download.fileName}” ✨ Saved to ${download.location}';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _downloading = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Could not download right now. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final noun = _nounFor(artwork.kind);
    final profileName = AppScope.of(context).activeProfile.name;
    return Scaffold(
      appBar: AppBar(
        title: Text(artwork.title),
        actions: [
          IconButton(
            key: const Key('download-artwork-icon-button'),
            tooltip: 'Download image',
            onPressed: _downloading ? null : _download,
            icon: const Icon(Icons.download_rounded),
          ),
          IconButton(
            tooltip: 'Delete $noun',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: AspectRatio(
                aspectRatio: artwork.aspectRatio,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDF8),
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
                  child: CustomPaint(
                    painter: ArtworkPainter(artwork),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(artwork.title, style: theme.textTheme.titleLarge),
              ),
              _KindBadge(kind: artwork.kind),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.event_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                'Saved ${formatSavedDate(artwork.createdAt)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const Key('download-artwork-button'),
            onPressed: _downloading ? null : _download,
            icon: _downloading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
            label: Text(
              _downloading ? 'Preparing image…' : 'Download image (PNG)',
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_rounded,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This $noun is kept safely in My Gallery for $profileName. Saving a new artwork always adds a new one — it never replaces this one, and other profiles never see or change it.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
