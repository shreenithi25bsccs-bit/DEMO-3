import 'package:flutter/material.dart';

import '../screens/hobby_quiz_screen.dart';

/// Opens the full quiz page that belongs to one hobby.
Future<void> openHobbyQuiz(BuildContext context, String hobbyId) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => HobbyQuizScreen(hobbyId: hobbyId)));
}
