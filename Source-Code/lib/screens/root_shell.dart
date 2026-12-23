import 'package:flutter/material.dart';

import '../widgets/profile_switcher.dart';
import 'gallery_screen.dart';
import 'hobbies_screen.dart';
import 'home_screen.dart';
import 'journal_screen.dart';
import 'progress_screen.dart';
import 'quiz_screen.dart';

class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _NavItem(this.icon, this.selectedIcon, this.label);
}

const List<_NavItem> _navItems = [
  _NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
  _NavItem(Icons.palette_outlined, Icons.palette_rounded, 'Hobbies'),
  _NavItem(
    Icons.photo_library_outlined,
    Icons.photo_library_rounded,
    'Gallery',
  ),
  _NavItem(Icons.favorite_outline_rounded, Icons.favorite_rounded, 'Journal'),
  _NavItem(Icons.quiz_outlined, Icons.quiz_rounded, 'Quiz'),
  _NavItem(Icons.insights_outlined, Icons.insights_rounded, 'Progress'),
];

/// The six-tab shell: Home, Hobbies, My Gallery, Journal, Quiz and Progress.
///
/// On phones and small tablets it uses a friendly bottom navigation bar. On
/// laptops and wide screens it switches to a side navigation rail so the app
/// always fits the screen comfortably.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final content = Column(
          children: [
            const SafeArea(bottom: false, child: ProfileBar()),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: IndexedStack(
                    index: _index,
                    children: [
                      const HomeScreen(),
                      const HobbiesScreen(),
                      const GalleryScreen(),
                      JournalScreen(onExplore: () => _select(1)),
                      const QuizScreen(),
                      const ProgressScreen(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.only(top: 12, bottom: 8),
                    child: Text('🎨', style: TextStyle(fontSize: 28)),
                  ),
                  destinations: [
                    for (final item in _navItems)
                      NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: Text(item.label),
                      ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  color: Theme.of(context).colorScheme.outlineVariant
                      .withValues(alpha: 0.5),
                ),
                Expanded(child: content),
              ],
            ),
          );
        }

        return Scaffold(
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: [
              for (final item in _navItems)
                NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: item.label,
                ),
            ],
          ),
        );
      },
    );
  }
}
