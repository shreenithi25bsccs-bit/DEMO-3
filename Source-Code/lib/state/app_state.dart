import 'dart:convert';
import 'dart:ui' show Color, Offset, Size;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/hobbies.dart';
import '../models/artwork.dart';
import '../models/drawing.dart';
import '../models/hobby.dart';
import '../models/mood_entry.dart';
import '../models/mood_tracker.dart';
import '../models/user_profile.dart';

class _ArtCounters {
  int drawing = 0;
  int mandala = 0;
  int makeup = 0;
  final Map<String, int> extra = {};
}

/// App-wide, offline-first state backed by [SharedPreferences].
class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  static const _kDoneDays = 'hh_done_days';
  static const _kCheckedItems = 'hh_checked_items';
  static const _kEntries = 'hh_entries';
  static const _kQuizHobby = 'hh_quiz_hobby';
  static const _kDarkMode = 'hh_dark_mode';
  static const _kGallery = 'hh_gallery';
  static const _kArtCounter = 'hh_art_counter';
  static const _kMandalaCounter = 'hh_mandala_counter';
  static const _kMakeupCounter = 'hh_makeup_counter';
  static const _kProfiles = 'hh_profiles';
  static const _kActiveProfile = 'hh_active_profile';
  static const _kMoodTracker = 'hh_mood_tracker';

  static const _defaultProfileId = 'me';
  static const _teacherProfileId = 'teacher';

  final Set<String> _doneDays = {};
  final Set<String> _checkedItems = {};
  final List<MoodEntry> _entries = [];
  final List<MoodCheckIn> _moodChecks = [];
  final List<UserProfile> _profiles = [];
  final Map<String, List<SavedArtwork>> _galleriesByProfile = {};
  final Map<String, _ArtCounters> _countersByProfile = {};
  String _activeProfileId = _defaultProfileId;
  String? _quizHobbyId;
  bool _darkMode = false;

  String _galleryKey(String profileId) => 'hh_gallery_profile_$profileId';
  String _artCounterKey(String profileId) =>
      'hh_art_counter_profile_$profileId';
  String _mandalaCounterKey(String profileId) =>
      'hh_mandala_counter_profile_$profileId';
  String _makeupCounterKey(String profileId) =>
      'hh_makeup_counter_profile_$profileId';
  String _extraCounterKey(String profileId, String kind) =>
      'hh_${kind}_counter_profile_$profileId';

  void _load() {
    _doneDays.addAll(_prefs.getStringList(_kDoneDays) ?? const []);
    _checkedItems.addAll(_prefs.getStringList(_kCheckedItems) ?? const []);
    final rawEntries = _prefs.getString(_kEntries);
    if (rawEntries != null && rawEntries.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawEntries) as List<dynamic>;
        _entries.addAll(
          decoded.map((e) => MoodEntry.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        // Corrupted saved logs are ignored so the app starts fresh.
      }
    }
    final rawMoodChecks = _prefs.getString(_kMoodTracker);
    if (rawMoodChecks != null && rawMoodChecks.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMoodChecks) as List<dynamic>;
        _moodChecks.addAll(
          decoded.whereType<Map<String, dynamic>>().map(MoodCheckIn.fromJson),
        );
      } catch (_) {
        // Corrupted tracker data is ignored so the app starts fresh.
      }
    }
    _quizHobbyId = _prefs.getString(_kQuizHobby);
    _darkMode = _prefs.getBool(_kDarkMode) ?? false;

    _loadProfilesAndGalleries();
    notifyListeners();
  }

  void _loadProfilesAndGalleries() {
    final rawProfiles = _prefs.getString(_kProfiles);
    if (rawProfiles != null && rawProfiles.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawProfiles);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final profile = UserProfile.fromJson(item);
              if (profile.id.isNotEmpty &&
                  !_profiles.any((p) => p.id == profile.id)) {
                _profiles.add(profile);
              }
            }
          }
        }
      } catch (_) {
        // Corrupted profile data falls back to the friendly defaults.
      }
    }
    if (_profiles.isEmpty) {
      _profiles.addAll(const [
        UserProfile(id: _defaultProfileId, name: 'Me'),
        UserProfile(id: 'teacher', name: 'Teacher'),
      ]);
    }

    final storedActive = _prefs.getString(_kActiveProfile);
    if (storedActive != null && _profiles.any((p) => p.id == storedActive)) {
      _activeProfileId = storedActive;
    } else {
      _activeProfileId = _profiles.first.id;
    }

    for (final profile in _profiles) {
      _loadGalleryFor(profile.id);
    }
  }

  void _loadGalleryFor(String profileId) {
    final gallery = <SavedArtwork>[];
    // Existing single-gallery saves from before profiles belonged to "Me".
    final rawGallery =
        _prefs.getString(_galleryKey(profileId)) ??
        (profileId == _defaultProfileId ? _prefs.getString(_kGallery) : null);
    if (rawGallery != null && rawGallery.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawGallery) as List<dynamic>;
        gallery.addAll(
          decoded.whereType<Map<String, dynamic>>().map(SavedArtwork.fromJson),
        );
      } catch (_) {
        // Corrupted saved gallery data is ignored rather than crashing.
      }
    }
    _galleriesByProfile[profileId] = gallery;

    final isDefault = profileId == _defaultProfileId;
    final counters = _ArtCounters()
      ..drawing =
          _prefs.getInt(_artCounterKey(profileId)) ??
          (isDefault ? _prefs.getInt(_kArtCounter) : null) ??
          gallery.where((a) => a.kind == 'drawing').length
      ..mandala =
          _prefs.getInt(_mandalaCounterKey(profileId)) ??
          (isDefault ? _prefs.getInt(_kMandalaCounter) : null) ??
          gallery.where((a) => a.kind == 'mandala').length
      ..makeup =
          _prefs.getInt(_makeupCounterKey(profileId)) ??
          (isDefault ? _prefs.getInt(_kMakeupCounter) : null) ??
          gallery.where((a) => a.kind == 'makeup').length;
    for (final kind in const ['dream_room', 'garden', 'pet']) {
      counters.extra[kind] =
          _prefs.getInt(_extraCounterKey(profileId, kind)) ??
          gallery.where((a) => a.kind == kind).length;
    }
    _countersByProfile[profileId] = counters;
  }

  // ---------------------------------------------------------------- Theme

  bool get darkMode => _darkMode;

  Future<void> toggleTheme() async {
    _darkMode = !_darkMode;
    notifyListeners();
    await _prefs.setBool(_kDarkMode, _darkMode);
  }

  // ------------------------------------------------------------- Profiles

  /// Everyone using this device, each with their own artwork gallery.
  List<UserProfile> get profiles => List.unmodifiable(_profiles);

  UserProfile get activeProfile => _profiles.firstWhere(
    (profile) => profile.id == _activeProfileId,
    orElse: () => _profiles.first,
  );

  int artworkCountFor(String profileId) =>
      _galleriesByProfile[profileId]?.length ?? 0;

  Future<void> switchProfile(String profileId) async {
    if (profileId == _activeProfileId) return;
    if (!_profiles.any((profile) => profile.id == profileId)) return;
    _activeProfileId = profileId;
    _galleriesByProfile.putIfAbsent(profileId, () => []);
    _countersByProfile.putIfAbsent(profileId, () => _ArtCounters());
    notifyListeners();
    await _persistProfiles();
  }

  /// Adds a new person profile and makes it active. Returns null when the
  /// name is empty or already used.
  Future<UserProfile?> addProfile(String rawName) async {
    final name = rawName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) return null;
    if (_profiles.any(
      (profile) => profile.name.toLowerCase() == name.toLowerCase(),
    )) {
      return null;
    }
    final now = DateTime.now();
    var id = 'profile-${now.microsecondsSinceEpoch}';
    var suffix = 1;
    while (_profiles.any((profile) => profile.id == id)) {
      suffix += 1;
      id = 'profile-${now.microsecondsSinceEpoch}-$suffix';
    }
    final profile = UserProfile(id: id, name: name);
    _profiles.add(profile);
    _galleriesByProfile[id] = [];
    _countersByProfile[id] = _ArtCounters();
    _activeProfileId = id;
    notifyListeners();
    await _persistProfiles();
    return profile;
  }

  /// Switches to the Teacher profile for a quick guided try, creating it if
  /// an older saved profile list does not have one yet.
  Future<UserProfile> startTeacherTry() async {
    UserProfile? teacher;
    for (final profile in _profiles) {
      if (profile.id == _teacherProfileId ||
          profile.name.toLowerCase() == 'teacher') {
        teacher = profile;
        break;
      }
    }
    if (teacher == null) {
      return await addProfile('Teacher') ?? activeProfile;
    }
    await switchProfile(teacher.id);
    return teacher;
  }

  Future<void> _persistProfiles() async {
    await _prefs.setString(
      _kProfiles,
      jsonEncode(_profiles.map((profile) => profile.toJson()).toList()),
    );
    await _prefs.setString(_kActiveProfile, _activeProfileId);
  }

  // ------------------------------------------------------------ Challenges

  bool isDayDone(String hobbyId, int day) =>
      _doneDays.contains('$hobbyId:$day');

  int doneCount(Hobby hobby) =>
      hobby.days.where((d) => isDayDone(hobby.id, d.day)).length;

  int get totalDaysDone => _doneDays.length;

  Future<void> setDayDone(String hobbyId, int day, bool done) async {
    final key = '$hobbyId:$day';
    if (done) {
      _doneDays.add(key);
    } else {
      _doneDays.remove(key);
    }
    notifyListeners();
    await _prefs.setStringList(_kDoneDays, _doneDays.toList());
  }

  // --------------------------------------------------------- Starter lists

  bool isItemChecked(String hobbyId, int index) =>
      _checkedItems.contains('$hobbyId:$index');

  Future<void> toggleItem(String hobbyId, int index) async {
    final key = '$hobbyId:$index';
    if (!_checkedItems.remove(key)) {
      _checkedItems.add(key);
    }
    notifyListeners();
    await _prefs.setStringList(_kCheckedItems, _checkedItems.toList());
  }

  // ---------------------------------------------------------------- Quiz

  String? get quizHobbyId => _quizHobbyId;

  Future<void> setQuizHobbyId(String hobbyId) async {
    _quizHobbyId = hobbyId;
    notifyListeners();
    await _prefs.setString(_kQuizHobby, hobbyId);
  }

  // ---------------------------------------------------------------- Moods

  /// All mood logs, newest first.
  List<MoodEntry> get entries {
    final list = List<MoodEntry>.from(_entries);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(list);
  }

  Future<void> addEntry(MoodEntry entry) async {
    _entries.add(entry);
    notifyListeners();
    await _prefs.setString(
      _kEntries,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  MoodEntry? lastEntryFor(String hobbyId) {
    final mine = _entries.where((e) => e.hobbyId == hobbyId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return mine.isEmpty ? null : mine.first;
  }

  // ---------------------------------------------------------- Mood tracker

  /// All before/after mood tracker check-ins, newest first.
  List<MoodCheckIn> get moodChecks {
    final list = List<MoodCheckIn>.from(_moodChecks);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(list);
  }

  /// The saved mood for [activityId] at [phase], if the user has logged one.
  TrackerMood? trackerMoodFor(String activityId, MoodPhase phase) {
    for (var i = _moodChecks.length - 1; i >= 0; i--) {
      final check = _moodChecks[i];
      if (check.activityId == activityId && check.phase == phase) {
        return check.mood;
      }
    }
    return null;
  }

  /// Saves (or updates) a before/after mood for one activity.
  Future<void> setTrackerMood({
    required String activityId,
    required String hobbyId,
    int? day,
    required String activityLabel,
    required MoodPhase phase,
    required TrackerMood mood,
  }) async {
    final now = DateTime.now();
    final index = _moodChecks.lastIndexWhere(
      (check) => check.activityId == activityId && check.phase == phase,
    );
    if (index >= 0) {
      _moodChecks[index] = _moodChecks[index].copyWith(
        mood: mood,
        createdAt: now,
        activityLabel: activityLabel,
      );
    } else {
      _moodChecks.add(
        MoodCheckIn(
          activityId: activityId,
          hobbyId: hobbyId,
          day: day,
          activityLabel: activityLabel,
          phase: phase,
          mood: mood,
          createdAt: now,
        ),
      );
    }
    notifyListeners();
    await _prefs.setString(
      _kMoodTracker,
      jsonEncode(_moodChecks.map((check) => check.toJson()).toList()),
    );
  }

  int happyCountFor(String hobbyId) =>
      _entries.where((e) => e.hobbyId == hobbyId && e.mood.isPositive).length;

  /// A simple "does this make me feel good?" score for a hobby.
  int feelScore(String hobbyId) {
    var score = 0;
    for (final entry in _entries.where((e) => e.hobbyId == hobbyId)) {
      if (entry.mood.isPositive) score += 1;
      if (entry.mood == Mood.meh) score -= 1;
      if (entry.wouldRepeat == true) score += 2;
      if (entry.wouldRepeat == false) score -= 2;
    }
    return score;
  }

  /// The hobby with the strongest positive feeling so far, if any.
  Hobby? get feelGoodHobby {
    Hobby? best;
    var bestScore = 0;
    for (final hobby in kHobbies) {
      final score = feelScore(hobby.id);
      if (score > bestScore) {
        best = hobby;
        bestScore = score;
      }
    }
    return best;
  }

  // -------------------------------------------------------------- Gallery

  List<SavedArtwork> get _activeGallery =>
      _galleriesByProfile.putIfAbsent(_activeProfileId, () => []);

  /// The active profile's saved artworks, newest first.
  List<SavedArtwork> get gallery {
    final list = List<SavedArtwork>.from(_activeGallery);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(list);
  }

  /// Saves a drawing as a brand-new gallery artwork for the active profile.
  ///
  /// Every call appends a new artwork with a unique id and title, so older
  /// drawings are never replaced or overwritten.
  Future<SavedArtwork> saveDrawing({
    required List<DrawingStroke> strokes,
    required Size canvasSize,
  }) async {
    if (strokes.isEmpty || canvasSize.isEmpty) {
      throw StateError('There is nothing to save yet.');
    }

    final profileId = _activeProfileId;
    final gallery = _galleriesByProfile.putIfAbsent(profileId, () => []);
    final counters = _countersByProfile.putIfAbsent(
      profileId,
      () => _ArtCounters(),
    );
    final previousCounter = counters.drawing;
    final newCounter = previousCounter + 1;
    final now = DateTime.now();
    final artwork = SavedArtwork(
      id: 'art-$profileId-${now.microsecondsSinceEpoch}-drawing-$newCounter',
      kind: 'drawing',
      title: 'Drawing #$newCounter',
      createdAt: now,
      aspectRatio: (canvasSize.width / canvasSize.height).clamp(0.4, 4.0),
      strokes: [
        for (final stroke in strokes)
          SavedStroke(
            points: [
              for (final p in stroke.points)
                Offset(
                  (p.dx / canvasSize.width).clamp(0.0, 1.0),
                  (p.dy / canvasSize.height).clamp(0.0, 1.0),
                ),
            ],
            colorValue: stroke.color.toARGB32(),
            width: stroke.width / canvasSize.width,
            tool: stroke.tool.name,
          ),
      ],
    );

    gallery.add(artwork);
    counters.drawing = newCounter;
    notifyListeners();

    try {
      await _persistGalleryFor(profileId);
      await _prefs.setInt(_artCounterKey(profileId), counters.drawing);
    } catch (_) {
      // Roll back so the gallery never shows something that wasn't stored.
      gallery.remove(artwork);
      counters.drawing = previousCounter;
      notifyListeners();
      rethrow;
    }

    return artwork;
  }

  /// Saves a finished mandala as a brand-new gallery artwork for the active
  /// profile.
  ///
  /// Every call appends a separate mandala with a unique id and title, so
  /// earlier mandalas (and drawings) are never replaced or overwritten.
  Future<SavedArtwork> saveMandala({
    required String designId,
    required Map<int, Color> fills,
  }) async {
    if (fills.isEmpty) {
      throw StateError('Colour at least one part before saving.');
    }

    final profileId = _activeProfileId;
    final gallery = _galleriesByProfile.putIfAbsent(profileId, () => []);
    final counters = _countersByProfile.putIfAbsent(
      profileId,
      () => _ArtCounters(),
    );
    final previousCounter = counters.mandala;
    final newCounter = previousCounter + 1;
    final now = DateTime.now();
    final artwork = SavedArtwork(
      id: 'art-$profileId-${now.microsecondsSinceEpoch}-mandala-$newCounter',
      kind: 'mandala',
      title: 'Mandala #$newCounter',
      createdAt: now,
      aspectRatio: 1,
      designId: designId,
      fills: {
        for (final entry in fills.entries) entry.key: entry.value.toARGB32(),
      },
    );

    gallery.add(artwork);
    counters.mandala = newCounter;
    notifyListeners();

    try {
      await _persistGalleryFor(profileId);
      await _prefs.setInt(_mandalaCounterKey(profileId), counters.mandala);
    } catch (_) {
      gallery.remove(artwork);
      counters.mandala = previousCounter;
      notifyListeners();
      rethrow;
    }

    return artwork;
  }

  /// Saves a makeup look as a brand-new gallery artwork for the active profile.
  ///
  /// Every call appends a separate look with a unique id and title, so
  /// earlier makeup looks (and drawings/mandalas) are never replaced.
  Future<SavedArtwork> saveMakeup({required Map<String, Color> makeup}) async {
    if (makeup.isEmpty) {
      throw StateError('Try at least one makeup colour before saving.');
    }

    final profileId = _activeProfileId;
    final gallery = _galleriesByProfile.putIfAbsent(profileId, () => []);
    final counters = _countersByProfile.putIfAbsent(
      profileId,
      () => _ArtCounters(),
    );
    final previousCounter = counters.makeup;
    final newCounter = previousCounter + 1;
    final now = DateTime.now();
    final artwork = SavedArtwork(
      id: 'art-$profileId-${now.microsecondsSinceEpoch}-makeup-$newCounter',
      kind: 'makeup',
      title: 'Makeup Look #$newCounter',
      createdAt: now,
      aspectRatio: 1,
      makeup: {
        for (final entry in makeup.entries) entry.key: entry.value.toARGB32(),
      },
    );

    gallery.add(artwork);
    counters.makeup = newCounter;
    notifyListeners();

    try {
      await _persistGalleryFor(profileId);
      await _prefs.setInt(_makeupCounterKey(profileId), counters.makeup);
    } catch (_) {
      gallery.remove(artwork);
      counters.makeup = previousCounter;
      notifyListeners();
      rethrow;
    }

    return artwork;
  }

  /// Saves a Dream Room, Garden or Cute Pet scene as a brand-new artwork for
  /// the active profile. Earlier saved scenes are never overwritten.
  Future<SavedArtwork> saveCreatorArtwork({
    required String kind,
    required List<String> scene,
    required String themeName,
  }) async {
    const allowed = {'dream_room', 'garden', 'pet'};
    if (!allowed.contains(kind)) {
      throw StateError('Unknown creator studio: $kind');
    }
    if (scene.isEmpty) {
      throw StateError('Add at least one item before saving.');
    }

    final profileId = _activeProfileId;
    final gallery = _galleriesByProfile.putIfAbsent(profileId, () => []);
    final counters = _countersByProfile.putIfAbsent(
      profileId,
      () => _ArtCounters(),
    );
    final previousCounter = counters.extra[kind] ?? 0;
    final newCounter = previousCounter + 1;
    final now = DateTime.now();
    final prefix = switch (kind) {
      'dream_room' => 'Dream Room',
      'garden' => 'Garden',
      _ => 'Cute Pet',
    };
    final artwork = SavedArtwork(
      id: 'art-$profileId-${now.microsecondsSinceEpoch}-$kind-$newCounter',
      kind: kind,
      title: '$prefix #$newCounter',
      createdAt: now,
      aspectRatio: 1,
      scene: List<String>.unmodifiable(scene),
      sceneTheme: themeName,
    );

    gallery.add(artwork);
    counters.extra[kind] = newCounter;
    notifyListeners();

    try {
      await _persistGalleryFor(profileId);
      await _prefs.setInt(_extraCounterKey(profileId, kind), newCounter);
    } catch (_) {
      gallery.remove(artwork);
      counters.extra[kind] = previousCounter;
      notifyListeners();
      rethrow;
    }

    return artwork;
  }

  Future<void> _persistGalleryFor(String profileId) {
    final gallery = _galleriesByProfile[profileId] ?? const <SavedArtwork>[];
    return _prefs.setString(
      _galleryKey(profileId),
      jsonEncode(gallery.map((a) => a.toJson()).toList()),
    );
  }

  /// Deletes one artwork from the active profile when the user explicitly asks.
  Future<void> deleteArtwork(String id) async {
    final profileId = _activeProfileId;
    final gallery = _galleriesByProfile.putIfAbsent(profileId, () => []);
    final before = gallery.length;
    gallery.removeWhere((a) => a.id == id);
    if (gallery.length == before) return;
    notifyListeners();
    await _persistGalleryFor(profileId);
  }
}
