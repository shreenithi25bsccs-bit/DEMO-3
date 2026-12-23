import 'package:flutter/material.dart';

import '../models/hobby.dart';
import '../state/app_scope.dart';
import '../widgets/hobby_quiz.dart';
import 'creator_studio_screen.dart';
import 'day_screen.dart';
import 'drawing_studio_screen.dart';
import 'makeup_studio_screen.dart';
import 'mandala_studio_screen.dart';

class HobbyDetailScreen extends StatelessWidget {
  final Hobby hobby;

  const HobbyDetailScreen({super.key, required this.hobby});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = AppScope.of(context);
    final done = app.doneCount(hobby);

    ChallengeDay? nextDay;
    for (final day in hobby.days) {
      if (!app.isDayDone(hobby.id, day.day)) {
        nextDay = day;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text('${hobby.emoji} ${hobby.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Header(hobby: hobby, done: done),
          if (_studioFor(hobby.id) != null) ...[
            const SizedBox(height: 14),
            _StudioButton(
              title: switch (hobby.id) {
                'drawing' => 'Open Drawing Studio',
                'mandala' => 'Open Mandala Studio',
                'makeup' => 'Open Makeup Studio',
                'dream_room' => 'Open Dream Room Studio',
                'garden' => 'Open Garden Studio',
                _ => 'Open Cute Pet Studio',
              },
              subtitle: switch (hobby.id) {
                'drawing' =>
                  'Draw freely with your mouse — save to My Gallery ✏️',
                'mandala' =>
                  'Pick a design, choose colours and click to fill 🖍️',
                'makeup' =>
                  'Try lipstick, eyeshadow and blush on a face template 💄',
                'dream_room' =>
                  'Pick a theme, add cosy decorations and save your room 🛋️',
                'garden' =>
                  'Choose flowers and decorations to grow a happy garden 🌻',
                _ => 'Create a cute pet with accessories and save it 🐶',
              },
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => _studioFor(hobby.id)!)),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: Key('hobby-quiz-button-${hobby.id}'),
              onPressed: () async {
                await openHobbyQuiz(context, hobby.id);
              },
              icon: const Icon(Icons.quiz_rounded),
              label: Text('Take the ${hobby.name} quiz'),
            ),
          ),
          const SizedBox(height: 26),
          _SectionTitle(
            icon: Icons.shopping_bag_outlined,
            title: 'Cheap starter list',
            subtitle: hobby.startNote,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < hobby.starterItems.length; i++)
                  _StarterRow(
                    hobby: hobby,
                    index: i,
                    item: hobby.starterItems[i],
                    checked: app.isItemChecked(hobby.id, i),
                    onTap: () => app.toggleItem(hobby.id, i),
                  ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.savings_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Full list ≈ ₹${hobby.starterTotal}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        'Start for ₹0 if you already own these',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _SectionTitle(
            icon: Icons.flag_rounded,
            title: '7-day beginner challenge',
            subtitle: 'One tiny step a day. 10–20 minutes is all you need.',
          ),
          const SizedBox(height: 10),
          ...hobby.days.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DayTile(
                hobby: hobby,
                day: day,
                done: app.isDayDone(hobby.id, day.day),
                isNext: nextDay?.day == day.day,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DayScreen(hobby: hobby, day: day),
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

class _Header extends StatelessWidget {
  final Hobby hobby;
  final int done;

  const _Header({required this.hobby, required this.done});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = hobby.color;
    final progress = done / hobby.days.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.28),
                  shape: BoxShape.circle,
                ),
                child: Text(hobby.emoji, style: const TextStyle(fontSize: 36)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hobby.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hobby.tagline,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(hobby.description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: hobby.vibes
                .map(
                  (vibe) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      vibe,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Your progress',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$done / ${hobby.days.length} days',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: tint,
              backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.7),
            ),
          ),
          if (done == hobby.days.length) ...[
            const SizedBox(height: 10),
            Text(
              'You finished all 7 days! 🎉',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Returns the interactive studio page for a hobby, if it has one.
Widget? _studioFor(String hobbyId) {
  switch (hobbyId) {
    case 'drawing':
      return const DrawingStudioScreen();
    case 'mandala':
      return const MandalaStudioScreen();
    case 'makeup':
      return const MakeupStudioScreen();
    case 'dream_room':
    case 'garden':
    case 'pet':
      return CreatorStudioScreen(kind: hobbyId);
    default:
      return null;
  }
}

class _StudioButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _StudioButton({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.primary,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onPrimary.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.brush_rounded,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimary.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: theme.colorScheme.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Icon(icon, size: 22, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StarterRow extends StatelessWidget {
  final Hobby hobby;
  final int index;
  final StarterItem item;
  final bool checked;
  final VoidCallback onTap;

  const _StarterRow({
    required this.hobby,
    required this.index,
    required this.item,
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: Key('starter-${hobby.id}-$index'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(
              checked
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: checked
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  decoration: checked ? TextDecoration.lineThrough : null,
                  color: checked
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item.costLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  final Hobby hobby;
  final ChallengeDay day;
  final bool done;
  final bool isNext;
  final VoidCallback onTap;

  const _DayTile({
    required this.hobby,
    required this.day,
    required this.done,
    required this.isNext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = hobby.color;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: Key('day-tile-${hobby.id}-${day.day}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isNext
                  ? tint
                  : scheme.outlineVariant.withValues(alpha: 0.5),
              width: isNext ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done
                      ? tint.withValues(alpha: 0.9)
                      : tint.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: done
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : Text(
                        '${day.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Day ${day.day} · ${day.minutes} min',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isNext)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Next up',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
