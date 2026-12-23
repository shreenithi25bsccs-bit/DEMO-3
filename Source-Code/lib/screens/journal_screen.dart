import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../data/hobby_quizzes.dart';
import '../models/mood_entry.dart';
import '../models/mood_tracker.dart';
import '../state/app_scope.dart';

class JournalScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const JournalScreen({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppScope.of(context);
    final entries = app.entries;

    return SafeArea(
      child: entries.isEmpty && app.moodChecks.isEmpty
          ? _EmptyJournal(onExplore: onExplore)
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text(
                  'My Journal',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your mood check-ins, newest first.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                _FeelingSummary(),
                if (app.moodChecks.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('Mood tracker', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Before and after each activity, newest first.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _MoodTrackerHistory(checks: app.moodChecks),
                ],
                const SizedBox(height: 20),
                Text('Mood check-ins', style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                ...entries.map((entry) => _EntryTile(entry: entry)),
              ],
            ),
    );
  }
}

class _EmptyJournal extends StatelessWidget {
  final VoidCallback onExplore;

  const _EmptyJournal({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 48, 28, 28),
      children: [
        Text(
          'My Journal',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 48),
        const Center(child: Text('💛', style: TextStyle(fontSize: 64))),
        const SizedBox(height: 20),
        Text(
          'Nothing logged yet',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Finish a challenge day and tell us how it felt. We’ll keep track of what makes you feel good.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onExplore,
          icon: const Icon(Icons.palette_rounded),
          label: const Text('Explore hobbies'),
        ),
      ],
    );
  }
}

class _FeelingSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppScope.of(context);
    final feelGood = app.feelGoodHobby;
    final happyTotal = app.entries.where((e) => e.mood.isPositive).length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.tertiaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR FEEL-GOOD CHECK',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          if (feelGood != null) ...[
            Text(
              '${feelGood.emoji} ${feelGood.name} suits you!',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'You logged ${app.happyCountFor(feelGood.id)} happy moment${app.happyCountFor(feelGood.id) == 1 ? '' : 's'} with it. Keep going — or explore just for fun.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ] else ...[
            Text(
              'Keep exploring!',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Log a few more check-ins and we’ll show you which hobby makes you feel best.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              _StatPill(label: 'Check-ins', value: '${app.entries.length}'),
              const SizedBox(width: 10),
              _StatPill(label: 'Happy logs', value: '$happyTotal'),
              const SizedBox(width: 10),
              _StatPill(label: 'Days done', value: '${app.totalDaysDone}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoodTrackerHistory extends StatelessWidget {
  final List<MoodCheckIn> checks;

  const _MoodTrackerHistory({required this.checks});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final grouped = <String, Map<MoodPhase, TrackerMood>>{};
    final labels = <String, String>{};
    for (final check in checks) {
      final phases = grouped.putIfAbsent(
        check.activityId,
        () => <MoodPhase, TrackerMood>{},
      );
      phases.putIfAbsent(check.phase, () => check.mood);
      labels.putIfAbsent(check.activityId, () => check.activityLabel);
    }
    final activities = grouped.keys.take(5).toList();

    return Column(
      key: const Key('mood-tracker-history'),
      children: [
        for (final activityId in activities)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              key: Key('tracker-history-$activityId'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          labels[activityId] ?? 'Activity',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Before: ${_moodText(grouped[activityId]![MoodPhase.before])}  →  After: ${_moodText(grouped[activityId]![MoodPhase.after])}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static String _moodText(TrackerMood? mood) =>
      mood == null ? 'not logged yet' : '${mood.emoji} ${mood.label}';
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final MoodEntry entry;

  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final known = kHobbies.any((h) => h.id == entry.hobbyId);
    final quizInfo = hobbyQuizInfoById(entry.hobbyId);
    final hobbyName = known ? hobbyById(entry.hobbyId).name : quizInfo.name;
    final hobbyEmoji = known ? hobbyById(entry.hobbyId).emoji : quizInfo.emoji;
    final hobbyColor = known ? hobbyById(entry.hobbyId).color : quizInfo.color;
    final repeatLabel = switch (entry.wouldRepeat) {
      true => 'Would do it again 💛',
      false => 'Not for me',
      null => 'Maybe again',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hobbyColor.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Text(hobbyEmoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$hobbyName${entry.day != null ? ' · Day ${entry.day}' : ''}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(entry.createdAt),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${entry.mood.emoji} ${entry.mood.label}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        Text(
                          repeatLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (entry.note.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(entry.note, style: theme.textTheme.bodyMedium),
                    ],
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

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour24 = date.hour;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final ampm = hour24 >= 12 ? 'PM' : 'AM';
  return '${months[date.month - 1]} ${date.day} · $hour12:$minute $ampm';
}
