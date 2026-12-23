import '../models/quiz.dart';

/// The 30-second "vibe quiz" shown on the home screen.
const List<QuizQuestion> kQuizQuestions = [
  QuizQuestion(
    question: 'What sounds like fun right now?',
    options: [
      QuizOption(
        emoji: '🎨',
        label: 'Doodling with a pencil',
        hobbyId: 'drawing',
      ),
      QuizOption(
        emoji: '🪷',
        label: 'Drawing pretty patterns in a circle',
        hobbyId: 'mandala',
      ),
      QuizOption(emoji: '💄', label: 'Trying a new look', hobbyId: 'makeup'),
    ],
  ),
  QuizQuestion(
    question: 'Pick your happy colour.',
    options: [
      QuizOption(emoji: '🧡', label: 'Warm orange', hobbyId: 'drawing'),
      QuizOption(emoji: '💜', label: 'Soft purple', hobbyId: 'mandala'),
      QuizOption(emoji: '🌸', label: 'Rosy pink', hobbyId: 'makeup'),
    ],
  ),
  QuizQuestion(
    question: 'How do you want to feel after?',
    options: [
      QuizOption(emoji: '🌬️', label: 'Loose and free', hobbyId: 'drawing'),
      QuizOption(emoji: '🧘', label: 'Calm and focused', hobbyId: 'mandala'),
      QuizOption(emoji: '✨', label: 'Confident and glowing', hobbyId: 'makeup'),
    ],
  ),
];
