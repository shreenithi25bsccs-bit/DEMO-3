import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root widget for Hobby Hunt.
class HobbyHuntApp extends StatelessWidget {
  final AppState state;

  const HobbyHuntApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return MaterialApp(
            title: 'Hobby Hunt',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const RootShell(),
          );
        },
      ),
    );
  }
}
