import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../models/hobby.dart';
import '../state/app_scope.dart';
import '../widgets/hobby_card.dart';
import 'hobby_detail_screen.dart';
import 'quiz_screen.dart';
import 'teacher_try_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppScope.of(context);
    final quizHobby = app.quizHobbyId == null
        ? null
        : hobbyById(app.quizHobbyId!);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOBBY HUNT',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hi there! 👋',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: app.darkMode
                    ? 'Switch to light mode'
                    : 'Switch to dark mode',
                onPressed: app.toggleTheme,
                icon: Icon(
                  app.darkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Feeling bored or stuck? Pick a hobby and try something tiny today.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          const _TeacherTryCard(),
          const SizedBox(height: 14),
          _QuizBanner(
            quizHobby: quizHobby,
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const QuizScreen())),
          ),
          const SizedBox(height: 24),
          Text('Pick a hobby', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Six friendly hobbies — take your pick. No pressure, no perfect.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ...kHobbies.map(
            (hobby) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: HobbyCard(
                hobby: hobby,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HobbyDetailScreen(hobby: hobby),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherTryCard extends StatelessWidget {
  const _TeacherTryCard();

  Future<void> _openTeacherTry(BuildContext context) async {
    final app = AppScope.of(context);
    final navigator = Navigator.of(context);
    await app.startTeacherTry();
    if (!navigator.mounted) return;
    navigator.push(MaterialPageRoute(builder: (_) => const TeacherTryScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const Key('teacher-try-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: const Text('🧑‍🏫', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Teacher can try',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'A guided try with its own fresh gallery — your art stays safe.',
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
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              key: const Key('teacher-try-button'),
              onPressed: () => _openTeacherTry(context),
              icon: const Icon(Icons.school_rounded),
              label: const Text('Let my teacher try'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizBanner extends StatelessWidget {
  final Hobby? quizHobby;
  final VoidCallback onTap;

  const _QuizBanner({required this.quizHobby, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = quizHobby == null
        ? 'Not sure what to try?'
        : 'Your quiz pick: ${quizHobby!.emoji} ${quizHobby!.name}';
    final subtitle = quizHobby == null
        ? 'Take the 30-second vibe quiz and we’ll match you with a hobby.'
        : 'Tap to see your match again or retake the quiz.';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              colors: [scheme.primaryContainer, scheme.tertiaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: const Text('🎯', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.35,
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                color: scheme.onPrimaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
