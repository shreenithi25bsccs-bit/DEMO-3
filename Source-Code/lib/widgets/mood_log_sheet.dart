import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../models/hobby.dart';
import '../models/mood_entry.dart';

/// Opens the friendly "how did that feel?" sheet and returns the saved entry.
Future<MoodEntry?> showMoodLogSheet(
  BuildContext context, {
  required Hobby hobby,
  int? day,
  String? title,
  String? subtitle,
  String? repeatQuestion,
  String? yesLabel,
  String? maybeLabel,
  String? noLabel,
  String? noteHint,
  bool showSkip = false,
}) {
  return showModalBottomSheet<MoodEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => MoodLogSheet(
      hobby: hobby,
      day: day,
      title: title,
      subtitle: subtitle,
      repeatQuestion: repeatQuestion,
      yesLabel: yesLabel,
      maybeLabel: maybeLabel,
      noLabel: noLabel,
      noteHint: noteHint,
      showSkip: showSkip,
    ),
  );
}

/// Short friendly check-in shown right after a drawing is saved.
Future<MoodEntry?> showDrawingReflectionSheet(
  BuildContext context, {
  required String artworkTitle,
  String? title,
  String? subtitle,
}) {
  final hobby = hobbyById('drawing');
  return showModalBottomSheet<MoodEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => MoodLogSheet(
      hobby: hobby,
      title: title ?? 'How did drawing feel?',
      subtitle: subtitle ?? '“$artworkTitle” is saved safely in My Gallery ✨',
      repeatQuestion: 'Did you enjoy it?',
      yesLabel: 'Yes, loved it! 😊',
      maybeLabel: 'It was okay 🙂',
      noLabel: 'Not really',
      noteHint: 'One line about it (optional) — what did you enjoy?',
      showSkip: true,
    ),
  );
}

class MoodLogSheet extends StatefulWidget {
  final Hobby hobby;
  final int? day;
  final String? title;
  final String? subtitle;
  final String? repeatQuestion;
  final String? yesLabel;
  final String? maybeLabel;
  final String? noLabel;
  final String? noteHint;
  final bool showSkip;

  const MoodLogSheet({
    super.key,
    required this.hobby,
    this.day,
    this.title,
    this.subtitle,
    this.repeatQuestion,
    this.yesLabel,
    this.maybeLabel,
    this.noLabel,
    this.noteHint,
    this.showSkip = false,
  });

  @override
  State<MoodLogSheet> createState() => _MoodLogSheetState();
}

class _MoodLogSheetState extends State<MoodLogSheet> {
  Mood? _mood;
  int? _repeatChoice; // 0 = yes, 1 = maybe, 2 = not for me
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final wouldRepeat = switch (_repeatChoice) {
      0 => true,
      2 => false,
      _ => null,
    };
    Navigator.of(context).pop(
      MoodEntry(
        hobbyId: widget.hobby.id,
        day: widget.day,
        mood: _mood!,
        wouldRepeat: wouldRepeat,
        note: _noteController.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final subtitle =
        widget.subtitle ??
        '${widget.hobby.emoji} ${widget.hobby.name}${widget.day != null ? ' · Day ${widget.day}' : ''}';

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          key: const Key('mood-log-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title ?? 'How did that feel?',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: Mood.values
                  .map(
                    (mood) => _MoodChip(
                      key: Key('mood-chip-${mood.name}'),
                      mood: mood,
                      selected: _mood == mood,
                      onTap: () => setState(() => _mood = mood),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Text(
              widget.repeatQuestion ?? 'Would you do it again?',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('mood-repeat-yes'),
                  label: Text(widget.yesLabel ?? 'Yes! 😊'),
                  selected: _repeatChoice == 0,
                  onSelected: (_) => setState(() => _repeatChoice = 0),
                ),
                ChoiceChip(
                  key: const Key('mood-repeat-maybe'),
                  label: Text(widget.maybeLabel ?? 'Maybe 🤔'),
                  selected: _repeatChoice == 1,
                  onSelected: (_) => setState(() => _repeatChoice = 1),
                ),
                ChoiceChip(
                  key: const Key('mood-repeat-no'),
                  label: Text(widget.noLabel ?? 'Not for me'),
                  selected: _repeatChoice == 2,
                  onSelected: (_) => setState(() => _repeatChoice = 2),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLength: 120,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText:
                    widget.noteHint ??
                    'One line about it (optional) — what made it fun?',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('mood-save-button'),
                onPressed: _mood == null ? null : _save,
                icon: const Icon(Icons.favorite_rounded),
                label: const Text('Save to my journal'),
              ),
            ),
            if (widget.showSkip)
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  key: const Key('drawing-quiz-skip'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Skip for now'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  final Mood mood;
  final bool selected;
  final VoidCallback onTap;

  const _MoodChip({
    super.key,
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(mood.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                mood.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
