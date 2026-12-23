import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Lets Ctrl + S (and Cmd + S) trigger [onSave] anywhere inside [child].
class SaveShortcut extends StatelessWidget {
  final VoidCallback onSave;
  final Widget child;

  const SaveShortcut({super.key, required this.onSave, required this.child});

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): onSave,
        const SingleActivator(LogicalKeyboardKey.keyS, meta: true): onSave,
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
