import 'package:flutter/material.dart';

/// One item on a hobby's cheap starter list.
class StarterItem {
  final String name;
  final String costLabel;
  final int cost;

  const StarterItem({
    required this.name,
    required this.costLabel,
    this.cost = 0,
  });
}

/// One day of a seven-day beginner challenge.
class ChallengeDay {
  final int day;
  final String title;
  final int minutes;
  final List<String> steps;
  final String tip;

  const ChallengeDay({
    required this.day,
    required this.title,
    required this.minutes,
    required this.steps,
    required this.tip,
  });
}

/// A hobby that Hobby Hunt suggests and guides the user through.
class Hobby {
  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final String tagline;
  final String description;
  final String startNote;
  final List<String> vibes;
  final List<StarterItem> starterItems;
  final List<ChallengeDay> days;

  const Hobby({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.tagline,
    required this.description,
    required this.startNote,
    required this.vibes,
    required this.starterItems,
    required this.days,
  });

  Color get color => Color(colorValue);

  /// Total cost of the starter list, in rupees.
  int get starterTotal => starterItems.fold(0, (sum, item) => sum + item.cost);
}
