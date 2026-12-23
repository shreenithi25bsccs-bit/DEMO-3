import 'package:flutter/material.dart';

import '../data/daily_designs.dart';
import '../models/daily_design.dart';
import '../models/hobby.dart';
import '../models/mood_entry.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/daily_design_card.dart';
import '../widgets/mood_log_sheet.dart';
import '../widgets/mood_tracker_card.dart';
import 'creator_studio_screen.dart';
import 'drawing_studio_screen.dart';
import 'makeup_studio_screen.dart';
import 'mandala_studio_screen.dart';

class DayScreen extends StatelessWidget {
  final Hobby hobby;
  final ChallengeDay day;

  const DayScreen({super.key, required this.hobby, required this.day});

  Future<void> _markDoneAndLog(BuildContext context, AppState app) async {
    await app.setDayDone(hobby.id, day.day, true);
    if (!context.mounted) return;
    await _logMood(context, app);
  }

  void _openDailyDesign(BuildContext context, DailyDesign design) {
    final Widget studio = switch (design.hobbyId) {
      'mandala' => MandalaStudioScreen(dailyDesign: design),
      'makeup' => MakeupStudioScreen(dailyDesign: design),
      'dream_room' ||
      'garden' ||
      'pet' => CreatorStudioScreen(kind: design.hobbyId, dailyDesign: design),
      _ => DrawingStudioScreen(dailyDesign: design),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => studio));
  }

  Future<void> _logMood(BuildContext context, AppState app) async {
    final entry = await showMoodLogSheet(context, hobby: hobby, day: day.day);
    if (entry == null) return;
    await app.addEntry(entry);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Saved to your journal ${entry.mood.emoji} ${entry.mood.label}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = AppScope.of(context);
    final isDone = app.isDayDone(hobby.id, day.day);
    final lastEntry = app.lastEntryFor(hobby.id);
    final isDark = theme.brightness == Brightness.dark;
    final tint = hobby.color;
    final dailyDesign = dailyDesignFor(hobby.id, day.day);

    return Scaffold(
      appBar: AppBar(title: Text('Day ${day.day} · ${hobby.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                colors: [
                  tint.withValues(alpha: isDark ? 0.32 : 0.24),
                  tint.withValues(alpha: isDark ? 0.10 : 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: tint.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(hobby.emoji, style: const TextStyle(fontSize: 40)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule_rounded, size: 15),
                          const SizedBox(width: 4),
                          Text(
                            '${day.minutes} min',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'DAY ${day.day} OF 7',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  day.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (dailyDesign != null) ...[
            const SizedBox(height: 16),
            DailyDesignCard(
              design: dailyDesign,
              onTry: () => _openDailyDesign(context, dailyDesign),
            ),
          ],
          const SizedBox(height: 16),
          ActivityMoodTrackerCard(
            activityId: '${hobby.id}:day:${day.day}',
            hobbyId: hobby.id,
            day: day.day,
            activityLabel: 'Day ${day.day} · ${day.title}',
          ),
          const SizedBox(height: 22),
          Text('What to do', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          for (var i = 0; i < day.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.24),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          day.steps[i],
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    day.tip,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (!isDone) ...[
            FilledButton.icon(
              key: const Key('day-done-button'),
              onPressed: () => _markDoneAndLog(context, app),
              icon: const Icon(Icons.check_rounded),
              label: const Text('I did it! How did it feel?'),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'No rush — a tiny try still counts.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Done! 🎉',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastEntry == null
                        ? 'Day ${day.day} is checked off. Want to log how it felt?'
                        : 'Latest check-in: ${lastEntry.mood.emoji} ${lastEntry.mood.label}${lastEntry.day != null ? ' · Day ${lastEntry.day}' : ''}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _logMood(context, app),
              icon: const Icon(Icons.favorite_outline_rounded),
              label: Text(
                lastEntry == null
                    ? 'Log how it felt'
                    : 'Update my mood check-in',
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => app.setDayDone(hobby.id, day.day, false),
              child: const Text('Mark as not done'),
            ),
          ],
        ],
      ),
    );
  }
}
