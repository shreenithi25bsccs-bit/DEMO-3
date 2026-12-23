import 'package:flutter/material.dart';

/// A fresh creative idea shown for each day of a hobby's 7-day challenge.
class DailyDesign {
  final String hobbyId;
  final int day;
  final String title;
  final String description;
  final String emoji;

  /// Which mandala outline to open for a daily mandala design.
  final String? mandalaDesignId;

  /// Suggested colours (mandala palette / preview dots).
  final List<Color> palette;

  /// Daily makeup look colours.
  final Color? lips;
  final Color? eyeshadow;
  final Color? blush;

  const DailyDesign({
    required this.hobbyId,
    required this.day,
    required this.title,
    required this.description,
    required this.emoji,
    this.mandalaDesignId,
    this.palette = const [],
    this.lips,
    this.eyeshadow,
    this.blush,
  });

  String get id => 'daily-$hobbyId-$day';

  bool get isMakeup =>
      hobbyId == 'makeup' && lips != null && eyeshadow != null && blush != null;
}
