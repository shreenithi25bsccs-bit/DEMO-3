import 'package:flutter/material.dart';

import '../models/mood_entry.dart';

/// Short friendly quiz shown right after a makeup look is saved.
///
/// Asks whether the user enjoyed creating the look and whether they found it
/// easy, then returns a journal-ready [MoodEntry] (or null when skipped).
Future<MoodEntry?> showMakeupReflectionSheet(
  BuildContext context, {
  required String artworkTitle,
  String? subtitle,
}) {
  return showModalBottomSheet<MoodEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        MakeupReflectionSheet(artworkTitle: artworkTitle, subtitle: subtitle),
  );
}

class MakeupReflectionSheet extends StatefulWidget {
  final String artworkTitle;
  final String? subtitle;

  const MakeupReflectionSheet({
    super.key,
    required this.artworkTitle,
    this.subtitle,
  });

  @override
  State<MakeupReflectionSheet> createState() => _MakeupReflectionSheetState();
}

class _MakeupReflectionSheetState extends State<MakeupReflectionSheet> {
  String? _enjoyChoice;
  String? _easyChoice;

  static const _enjoyOptions = <String, String>{
    'loved': 'Loved it! 😊',
    'fun': 'It was fun 🙂',
    'not': 'Not really',
  };

  static const _easyOptions = <String, String>{
    'very': 'Very easy ✨',
    'okay': 'A little tricky 🙂',
    'hard': 'Hard 😕',
  };

  bool get _canSave => _enjoyChoice != null && _easyChoice != null;

  void _save() {
    if (!_canSave) return;
    final mood = switch (_enjoyChoice) {
      'loved' => Mood.playful,
      'not' => Mood.meh,
      _ => Mood.calm,
    };
    final wouldRepeat = switch (_enjoyChoice) {
      'loved' => true,
      'not' => false,
      _ => null,
    };
    final enjoyLabel = _enjoyOptions[_enjoyChoice]!;
    final easyLabel = _easyOptions[_easyChoice]!;
    Navigator.of(context).pop(
      MoodEntry(
        hobbyId: 'makeup',
        mood: mood,
        wouldRepeat: wouldRepeat,
        note: 'Enjoyment: $enjoyLabel · Ease: $easyLabel',
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            key: const Key('makeup-quiz-sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How was creating this look? 💄',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle ??
                    '“${widget.artworkTitle}” is saved safely in My Gallery ✨ A tiny 2-question check-in:',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _QuestionBlock(
                title: 'Did you enjoy creating the look?',
                options: _enjoyOptions,
                keyPrefix: 'makeup-enjoy',
                selected: _enjoyChoice,
                onSelected: (value) => setState(() => _enjoyChoice = value),
              ),
              const SizedBox(height: 14),
              _QuestionBlock(
                title: 'Did you find it easy?',
                options: _easyOptions,
                keyPrefix: 'makeup-easy',
                selected: _easyChoice,
                onSelected: (value) => setState(() => _easyChoice = value),
              ),
              const SizedBox(height: 16),
              if (!_canSave)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Pick one answer for each question to save it to your journal.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('makeup-quiz-save'),
                  onPressed: _canSave ? _save : null,
                  icon: const Icon(Icons.favorite_rounded),
                  label: const Text('Save to my journal'),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  key: const Key('makeup-quiz-skip'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Skip for now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  final String title;
  final Map<String, String> options;
  final String keyPrefix;
  final String? selected;
  final ValueChanged<String> onSelected;

  const _QuestionBlock({
    required this.title,
    required this.options,
    required this.keyPrefix,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in options.entries)
              ChoiceChip(
                key: Key('$keyPrefix-${entry.key}'),
                label: Text(entry.value),
                selected: selected == entry.key,
                onSelected: (_) => onSelected(entry.key),
              ),
          ],
        ),
      ],
    );
  }
}
