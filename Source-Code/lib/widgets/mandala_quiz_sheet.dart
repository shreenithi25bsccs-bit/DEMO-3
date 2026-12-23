import 'package:flutter/material.dart';

import '../models/mood_entry.dart';

/// Short friendly quiz shown right after a mandala is saved.
///
/// Asks about colour choices, relaxation and how much the user enjoyed it,
/// then returns a journal-ready [MoodEntry] (or null when skipped).
Future<MoodEntry?> showMandalaReflectionSheet(
  BuildContext context, {
  required String artworkTitle,
  String? subtitle,
}) {
  return showModalBottomSheet<MoodEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        MandalaReflectionSheet(artworkTitle: artworkTitle, subtitle: subtitle),
  );
}

class MandalaReflectionSheet extends StatefulWidget {
  final String artworkTitle;
  final String? subtitle;

  const MandalaReflectionSheet({
    super.key,
    required this.artworkTitle,
    this.subtitle,
  });

  @override
  State<MandalaReflectionSheet> createState() => _MandalaReflectionSheetState();
}

class _MandalaReflectionSheetState extends State<MandalaReflectionSheet> {
  String? _colourChoice;
  String? _relaxChoice;
  String? _enjoyChoice;

  static const _colourOptions = <String, String>{
    'love': 'Loved them 😍',
    'happy': 'Happy with them 🙂',
    'different': 'Would try other colours 🎨',
  };

  static const _relaxOptions = <String, String>{
    'very': 'Very relaxed 😌',
    'little': 'A little relaxed 🙂',
    'not': 'Not very relaxed',
  };

  static const _enjoyOptions = <String, String>{
    'loved': 'Loved it! 😊',
    'fun': 'It was fun 🙂',
    'not': 'Not really',
  };

  bool get _canSave =>
      _colourChoice != null && _relaxChoice != null && _enjoyChoice != null;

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
    final colourLabel = _colourOptions[_colourChoice]!;
    final relaxLabel = _relaxOptions[_relaxChoice]!;
    final enjoyLabel = _enjoyOptions[_enjoyChoice]!;
    Navigator.of(context).pop(
      MoodEntry(
        hobbyId: 'mandala',
        mood: mood,
        wouldRepeat: wouldRepeat,
        note:
            'Colours: $colourLabel · Relaxation: $relaxLabel · Enjoyment: $enjoyLabel',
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
            key: const Key('mandala-quiz-sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How did your mandala feel? 🪷',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle ??
                    '“${widget.artworkTitle}” is saved safely in My Gallery ✨ A tiny 3-question check-in:',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _QuestionBlock(
                title: 'How do you feel about your colour choices?',
                options: _colourOptions,
                keyPrefix: 'mandala-colour',
                selected: _colourChoice,
                onSelected: (value) => setState(() => _colourChoice = value),
              ),
              const SizedBox(height: 14),
              _QuestionBlock(
                title: 'Did colouring help you relax?',
                options: _relaxOptions,
                keyPrefix: 'mandala-relax',
                selected: _relaxChoice,
                onSelected: (value) => setState(() => _relaxChoice = value),
              ),
              const SizedBox(height: 14),
              _QuestionBlock(
                title: 'How much did you enjoy it?',
                options: _enjoyOptions,
                keyPrefix: 'mandala-enjoy',
                selected: _enjoyChoice,
                onSelected: (value) => setState(() => _enjoyChoice = value),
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
                  key: const Key('mandala-quiz-save'),
                  onPressed: _canSave ? _save : null,
                  icon: const Icon(Icons.favorite_rounded),
                  label: const Text('Save to my journal'),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  key: const Key('mandala-quiz-skip'),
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
