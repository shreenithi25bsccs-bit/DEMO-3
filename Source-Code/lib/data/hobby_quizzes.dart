import 'package:flutter/material.dart';

/// Basic details and friendly feedback for one quiz in the Quiz section.
class HobbyQuizInfo {
  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final String feedback;

  const HobbyQuizInfo({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.feedback,
  });

  Color get color => Color(colorValue);
}

const List<HobbyQuizInfo> kHobbyQuizInfos = [
  HobbyQuizInfo(
    id: 'drawing',
    name: 'Drawing',
    emoji: '🎨',
    colorValue: 0xFFFF8A5B,
    feedback:
        'Your drawing ideas are wonderful! Keep doodling and having fun. ✏️',
  ),
  HobbyQuizInfo(
    id: 'mandala',
    name: 'Mandala Art',
    emoji: '🪷',
    colorValue: 0xFF8B7CF6,
    feedback:
        'Your mandala choices are lovely! Keep colouring and relaxing. 🪷',
  ),
  HobbyQuizInfo(
    id: 'makeup',
    name: 'Makeup Artist',
    emoji: '💄',
    colorValue: 0xFFF06292,
    feedback: 'Your makeup look sounds awesome! Keep playing with colours. 💄',
  ),
  HobbyQuizInfo(
    id: 'dream_room',
    name: 'Dream Room Designer',
    emoji: '🛋️',
    colorValue: 0xFF4DB6AC,
    feedback: 'Your dream room sounds so cosy and creative! Keep designing — your ideas are amazing. ✨',
  ),
  HobbyQuizInfo(
    id: 'garden',
    name: 'Garden Creator',
    emoji: '🌻',
    colorValue: 0xFF66BB6A,
    feedback: 'Your garden sounds beautiful and full of life! Keep growing your ideas. 🌿',
  ),
  HobbyQuizInfo(
    id: 'pet',
    name: 'Cute Pet Creator',
    emoji: '🐶',
    colorValue: 0xFFFFB74D,
    feedback:
        'Your cute pet sounds adorable! Keep creating happy little friends. 🐾',
  ),
];

HobbyQuizInfo hobbyQuizInfoById(String id) {
  return kHobbyQuizInfos.firstWhere(
    (info) => info.id == id,
    orElse: () => kHobbyQuizInfos.first,
  );
}

/// One question in a hobby's own quiz page.
class HobbyQuizQuestion {
  final String question;
  final List<String> options;

  const HobbyQuizQuestion({required this.question, required this.options});
}

/// Six friendly questions for each of the three hobbies.
final Map<String, List<HobbyQuizQuestion>> kHobbyQuizQuestions = {
  'drawing': const [
    HobbyQuizQuestion(
      question: 'How do you feel about your drawing?',
      options: ['Proud 😊', 'Calm 😌', 'Playful 😄', 'Not sure yet 🤔'],
    ),
    HobbyQuizQuestion(
      question: 'Which drawing tool did you enjoy most?',
      options: ['Pencil ✏️', 'Brush 🖌️', 'Eraser 🧽', 'Colours 🎨'],
    ),
    HobbyQuizQuestion(
      question: 'Did you enjoy today’s drawing?',
      options: [
        'Yes, loved it! 😊',
        'It was fun 😄',
        'It was okay 🙂',
        'Not really',
      ],
    ),
    HobbyQuizQuestion(
      question: 'What was easiest for you?',
      options: ['Shapes 🔵', 'Colours 🌈', 'Ideas 💡', 'Shading ✏️'],
    ),
    HobbyQuizQuestion(
      question: 'What would you like to try next?',
      options: ['Animals 🐱', 'Nature 🌳', 'People 🧑', 'Abstract 🌀'],
    ),
    HobbyQuizQuestion(
      question: 'Would you draw again?',
      options: ['Yes! 😊', 'Maybe 🤔', 'Not sure', 'Later'],
    ),
  ],
  'mandala': const [
    HobbyQuizQuestion(
      question: 'How did your mandala feel?',
      options: ['Calm 😌', 'Proud 😊', 'Playful 😄', 'Okay 🙂'],
    ),
    HobbyQuizQuestion(
      question: 'How do you feel about your colour choices?',
      options: [
        'Loved them! 🌈',
        'Happy with them 😊',
        'Wanted something different 🎨',
        'Not sure 🤔',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Did colouring help you relax?',
      options: ['Very much 😌', 'A little 🙂', 'Not really', 'Not sure 🤔'],
    ),
    HobbyQuizQuestion(
      question: 'Which part did you enjoy most?',
      options: [
        'Centre ⚪',
        'Petals 🌸',
        'Outer rings ⭕',
        'Choosing colours 🎨',
      ],
    ),
    HobbyQuizQuestion(
      question: 'How much did you enjoy it?',
      options: [
        'Yes, loved it! 😊',
        'It was fun 😄',
        'It was okay 🙂',
        'Not really',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Would you make another mandala?',
      options: ['Yes! 😊', 'Maybe 🤔', 'Not sure', 'Later'],
    ),
  ],
  'makeup': const [
    HobbyQuizQuestion(
      question: 'How did creating the look feel?',
      options: ['Proud 😊', 'Happy 😄', 'Calm 😌', 'Okay 🙂'],
    ),
    HobbyQuizQuestion(
      question: 'Which feature did you enjoy most?',
      options: ['Lips 👄', 'Eyeshadow 👁️', 'Blush 🌸', 'All of it ✨'],
    ),
    HobbyQuizQuestion(
      question: 'Did you enjoy creating the look?',
      options: [
        'Yes, loved it! 😊',
        'It was fun 😄',
        'It was okay 🙂',
        'Not really',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Did you find it easy?',
      options: ['Very easy ✨', 'Okay 🙂', 'A bit hard 😅', 'Hard 😕'],
    ),
    HobbyQuizQuestion(
      question: 'Which look would you try next?',
      options: ['Fresh 🌿', 'Party 🎉', 'Bold 💃', 'Glitter ✨'],
    ),
    HobbyQuizQuestion(
      question: 'Would you create another look?',
      options: ['Yes! 😊', 'Maybe 🤔', 'Not sure', 'Later'],
    ),
  ],
  'dream_room': const [
    HobbyQuizQuestion(
      question: 'Which room would you love to design?',
      options: ['Bedroom 🛏️', 'Study 📚', 'Playroom 🧸', 'Living room 🛋️'],
    ),
    HobbyQuizQuestion(
      question: 'Which is your favourite designer style?',
      options: [
        'Cozy & warm 🧣',
        'Minimal & clean 🤍',
        'Colourful & fun 🌈',
        'Fantasy & dreamy ✨',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Which colour would you pick for your dream room?',
      options: [
        'Pastel pink 🌸',
        'Sky blue 💙',
        'Mint green 🌿',
        'Sunny yellow ☀️',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Which decoration would you add first?',
      options: [
        'Fairy lights ✨',
        'Cushions & pillows 🛋️',
        'Posters & art 🖼️',
        'Plants 🪴',
      ],
    ),
    HobbyQuizQuestion(
      question: 'How did designing your dream room feel?',
      options: ['Proud 😊', 'Calm 😌', 'Playful 😄', 'Curious 🤔'],
    ),
    HobbyQuizQuestion(
      question: 'Would you love to design another room?',
      options: ['Yes! 😊', 'Maybe 🤔', 'Not sure', 'Later'],
    ),
  ],
  'garden': const [
    HobbyQuizQuestion(
      question: 'What kind of garden would you create?',
      options: [
        'Flower garden 🌸',
        'Vegetable garden 🥕',
        'Fairy garden ✨',
        'Mini balcony garden 🪴',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Which is your favourite garden colour?',
      options: ['Pink 🌷', 'Yellow 🌻', 'Purple 🪻', 'Green 🌿'],
    ),
    HobbyQuizQuestion(
      question: 'Which decoration would you add to your garden?',
      options: [
        'Wind chimes 🎐',
        'Stepping stones 🪨',
        'Fairy lights ✨',
        'Cute sign 🪧',
      ],
    ),
    HobbyQuizQuestion(
      question: 'Which plant or flower would you grow?',
      options: ['Sunflower 🌻', 'Rose 🌹', 'Tulip 🌷', 'Bamboo 🎋'],
    ),
    HobbyQuizQuestion(
      question: 'How did creating your garden feel?',
      options: ['Proud 😊', 'Calm 😌', 'Playful 😄', 'Okay 🙂'],
    ),
    HobbyQuizQuestion(
      question: 'Would you create another garden?',
      options: ['Yes! 😊', 'Maybe 🤔', 'Not sure', 'Later'],
    ),
  ],
  'pet': const [
    HobbyQuizQuestion(
      question: 'Which cute pet would you create?',
      options: ['Puppy 🐶', 'Kitty 🐱', 'Bunny 🐰', 'Hamster 🐹'],
    ),
    HobbyQuizQuestion(
      question: 'What colour would your pet be?',
      options: ['White 🤍', 'Brown 🤎', 'Golden 💛', 'Rainbow 🌈'],
    ),
    HobbyQuizQuestion(
      question: 'Which decoration would your pet love?',
      options: ['Cute bow 🎀', 'Collar 🦴', 'Tiny crown 👑', 'Scarf 🧣'],
    ),
    HobbyQuizQuestion(
      question: 'What is your pet’s favourite thing?',
      options: ['Playtime 🎾', 'Naps 😴', 'Treats 🍪', 'Hugs 🤗'],
    ),
    HobbyQuizQuestion(
      question: 'How did creating your pet feel?',
      options: ['Proud 😊', 'Calm 😌', 'Playful 😄', 'Okay 🙂'],
    ),
    HobbyQuizQuestion(
      question: 'Would you create another pet?',
      options: ['Yes! 😊', 'Maybe 🤔', 'Not sure', 'Later'],
    ),
  ],
};

List<HobbyQuizQuestion> hobbyQuizQuestionsFor(String hobbyId) =>
    kHobbyQuizQuestions[hobbyId] ?? const [];
