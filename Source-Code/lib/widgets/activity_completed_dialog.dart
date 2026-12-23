import 'package:flutter/material.dart';

/// Celebration message shown after an artwork is saved and the quiz is done.
///
/// Returns true when the user taps "See in My Gallery".
Future<bool> showActivityCompletedDialog(
  BuildContext context, {
  required String kindNoun,
  required String artworkTitle,
  required bool journalAdded,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return AlertDialog(
        key: const Key('activity-completed-dialog'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [scheme.primaryContainer, scheme.tertiaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Text('🎉', style: TextStyle(fontSize: 38)),
            ),
            const SizedBox(height: 14),
            Text(
              'Activity completed!',
              key: const Key('activity-completed-title'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your $kindNoun “$artworkTitle” is saved safely in My Gallery${journalAdded ? ' and your mood check-in is saved in your Journal' : ''}.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Great job showing up for yourself today 💛',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            key: const Key('activity-completed-keep'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep creating'),
          ),
          FilledButton(
            key: const Key('activity-completed-view'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('See in My Gallery'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
