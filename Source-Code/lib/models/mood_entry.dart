/// The feelings a user can pick after an activity.
enum Mood { calm, proud, energized, playful, curious, meh }

extension MoodInfo on Mood {
  String get label {
    switch (this) {
      case Mood.calm:
        return 'Calm';
      case Mood.proud:
        return 'Proud';
      case Mood.energized:
        return 'Energized';
      case Mood.playful:
        return 'Playful';
      case Mood.curious:
        return 'Curious';
      case Mood.meh:
        return 'Meh';
    }
  }

  String get emoji {
    switch (this) {
      case Mood.calm:
        return '😌';
      case Mood.proud:
        return '😊';
      case Mood.energized:
        return '⚡';
      case Mood.playful:
        return '😄';
      case Mood.curious:
        return '🤔';
      case Mood.meh:
        return '😕';
    }
  }

  /// Whether this feeling counts as a happy, feel-good log.
  bool get isPositive => this != Mood.meh;
}

/// One saved "how did it feel?" check-in.
class MoodEntry {
  final String hobbyId;
  final int? day;
  final Mood mood;
  final bool? wouldRepeat;
  final String note;
  final List<String> answers;
  final DateTime createdAt;

  const MoodEntry({
    required this.hobbyId,
    this.day,
    required this.mood,
    this.wouldRepeat,
    this.note = '',
    this.answers = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'hobbyId': hobbyId,
    'day': day,
    'mood': mood.name,
    'wouldRepeat': wouldRepeat,
    'note': note,
    'answers': answers,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    final moodName = json['mood'] as String? ?? Mood.calm.name;
    final mood = Mood.values.firstWhere(
      (m) => m.name == moodName,
      orElse: () => Mood.calm,
    );
    return MoodEntry(
      hobbyId: json['hobbyId'] as String? ?? '',
      day: json['day'] as int?,
      mood: mood,
      wouldRepeat: json['wouldRepeat'] as bool?,
      note: json['note'] as String? ?? '',
      answers:
          (json['answers'] as List?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const [],
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
