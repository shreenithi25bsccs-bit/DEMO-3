import 'package:flutter/material.dart';

import '../models/daily_design.dart';
import '../state/app_scope.dart';

/// Full "today's new design" card shown on a challenge day.
class DailyDesignCard extends StatelessWidget {
  final DailyDesign design;
  final VoidCallback onTry;

  const DailyDesignCard({super.key, required this.design, required this.onTry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = design.palette.isNotEmpty
        ? design.palette.first
        : scheme.primary;

    return Container(
      key: Key('daily-design-card-${design.hobbyId}-${design.day}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: isDark ? 0.32 : 0.18),
            scheme.surfaceContainerLow,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: Text(design.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TODAY’S NEW ${_kindLabel(design.hobbyId)} DESIGN',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      design.title,
                      key: Key(
                        'daily-design-title-${design.hobbyId}-${design.day}',
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(design.description, style: theme.textTheme.bodyMedium),
          if (design.palette.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                for (final colour in design.palette)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: colour,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    design.hobbyId == 'makeup'
                        ? 'Try these look colours'
                        : 'Suggested colours',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('try-daily-design-button'),
              onPressed: onTry,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(
                design.hobbyId == 'drawing'
                    ? 'Start today’s drawing'
                    : design.hobbyId == 'mandala'
                    ? 'Open today’s mandala'
                    : 'Try today’s makeup look',
              ),
            ),
          ),
          const SizedBox(height: 8),
          const YesterdaySafeNote(),
        ],
      ),
    );
  }
}

/// Compact banner shown inside a studio when opened from a daily challenge.
class DailyDesignBanner extends StatelessWidget {
  final DailyDesign design;
  final VoidCallback? onApply;
  final String? applyLabel;

  const DailyDesignBanner({
    super.key,
    required this.design,
    this.onApply,
    this.applyLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const Key('daily-design-banner'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(design.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today’s design: ${design.title}',
                  key: const Key('daily-design-banner-title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  design.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          if (onApply != null) ...[
            const SizedBox(width: 6),
            TextButton(
              key: const Key('apply-daily-design-button'),
              onPressed: onApply,
              child: Text(applyLabel ?? 'Apply'),
            ),
          ],
        ],
      ),
    );
  }
}

String _kindLabel(String hobbyId) => switch (hobbyId) {
  'drawing' => 'DRAWING',
  'mandala' => 'MANDALA',
  'makeup' => 'MAKEUP',
  _ => 'ACTIVITY',
};

/// The small "Yesterday's art is safe" reminder shared by daily design tools.
class YesterdaySafeNote extends StatelessWidget {
  const YesterdaySafeNote({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final count = app.gallery.length;
    final theme = Theme.of(context);
    return Text(
      count == 0
          ? 'Every save adds a new artwork — nothing gets replaced.'
          : '$count saved artwork${count == 1 ? '' : 's'} kept safe — yesterday’s art stays in My Gallery.',
      key: const Key('yesterday-safe-note'),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
