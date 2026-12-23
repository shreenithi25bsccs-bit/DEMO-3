/// A single answer option in the mini quiz.
class QuizOption {
  final String emoji;
  final String label;
  final String hobbyId;

  const QuizOption({
    required this.emoji,
    required this.label,
    required this.hobbyId,
  });
}

/// A quiz question. Each option points at the hobby it suggests.
class QuizQuestion {
  final String question;
  final List<QuizOption> options;

  const QuizQuestion({required this.question, required this.options});
}
