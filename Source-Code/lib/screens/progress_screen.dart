import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../models/hobby.dart';
import '../models/mood_entry.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';

/// A simple per-hobby overview of saved artworks and quiz results for the
/// person currently using the app.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppScope.of(context);

    return SafeArea(
      child: ListView(
        key: const Key('progress-screen'),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            'My Progress',
            key: const Key('progress-title'),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'See your saved artworks and quiz results for each hobby.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _ProgressSummary(
            artworksSaved: app.gallery.length,
            quizResults: app.entries.length,
          ),
          const SizedBox(height: 20),
          for (final hobby in kHobbies)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _HobbyProgressCard(hobby: hobby, app: app),
            ),
        ],
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  final int artworksSaved;
  final int quizResults;

  const _ProgressSummary({
    required this.artworksSaved,
    required this.quizResults,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const Key('progress-summary'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR JOURNEY SO FAR',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _SummaryStat(
                key: const Key('progress-total-artworks'),
                emoji: '🎨',
                value: '$artworksSaved',
                label: 'Artworks',
              ),
              const SizedBox(width: 8),
              _SummaryStat(
                key: const Key('progress-total-quizzes'),
                emoji: '📝',
                value: '$quizResults',
                label: 'Quiz results',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;

  const _SummaryStat({
    super.key,
    required this.emoji,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.66),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onPrimaryContainer,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HobbyProgressCard extends StatelessWidget {
  final Hobby hobby;
  final AppState app;

  const _HobbyProgressCard({required this.hobby, required this.app});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final tint = hobby.color;

    final artworks = app.gallery
        .where((artwork) => artwork.kind == hobby.id)
        .toList();
    final quizResults = app.entries
        .where((entry) => entry.hobbyId == hobby.id)
        .toList();
    final latestArtwork = artworks.isEmpty ? null : artworks.first;
    final latestQuiz = quizResults.isEmpty ? null : quizResults.first;
    final isVibeMatch = app.quizHobbyId == hobby.id;

    return Container(
      key: Key('progress-card-${hobby.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tint.withValues(alpha: 0.38)),
        gradient: LinearGradient(
          colors: [
            tint.withValues(alpha: isDark ? 0.16 : 0.10),
            scheme.surfaceContainerLow,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                ),
                child: Text(hobby.emoji, style: const TextStyle(fontSize: 25)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hobby.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isVibeMatch)
                Container(
                  key: Key('progress-vibe-match-${hobby.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '🎯 Vibe match',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _ProgressSection(
            icon: Icons.photo_library_rounded,
            title: 'Saved artworks',
            countKey: Key('progress-artworks-${hobby.id}'),
            countText:
                '${artworks.length} artwork${artworks.length == 1 ? '' : 's'} saved',
            detailKey: Key('progress-artwork-latest-${hobby.id}'),
            detail: latestArtwork == null
                ? 'Nothing saved yet — create something in the studio and it stays in My Gallery.'
                : 'Latest: ${latestArtwork.title}',
            iconColor: tint,
          ),
          const SizedBox(height: 12),
          _ProgressSection(
            icon: Icons.quiz_rounded,
            title: 'Quiz results',
            countKey: Key('progress-quiz-count-${hobby.id}'),
            countText:
                '${quizResults.length} result${quizResults.length == 1 ? '' : 's'} saved',
            detailKey: Key('progress-quiz-latest-${hobby.id}'),
            detail: latestQuiz == null
                ? 'No quiz results yet — finish a saved artwork and answer the friendly quiz.'
                : 'Latest: ${latestQuiz.mood.emoji} ${latestQuiz.mood.label} · ${_repeatLabel(latestQuiz.wouldRepeat)}${latestQuiz.note.isEmpty ? '' : '\n${latestQuiz.note}'}',
            iconColor: tint,
          ),
        ],
      ),
    );
  }

  static String _repeatLabel(bool? wouldRepeat) => switch (wouldRepeat) {
    true => 'Would do it again 💛',
    false => 'Not for me',
    null => 'Maybe again',
  };
}

class _ProgressSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Key countKey;
  final String countText;
  final Key detailKey;
  final String detail;
  final Color iconColor;

  const _ProgressSection({
    required this.icon,
    required this.title,
    required this.countKey,
    required this.countText,
    required this.detailKey,
    required this.detail,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      countText,
                      key: countKey,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  key: detailKey,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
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
