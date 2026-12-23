import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../data/hobby_quizzes.dart';
import '../data/quiz.dart';
import '../models/quiz.dart';
import '../state/app_scope.dart';
import '../widgets/hobby_quiz.dart';
import 'hobby_detail_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _vibeActive = false;
  int _index = 0;
  final List<int> _answers = [];
  int? _selected;
  String? _resultId;

  void _resetVibe() {
    _index = 0;
    _answers.clear();
    _selected = null;
    _resultId = null;
  }

  void _startVibe() {
    setState(() {
      _vibeActive = true;
      _resetVibe();
    });
  }

  void _backToHub() {
    setState(() {
      _vibeActive = false;
      _resetVibe();
    });
  }

  Future<void> _openHobbyQuiz(String hobbyId) async {
    await openHobbyQuiz(context, hobbyId);
  }

  void _next() {
    final selected = _selected;
    if (selected == null) return;
    if (_index == kQuizQuestions.length - 1) {
      _answers.add(selected);
      _finish();
    } else {
      setState(() {
        _answers.add(selected);
        _index += 1;
        _selected = null;
      });
    }
  }

  void _goBack() {
    if (_index == 0) return;
    setState(() {
      _index -= 1;
      _selected = _answers.removeLast();
    });
  }

  void _finish() {
    final picks = <String>[];
    for (var i = 0; i < kQuizQuestions.length; i++) {
      picks.add(kQuizQuestions[i].options[_answers[i]].hobbyId);
    }
    final scores = <String, int>{};
    for (final pick in picks) {
      scores[pick] = (scores[pick] ?? 0) + 1;
    }
    // Highest score wins; ties go to the hobby picked first.
    var winner = picks.first;
    var best = 0;
    for (final pick in picks) {
      final score = scores[pick] ?? 0;
      if (score > best) {
        best = score;
        winner = pick;
      }
    }
    AppScope.of(context).setQuizHobbyId(winner);
    setState(() => _resultId = winner);
  }

  void _restart() {
    setState(() {
      _index = 0;
      _answers.clear();
      _selected = null;
      _resultId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_vibeActive) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: SafeArea(
          top: false,
          child: _QuizHub(onTakeHobby: _openHobbyQuiz, onStartVibe: _startVibe),
        ),
      );
    }

    final isResult = _resultId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vibe Quiz'),
        leading: !isResult && _index > 0
            ? IconButton(
                tooltip: 'Previous question',
                onPressed: _goBack,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : !isResult
            ? IconButton(
                tooltip: 'All quizzes',
                onPressed: _backToHub,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: isResult
            ? _ResultView(hobbyId: _resultId!, onRestart: _restart)
            : _QuestionView(
                index: _index,
                selected: _selected,
                onSelect: (i) => setState(() => _selected = i),
                onNext: _next,
              ),
      ),
    );
  }
}

class _QuizHub extends StatelessWidget {
  final Future<void> Function(String hobbyId) onTakeHobby;
  final VoidCallback onStartVibe;

  const _QuizHub({required this.onTakeHobby, required this.onStartVibe});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      key: const Key('quiz-hub'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'Pick a quiz',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Take the quick quiz for the hobby you tried, or answer the Vibe Quiz if you are not sure what to try.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'NEW CREATOR QUIZZES',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        ...kHobbyQuizInfos
            .where(
              (quiz) =>
                  quiz.id == 'dream_room' ||
                  quiz.id == 'garden' ||
                  quiz.id == 'pet',
            )
            .map(
              (quiz) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _QuizPickCard(
                  key: Key('quiz-pick-${quiz.id}'),
                  emoji: quiz.emoji,
                  title: '${quiz.name} Quiz',
                  subtitle: switch (quiz.id) {
                    'dream_room' => 'Favourite designer, colour, decorations and your experience.',
                    'garden' => 'Favourite colours, decorations, plants and your experience.',
                    _ =>
                      'Favourite pet, colour, decorations and your experience.',
                  },
                  tint: quiz.color,
                  onTap: () => onTakeHobby(quiz.id),
                ),
              ),
            ),
        const SizedBox(height: 10),
        Text(
          'DRAWING, MANDALA ART & MAKEUP ARTIST',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        ...kHobbyQuizInfos
            .where(
              (quiz) =>
                  quiz.id == 'drawing' ||
                  quiz.id == 'mandala' ||
                  quiz.id == 'makeup',
            )
            .map(
              (quiz) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _QuizPickCard(
                  key: Key('quiz-pick-${quiz.id}'),
                  emoji: quiz.emoji,
                  title: '${quiz.name} Quiz',
                  subtitle: switch (quiz.id) {
                    'drawing' => 'How did drawing feel? Did you enjoy it?',
                    'mandala' =>
                      'Colours, relaxation and how much you enjoyed it.',
                    _ => 'Did you enjoy the look? Was it easy?',
                  },
                  tint: quiz.color,
                  onTap: () => onTakeHobby(quiz.id),
                ),
              ),
            ),
        const SizedBox(height: 6),
        _QuizPickCard(
          key: const Key('quiz-pick-vibe'),
          emoji: '🎯',
          title: 'Vibe Quiz',
          subtitle: 'Not sure what to try? 3 tiny questions and we will suggest a hobby.',
          tint: scheme.primary,
          onTap: onStartVibe,
        ),
      ],
    );
  }
}

class _QuizPickCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  const _QuizPickCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: tint.withValues(alpha: 0.4)),
            gradient: LinearGradient(
              colors: [
                tint.withValues(alpha: isDark ? 0.22 : 0.14),
                scheme.surfaceContainerLow,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  final int index;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;

  const _QuestionView({
    required this.index,
    required this.selected,
    required this.onSelect,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = kQuizQuestions[index];
    final isLast = index == kQuizQuestions.length - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (index + 1) / kQuizQuestions.length,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Question ${index + 1} of ${kQuizQuestions.length}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            question.question,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              itemCount: question.options.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final option = question.options[i];
                return _OptionTile(
                  key: Key('quiz-option-$i'),
                  option: option,
                  selected: selected == i,
                  onTap: () => onSelect(i),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('quiz-next'),
            onPressed: selected == null ? null : onNext,
            icon: Icon(
              isLast ? Icons.auto_awesome_rounded : Icons.arrow_forward_rounded,
            ),
            label: Text(isLast ? 'See my hobby match' : 'Next'),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final QuizOption option;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(option.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final String hobbyId;
  final VoidCallback onRestart;

  const _ResultView({required this.hobbyId, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hobby = hobbyById(hobbyId);
    final isDark = theme.brightness == Brightness.dark;
    final tint = hobby.color;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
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
            children: [
              Text(
                'YOUR HOBBY MATCH',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.28),
                  shape: BoxShape.circle,
                ),
                child: Text(hobby.emoji, style: const TextStyle(fontSize: 50)),
              ),
              const SizedBox(height: 14),
              Text(
                hobby.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hobby.tagline,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(hobby.description, style: theme.textTheme.bodyLarge),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const Key('quiz-start-hobby'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: hobby)),
          ),
          icon: const Icon(Icons.rocket_launch_rounded),
          label: Text('Start ${hobby.name}'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onRestart,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retake the quiz'),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'Not feeling it? You can try any hobby, anytime.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
