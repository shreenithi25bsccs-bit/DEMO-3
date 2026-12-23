import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../models/hobby.dart';
import '../state/app_scope.dart';
import 'creator_studio_screen.dart';
import 'drawing_studio_screen.dart';
import 'hobby_detail_screen.dart';
import 'makeup_studio_screen.dart';
import 'mandala_studio_screen.dart';

/// A friendly guided starting point for a teacher trying Hobby Hunt.
///
/// The Teacher profile has its own gallery, so trying the app never changes
/// anyone else's saved artwork.
class TeacherTryScreen extends StatelessWidget {
  const TeacherTryScreen({super.key});

  void _openHobby(BuildContext context, Hobby hobby) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: hobby)));
  }

  void _startActivity(BuildContext context, Hobby hobby) {
    final Widget studio = switch (hobby.id) {
      'drawing' => const DrawingStudioScreen(),
      'mandala' => const MandalaStudioScreen(),
      'makeup' => const MakeupStudioScreen(),
      _ => CreatorStudioScreen(kind: hobby.id),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => studio));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = AppScope.of(context);
    final profile = app.activeProfile;

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher can try')),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('teacher-try-screen'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Container(
              key: const Key('teacher-try-header'),
              padding: const EdgeInsets.all(20),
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
                  const Text('🧑‍🏫', style: TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text(
                    'Try Hobby Hunt as ${profile.name}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You have your own fresh gallery, separate from everyone else’s art. Try anything — nothing you make will change another person’s work.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              key: const Key('teacher-try-steps'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Four easy steps',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _TryStep(
                    number: '1',
                    text: 'Open a hobby below to see its challenge and studio.',
                  ),
                  const _TryStep(
                    number: '2',
                    text: 'Start a new activity — a blank studio opens just for you.',
                  ),
                  const _TryStep(
                    number: '3',
                    text: 'Create some artwork and tap Save to My Gallery.',
                  ),
                  const _TryStep(
                    number: '4',
                    text: 'Answer the friendly quiz and tap Save to finish.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pick a hobby to try',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap a hobby to open it, or jump straight into a new activity.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (final hobby in kHobbies)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TeacherHobbyCard(
                  hobby: hobby,
                  onOpenHobby: () => _openHobby(context, hobby),
                  onStartActivity: () => _startActivity(context, hobby),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TryStep extends StatelessWidget {
  final String number;
  final String text;

  const _TryStep({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text, style: theme.textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherHobbyCard extends StatelessWidget {
  final Hobby hobby;
  final VoidCallback onOpenHobby;
  final VoidCallback onStartActivity;

  const _TeacherHobbyCard({
    required this.hobby,
    required this.onOpenHobby,
    required this.onStartActivity,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = hobby.color;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: tint.withValues(alpha: 0.38)),
        gradient: LinearGradient(
          colors: [
            tint.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.2 : 0.12,
            ),
            scheme.surfaceContainerLow,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: Key('teacher-try-hobby-${hobby.id}'),
            onTap: onOpenHobby,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.24),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      hobby.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hobby.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${hobby.tagline} Tap to open the hobby.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: Key('teacher-try-start-${hobby.id}'),
              onPressed: onStartActivity,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Start a new activity'),
            ),
          ),
        ],
      ),
    );
  }
}
