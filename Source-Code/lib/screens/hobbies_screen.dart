import 'package:flutter/material.dart';

import '../data/hobbies.dart';
import '../widgets/hobby_card.dart';
import 'hobby_detail_screen.dart';

class HobbiesScreen extends StatelessWidget {
  const HobbiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            'Hobbies',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Six friendly hobbies. Tap one to see its 7-day beginner challenge, studio and cheap starter list.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          ...kHobbies.map(
            (hobby) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: HobbyCard(
                hobby: hobby,
                showVibes: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HobbyDetailScreen(hobby: hobby),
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
