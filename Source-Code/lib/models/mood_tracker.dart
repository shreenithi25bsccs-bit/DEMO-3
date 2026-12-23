/// The five simple feelings users can pick in the before/after mood tracker.
enum TrackerMood { happy, calm, normal, bored, tired }

extension TrackerMoodInfo on TrackerMood {
  String get label {
    switch (this) {
      case TrackerMood.happy:
        return 'Happy';
      case TrackerMood.calm:
        return 'Calm';
      case TrackerMood.normal:
        return 'Normal';
      case TrackerMood.bored:
        return 'Bored';
      case TrackerMood.tired:
        return 'Tired';
    }
  }

  String get emoji {
    switch (this) {
      case TrackerMood.happy:
        return '😊';
      case TrackerMood.calm:
        return '😌';
      case TrackerMood.normal:
        return '😐';
      case TrackerMood.bored:
        return '😑';
      case TrackerMood.tired:
        return '😴';
    }
  }
}

/// Whether a mood check-in was taken before or after an activity.
enum MoodPhase { before, after }

/// One before/after mood check-in for an activity.
class MoodCheckIn {
  final String activityId;
  final String hobbyId;
  final int? day;
  final String activityLabel;
  final MoodPhase phase;
  final TrackerMood mood;
  final DateTime createdAt;

  const MoodCheckIn({
    required this.activityId,
    required this.hobbyId,
    this.day,
    required this.activityLabel,
    required this.phase,
    required this.mood,
    required this.createdAt,
  });

  MoodCheckIn copyWith({
    TrackerMood? mood,
    DateTime? createdAt,
    String? activityLabel,
  }) {
    return MoodCheckIn(
      activityId: activityId,
      hobbyId: hobbyId,
      day: day,
      activityLabel: activityLabel ?? this.activityLabel,
      phase: phase,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'activityId': activityId,
    'hobbyId': hobbyId,
    'day': day,
    'activityLabel': activityLabel,
    'phase': phase.name,
    'mood': mood.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MoodCheckIn.fromJson(Map<String, dynamic> json) {
    final moodName = json['mood'] as String? ?? TrackerMood.normal.name;
    final phaseName = json['phase'] as String? ?? MoodPhase.before.name;
    return MoodCheckIn(
      activityId: json['activityId'] as String? ?? '',
      hobbyId: json['hobbyId'] as String? ?? '',
      day: json['day'] as int?,
      activityLabel: json['activityLabel'] as String? ?? '',
      phase: MoodPhase.values.firstWhere(
        (p) => p.name == phaseName,
        orElse: () => MoodPhase.before,
      ),
      mood: TrackerMood.values.firstWhere(
        (m) => m.name == moodName,
        orElse: () => TrackerMood.normal,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
