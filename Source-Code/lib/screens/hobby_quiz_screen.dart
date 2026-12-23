import 'package:flutter/material.dart';

import '../data/hobby_quizzes.dart';
import '../models/mood_entry.dart';
import '../state/app_scope.dart';

/// A full quiz page for one hobby with several friendly questions.
///
/// When the last question is answered, the result is saved to the Journal so
/// it also shows up on the Progress page for that hobby.
class HobbyQuizScreen extends StatefulWidget {
  final String hobbyId;

  const HobbyQuizScreen({super.key, required this.hobbyId});

  @override
  State<HobbyQuizScreen> createState() => _HobbyQuizScreenState();
}

class _HobbyQuizScreenState extends State<HobbyQuizScreen> {
  int _index = 0;
  final List<int> _answers = [];
  int? _selected;
  bool _finished = false;

  List<HobbyQuizQuestion> get _questions =>
      hobbyQuizQuestionsFor(widget.hobbyId);

  void _next() {
    final selected = _selected;
    if (selected == null) return;
    if (_index == _questions.length - 1) {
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

  Mood _moodFromFirstAnswer(int index) {
    final moods = widget.hobbyId == 'mandala'
        ? const [Mood.calm, Mood.proud, Mood.playful, Mood.meh]
        : const [Mood.proud, Mood.calm, Mood.playful, Mood.meh];
    return moods[index.clamp(0, moods.length - 1)];
  }

  bool? _repeatFromLastAnswer(int index) {
    if (index == 0) return true;
    if (index == 3) return false;
    return null;
  }

  Future<void> _finish() async {
    final app = AppScope.of(context);
    final info = hobbyQuizInfoById(widget.hobbyId);
    final selectedAnswers = [
      for (var i = 0; i < _questions.length; i++)
        _questions[i].options[_answers[i]],
    ];
    final entry = MoodEntry(
      hobbyId: widget.hobbyId,
      mood: _moodFromFirstAnswer(_answers.first),
      wouldRepeat: _repeatFromLastAnswer(_answers.last),
      note:
          '${info.name} Quiz · ${_questions.length} questions answered\nAnswers: ${selectedAnswers.join(' · ')}',
      answers: selectedAnswers,
      createdAt: DateTime.now(),
    );
    await app.addEntry(entry);
    if (!mounted) return;
    setState(() => _finished = true);
  }

  void _retake() {
    setState(() {
      _index = 0;
      _answers.clear();
      _selected = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final info = hobbyQuizInfoById(widget.hobbyId);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: Text('${info.name} Quiz')),
        body: SafeArea(
          top: false,
          child: ListView(
            key: Key('hobby-quiz-result-${info.id}'),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    colors: [scheme.primaryContainer, scheme.tertiaryContainer],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Text(info.emoji, style: const TextStyle(fontSize: 48)),
                    const SizedBox(height: 8),
                    Text(
                      'Great job! 🎉',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You answered all ${_questions.length} questions in the ${info.name} Quiz.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        info.feedback,
                        key: Key('hobby-quiz-feedback-${info.id}'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Saved to your Journal ✨',
                      key: Key('hobby-quiz-saved-${info.id}'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('hobby-quiz-done'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Back to quizzes'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('hobby-quiz-retake'),
                onPressed: _retake,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retake this quiz'),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_index];
    final isLast = _index == _questions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('${info.name} Quiz'),
        leading: _index > 0
            ? IconButton(
                tooltip: 'Previous question',
                onPressed: _goBack,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            key: Key('hobby-quiz-screen-${info.id}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Question ${_index + 1} of ${_questions.length}',
                key: const Key('hobby-quiz-progress'),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                question.question,
                key: const Key('hobby-quiz-question'),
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
                    final selected = _selected == i;
                    return Material(
                      color: selected
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        key: Key('hobby-quiz-option-$i'),
                        onTap: () => setState(() => _selected = i),
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: selected
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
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
                                color: selected
                                    ? scheme.primary
                                    : scheme.outline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('hobby-quiz-next'),
                  onPressed: _selected == null ? null : _next,
                  icon: Icon(
                    isLast
                        ? Icons.auto_awesome_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(isLast ? 'Finish quiz' : 'Next'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
