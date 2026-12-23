import 'dart:ui' show Offset;

/// A saved stroke with points normalised to 0..1 so it can be drawn at any size.
class SavedStroke {
  final List<Offset> points;
  final int colorValue;

  /// Stroke width as a fraction of the canvas width.
  final double width;
  final String tool;

  const SavedStroke({
    required this.points,
    required this.colorValue,
    required this.width,
    required this.tool,
  });

  Map<String, dynamic> toJson() => {
    'points': [
      for (final p in points) [p.dx, p.dy],
    ],
    'color': colorValue,
    'width': width,
    'tool': tool,
  };

  factory SavedStroke.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? const [];
    final points = <Offset>[];
    for (final raw in rawPoints) {
      if (raw is List && raw.length >= 2) {
        points.add(
          Offset((raw[0] as num).toDouble(), (raw[1] as num).toDouble()),
        );
      }
    }
    return SavedStroke(
      points: points,
      colorValue: (json['color'] as num?)?.toInt() ?? 0xFF2D2A32,
      width: (json['width'] as num?)?.toDouble() ?? 0.004,
      tool: json['tool'] as String? ?? 'pencil',
    );
  }
}

/// One artwork saved in My Gallery. Every save creates a new artwork.
class SavedArtwork {
  final String id;
  final String kind; // 'drawing', 'mandala' or 'makeup'
  final String title;
  final DateTime createdAt;
  final double aspectRatio;

  /// Drawing strokes (for `kind == 'drawing'`).
  final List<SavedStroke> strokes;

  /// Mandala design id (for `kind == 'mandala'`).
  final String? designId;

  /// Mandala region fills: region index -> ARGB colour value.
  final Map<int, int> fills;

  /// Makeup colours (for `kind == 'makeup'`):
  /// feature name ('lips', 'eyeshadow', 'blush') -> ARGB colour value.
  final Map<String, int> makeup;

  /// Scene stickers for Dream Room, Garden and Cute Pet artwork kinds.
  final List<String> scene;

  /// Background theme name for scene artwork kinds.
  final String? sceneTheme;

  const SavedArtwork({
    required this.id,
    required this.kind,
    required this.title,
    required this.createdAt,
    required this.aspectRatio,
    this.strokes = const [],
    this.designId,
    this.fills = const {},
    this.makeup = const {},
    this.scene = const [],
    this.sceneTheme,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'aspectRatio': aspectRatio,
    'strokes': [for (final s in strokes) s.toJson()],
    if (designId != null) 'designId': designId,
    if (fills.isNotEmpty)
      'fills': [
        for (final entry in fills.entries)
          {'region': entry.key, 'color': entry.value},
      ],
    if (makeup.isNotEmpty) 'makeup': makeup,
    if (scene.isNotEmpty) 'scene': scene,
    if (sceneTheme != null) 'sceneTheme': sceneTheme,
  };

  factory SavedArtwork.fromJson(Map<String, dynamic> json) {
    final rawStrokes = json['strokes'] as List<dynamic>? ?? const [];
    final rawFills = json['fills'] as List<dynamic>? ?? const [];
    final fills = <int, int>{};
    for (final raw in rawFills) {
      if (raw is Map) {
        final region = raw['region'];
        final color = raw['color'];
        if (region is num && color is num) {
          fills[region.toInt()] = color.toInt();
        }
      }
    }
    final makeup = <String, int>{};
    final rawMakeup = json['makeup'];
    if (rawMakeup is Map) {
      for (final entry in rawMakeup.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is num) {
          makeup[key] = value.toInt();
        }
      }
    }
    return SavedArtwork(
      id: json['id'] as String? ?? '',
      kind: json['kind'] as String? ?? 'drawing',
      title: json['title'] as String? ?? 'My artwork',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 1.0,
      strokes: [
        for (final raw in rawStrokes)
          if (raw is Map<String, dynamic>) SavedStroke.fromJson(raw),
      ],
      designId: json['designId'] as String?,
      fills: fills,
      makeup: makeup,
      scene:
          (json['scene'] as List?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const [],
      sceneTheme: json['sceneTheme'] as String?,
    );
  }
}
