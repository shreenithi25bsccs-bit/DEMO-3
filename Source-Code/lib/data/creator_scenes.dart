import 'package:flutter/material.dart';

/// A background colour theme for a creator studio scene.
class CreatorThemePreset {
  final String name;
  final Color top;
  final Color bottom;
  final Color ground;
  final Color accent;

  const CreatorThemePreset({
    required this.name,
    required this.top,
    required this.bottom,
    required this.ground,
    required this.accent,
  });
}

/// Everything one of the three creative studios (dream room, garden, pet)
/// needs for its friendly scene builder.
class CreatorKindData {
  final String id;
  final String studioTitle;
  final String buttonTitle;
  final String noun;
  final String titlePrefix;
  final String hint;
  final List<String> stickers;
  final List<CreatorThemePreset> themes;

  const CreatorKindData({
    required this.id,
    required this.studioTitle,
    required this.buttonTitle,
    required this.noun,
    required this.titlePrefix,
    required this.hint,
    required this.stickers,
    required this.themes,
  });
}

const Map<String, CreatorKindData> kCreatorKinds = {
  'dream_room': CreatorKindData(
    id: 'dream_room',
    studioTitle: 'Dream Room Studio',
    buttonTitle: 'Open Dream Room Studio',
    noun: 'dream room',
    titlePrefix: 'Dream Room',
    hint: 'Pick a room colour theme, tap decorations to add them, then save.',
    stickers: ['🛏️', '🛋️', '🪴', '🖼️', '💡', '🧸', '📚', '✨'],
    themes: [
      CreatorThemePreset(
        name: 'Cozy',
        top: Color(0xFFFFE0B2),
        bottom: Color(0xFFFFCCBC),
        ground: Color(0xFFD7CCC8),
        accent: Color(0xFF8D6E63),
      ),
      CreatorThemePreset(
        name: 'Pastel',
        top: Color(0xFFF8BBD0),
        bottom: Color(0xFFD1C4E9),
        ground: Color(0xFFE1BEE7),
        accent: Color(0xFF7E57C2),
      ),
      CreatorThemePreset(
        name: 'Sunny',
        top: Color(0xFFFFF59D),
        bottom: Color(0xFFFFE082),
        ground: Color(0xFFFFCC80),
        accent: Color(0xFFEF6C00),
      ),
      CreatorThemePreset(
        name: 'Starry',
        top: Color(0xFF5C6BC0),
        bottom: Color(0xFF9FA8DA),
        ground: Color(0xFF3F51B5),
        accent: Color(0xFFFFF59D),
      ),
    ],
  ),
  'garden': CreatorKindData(
    id: 'garden',
    studioTitle: 'Garden Studio',
    buttonTitle: 'Open Garden Studio',
    noun: 'garden',
    titlePrefix: 'Garden',
    hint:
        'Pick a garden theme, tap plants and flowers to grow them, then save.',
    stickers: ['🌻', '🌷', '🌹', '🪻', '🪴', '🌳', '🦋', '🪨', '✨'],
    themes: [
      CreatorThemePreset(
        name: 'Sunny',
        top: Color(0xFFB3E5FC),
        bottom: Color(0xFFE1F5FE),
        ground: Color(0xFF81C784),
        accent: Color(0xFFFFD54F),
      ),
      CreatorThemePreset(
        name: 'Meadow',
        top: Color(0xFFB2DFDB),
        bottom: Color(0xFFE0F2F1),
        ground: Color(0xFF66BB6A),
        accent: Color(0xFF2E7D32),
      ),
      CreatorThemePreset(
        name: 'Evening',
        top: Color(0xFF7986CB),
        bottom: Color(0xFFBA68C8),
        ground: Color(0xFF43A047),
        accent: Color(0xFFFFF176),
      ),
      CreatorThemePreset(
        name: 'Rainbow',
        top: Color(0xFFFFF59D),
        bottom: Color(0xFFB3E5FC),
        ground: Color(0xFFA5D6A7),
        accent: Color(0xFFF06292),
      ),
    ],
  ),
  'pet': CreatorKindData(
    id: 'pet',
    studioTitle: 'Cute Pet Studio',
    buttonTitle: 'Open Cute Pet Studio',
    noun: 'cute pet',
    titlePrefix: 'Cute Pet',
    hint: 'Pick a happy theme, add your pet and accessories, then save.',
    stickers: ['🐶', '🐱', '🐰', '🐹', '🎀', '🦴', '🧶', '🛏️', '✨'],
    themes: [
      CreatorThemePreset(
        name: 'Cute',
        top: Color(0xFFFFF3E0),
        bottom: Color(0xFFFFE0B2),
        ground: Color(0xFFFFCC80),
        accent: Color(0xFFFF8A65),
      ),
      CreatorThemePreset(
        name: 'Candy',
        top: Color(0xFFF8BBD0),
        bottom: Color(0xFFE1BEE7),
        ground: Color(0xFFF48FB1),
        accent: Color(0xFFAD1457),
      ),
      CreatorThemePreset(
        name: 'Mint',
        top: Color(0xFFB2DFDB),
        bottom: Color(0xFFE0F2F1),
        ground: Color(0xFF80CBC4),
        accent: Color(0xFF00695C),
      ),
      CreatorThemePreset(
        name: 'Sunny',
        top: Color(0xFFFFF59D),
        bottom: Color(0xFFFFE082),
        ground: Color(0xFFFFD54F),
        accent: Color(0xFFEF6C00),
      ),
    ],
  ),
};

CreatorKindData creatorDataFor(String id) =>
    kCreatorKinds[id] ?? kCreatorKinds['dream_room']!;

bool isCreatorKind(String id) => kCreatorKinds.containsKey(id);
