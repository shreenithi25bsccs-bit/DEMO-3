import 'package:flutter/material.dart';

import '../models/mood_tracker.dart';
import '../state/app_scope.dart';

/// Opens the before/after mood tracker in a friendly bottom sheet.
Future<void> showMoodTrackerSheet(
  BuildContext context, {
  required String activityId,
  required String hobbyId,
  int? day,
  required String activityLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          key: const Key('mood-tracker-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ActivityMoodTrackerCard(
              activityId: activityId,
              hobbyId: hobbyId,
              day: day,
              activityLabel: activityLabel,
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('mood-tracker-done'),
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A simple before-and-after mood tracker with five friendly feelings:
/// Happy, Calm, Normal, Bored and Tired.
class ActivityMoodTrackerCard extends StatelessWidget {
  final String activityId;
  final String hobbyId;
  final int? day;
  final String activityLabel;
  final bool embedded;

  const ActivityMoodTrackerCard({
    super.key,
    required this.activityId,
    required this.hobbyId,
    this.day,
    required this.activityLabel,
    this.embedded = false,
  });

  Future<void> _pick(
    BuildContext context,
    MoodPhase phase,
    TrackerMood mood,
  ) async {
    final app = AppScope.of(context);
    await app.setTrackerMood(
      activityId: activityId,
      hobbyId: hobbyId,
      day: day,
      activityLabel: activityLabel,
      phase: phase,
      mood: mood,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = AppScope.of(context);
    final before = app.trackerMoodFor(activityId, MoodPhase.before);
    final after = app.trackerMoodFor(activityId, MoodPhase.after);

    final card = Container(
      key: const Key('mood-tracker-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: const Text('💛', style: TextStyle(fontSize: 17)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mood tracker',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      activityLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MoodRow(
            phase: MoodPhase.before,
            title: 'Before you start',
            prompt: 'How do you feel right now?',
            selected: before,
            onPick: (mood) => _pick(context, MoodPhase.before, mood),
          ),
          const Divider(height: 22),
          _MoodRow(
            phase: MoodPhase.after,
            title: 'After the activity',
            prompt: 'How do you feel now?',
            selected: after,
            onPick: (mood) => _pick(context, MoodPhase.after, mood),
          ),
          if (before != null && after != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Before ${before.emoji} ${before.label}  →  After ${after.emoji} ${after.label}',
                key: const Key('mood-tracker-summary'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (!embedded) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => showMoodTrackerSheet(
          context,
          activityId: activityId,
          hobbyId: hobbyId,
          day: day,
          activityLabel: activityLabel,
        ),
        child: card,
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  final MoodPhase phase;
  final String title;
  final String prompt;
  final TrackerMood? selected;
  final ValueChanged<TrackerMood> onPick;

  const _MoodRow({
    required this.phase,
    required this.title,
    required this.prompt,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          prompt,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mood in TrackerMood.values)
              ChoiceChip(
                key: Key('mood-${phase.name}-${mood.name}'),
                label: Text('${mood.emoji} ${mood.label}'),
                selected: selected == mood,
                onSelected: (_) => onPick(mood),
              ),
          ],
        ),
      ],
    );
  }
}
