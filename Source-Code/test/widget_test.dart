import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/app.dart';
import 'package:hobby_hunt/data/daily_designs.dart';
import 'package:hobby_hunt/data/hobbies.dart';
import 'package:hobby_hunt/data/hobby_quizzes.dart';
import 'package:hobby_hunt/models/drawing.dart';
import 'package:hobby_hunt/models/mood_entry.dart';
import 'package:hobby_hunt/models/mood_tracker.dart';
import 'package:hobby_hunt/screens/day_screen.dart';
import 'package:hobby_hunt/screens/drawing_studio_screen.dart';
import 'package:hobby_hunt/screens/gallery_screen.dart';
import 'package:hobby_hunt/screens/hobby_detail_screen.dart';
import 'package:hobby_hunt/screens/journal_screen.dart';
import 'package:hobby_hunt/screens/makeup_studio_screen.dart';
import 'package:hobby_hunt/screens/creator_studio_screen.dart';
import 'package:hobby_hunt/screens/mandala_studio_screen.dart';
import 'package:hobby_hunt/screens/progress_screen.dart';
import 'package:hobby_hunt/screens/quiz_screen.dart';
import 'package:hobby_hunt/state/app_scope.dart';
import 'package:hobby_hunt/state/app_state.dart';
import 'package:hobby_hunt/theme/app_theme.dart';
import 'package:hobby_hunt/theme/draw_colors.dart';
import 'package:hobby_hunt/utils/artwork_exporter.dart';
import 'package:hobby_hunt/widgets/mandala_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> completeHobbyQuiz(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.tap(find.byKey(const Key('hobby-quiz-option-0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('hobby-quiz-next')));
    await tester.pumpAndSettle();
  }
}

Future<AppState> buildState([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return AppState(prefs);
}

Widget studioApp(AppState state, Widget home) {
  return AppScope(
    state: state,
    child: MaterialApp(theme: AppTheme.light(), home: home),
  );
}

void useSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void useTallSurface(WidgetTester tester) =>
    useSurface(tester, const Size(800, 1200));

Future<void> pressCtrlS(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

Future<void> dismissActivityCompleted(WidgetTester tester) async {
  final keep = find.byKey(const Key('activity-completed-keep'));
  expect(find.byKey(const Key('activity-completed-dialog')), findsOneWidget);
  await tester.tap(keep);
  await tester.pumpAndSettle();
}

Future<void> skipQuiz(WidgetTester tester, String skipKey) async {
  final skip = find.byKey(Key(skipKey));
  expect(skip, findsOneWidget);
  await tester.tap(skip);
  await tester.pumpAndSettle();
  await dismissActivityCompleted(tester);
}

Future<void> skipDrawingQuiz(WidgetTester tester) =>
    skipQuiz(tester, 'drawing-quiz-skip');

Future<void> skipMandalaQuiz(WidgetTester tester) =>
    skipQuiz(tester, 'mandala-quiz-skip');

Future<void> skipMakeupQuiz(WidgetTester tester) =>
    skipQuiz(tester, 'makeup-quiz-skip');

void main() {
  group('hobbies data', () {
    test('has six hobbies with 7-day challenges and starter lists', () {
      expect(kHobbies.length, 6);
      expect(kHobbies.map((h) => h.name).toList(), [
        'Drawing',
        'Mandala Art',
        'Makeup Artist',
        'Dream Room Designer',
        'Garden Creator',
        'Cute Pet Creator',
      ]);
      for (final hobby in kHobbies) {
        expect(hobby.days.length, 7);
        expect(hobby.days.map((d) => d.day).toList(), [1, 2, 3, 4, 5, 6, 7]);
        expect(hobby.starterItems, isNotEmpty);
        expect(hobby.days.every((d) => d.steps.isNotEmpty), isTrue);
      }
    });
  });

  group('mandala designs', () {
    test('every design has clickable regions and a unique id', () {
      expect(kMandalaDesigns.length, 4);
      expect(kMandalaDesigns.map((d) => d.id).toSet().length, 4);
      for (final design in kMandalaDesigns) {
        final regions = buildMandalaRegions(
          design.id,
          const Offset(200, 200),
          180,
        );
        expect(regions.length, greaterThan(20));
        expect(regions.first.path.contains(const Offset(200, 200)), isTrue);
        expect(mandalaRegionCount(design.id), regions.length);
      }
    });
  });

  group('makeup face hit testing', () {
    test('lips, eyeshadow and blush areas map to the right feature', () {
      const size = Size(400, 400);
      const c = Offset(200, 200);
      const r = 200 * 0.86; // 172
      expect(
        makeupFeatureAt(c + const Offset(0, 0.41) * r, size),
        MakeupFeature.lips,
      );
      expect(
        makeupFeatureAt(c + const Offset(-0.29, -0.14) * r, size),
        MakeupFeature.eyeshadow,
      );
      expect(
        makeupFeatureAt(c + const Offset(0.37, 0.14) * r, size),
        MakeupFeature.blush,
      );
      // Forehead is not a makeup feature.
      expect(makeupFeatureAt(c + const Offset(0, -0.6) * r, size), isNull);
    });
  });

  group('AppState', () {
    test(
      'keeps every saved drawing and mandala separately (never replaces)',
      () async {
        final state = await buildState();

        final drawing1 = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        final drawing2 = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(20, 20), Offset(60, 40)],
              color: kPalette[7],
              width: 3,
              tool: DrawTool.pencil,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        final mandala1 = await state.saveMandala(
          designId: 'lotus',
          fills: {0: kPalette[2]},
        );
        final mandala2 = await state.saveMandala(
          designId: 'lotus',
          fills: {0: kPalette[9], 1: kPalette[2]},
        );

        expect(state.gallery.length, 4);
        expect({drawing1.id, drawing2.id, mandala1.id, mandala2.id}.length, 4);
        expect(state.gallery.map((a) => a.title).toSet(), {
          'Drawing #1',
          'Drawing #2',
          'Mandala #1',
          'Mandala #2',
        });
        expect(mandala1.kind, 'mandala');
        expect(mandala1.fills, {0: kPalette[2].toARGB32()});

        // Old artwork stays untouched after newer saves.
        final old = state.gallery.firstWhere((a) => a.id == mandala1.id);
        expect(old.fills.length, 1);
        expect(old.designId, 'lotus');

        // Everything survives a reload from storage.
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 4);
        final reloadedMandala = reloaded.gallery.firstWhere(
          (a) => a.id == mandala2.id,
        );
        expect(reloadedMandala.fills.length, 2);
        expect(reloadedMandala.fills[0], kPalette[9].toARGB32());
      },
    );

    test(
      'mood logs and challenge days persist and pick a feel-good hobby',
      () async {
        final state = await buildState();
        await state.setDayDone('mandala', 1, true);
        expect(state.doneCount(kHobbies[1]), 1);

        await state.addEntry(
          MoodEntry(
            hobbyId: 'mandala',
            day: 1,
            mood: Mood.calm,
            wouldRepeat: true,
            note: 'So relaxing',
            createdAt: DateTime.now(),
          ),
        );

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.isDayDone('mandala', 1), isTrue);
        expect(reloaded.entries.length, 1);
        expect(reloaded.entries.first.note, 'So relaxing');
        expect(reloaded.feelGoodHobby?.id, 'mandala');
      },
    );
  });

  group('Home, quiz and challenges', () {
    testWidgets('home shows the three hobbies and opens the Drawing detail', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(HobbyHuntApp(state: state));

      expect(find.text('Drawing'), findsOneWidget);
      expect(find.text('Mandala Art'), findsOneWidget);
      expect(find.text('Makeup Artist'), findsOneWidget);

      await tester.tap(find.text('Drawing'));
      await tester.pumpAndSettle();
      expect(find.text('Cheap starter list'), findsOneWidget);
      expect(find.text('7-day beginner challenge'), findsOneWidget);

      await tester.tap(find.text('Open Drawing Studio'));
      await tester.pumpAndSettle();
      expect(find.text('Drawing Studio'), findsOneWidget);
    });

    testWidgets('vibe quiz suggests a hobby and remembers the pick', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(HobbyHuntApp(state: state));

      await tester.tap(find.text('Not sure what to try?'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('quiz-hub')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('quiz-pick-vibe')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('quiz-pick-vibe')));
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('quiz-option-1')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('quiz-next')));
        await tester.pumpAndSettle();
      }

      expect(state.quizHobbyId, 'mandala');
      expect(find.text('YOUR HOBBY MATCH'), findsOneWidget);
      expect(find.byKey(const Key('quiz-start-hobby')), findsOneWidget);
    });

    testWidgets('finishing a day logs a mood and updates the journal', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      final hobby = kHobbies.first;
      final day = hobby.days.first;
      await tester.pumpWidget(
        studioApp(state, DayScreen(hobby: hobby, day: day)),
      );

      await tester.tap(find.byKey(const Key('day-done-button')));
      await tester.pumpAndSettle();
      expect(find.text('How did that feel?'), findsOneWidget);

      await tester.tap(find.text('Proud'));
      await tester.pump();
      await tester.tap(find.text('Yes! 😊'));
      await tester.pump();
      await tester.tap(find.text('Save to my journal'));
      await tester.pumpAndSettle();

      expect(state.isDayDone('drawing', 1), isTrue);
      expect(state.entries.length, 1);
      expect(state.entries.first.mood, Mood.proud);
      expect(state.entries.first.wouldRepeat, isTrue);
      expect(state.feelGoodHobby?.id, 'drawing');

      await tester.pumpWidget(
        studioApp(state, Scaffold(body: JournalScreen(onExplore: () {}))),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Drawing suits you'), findsOneWidget);
      expect(find.textContaining('Proud'), findsWidgets);
    });
  });

  group('Drawing Studio', () {
    testWidgets(
      'all tools work: pencil, brush, colours, size, eraser, undo and save',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));

        final canvas = find.byKey(const Key('drawing-canvas'));
        expect(find.text('Pencil size'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('save-button')))
              .onPressed,
          isNull,
        );

        // Pencil stroke
        await tester.drag(canvas, const Offset(80, 40));
        await tester.pump();

        // Brush + colour + size slider
        await tester.tap(find.byKey(const Key('tool-brush')));
        await tester.pump();
        expect(find.text('Brush size'), findsOneWidget);
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        await tester.drag(
          find.byKey(const Key('size-slider')),
          const Offset(60, 0),
        );
        await tester.pump();
        await tester.drag(canvas, const Offset(-60, 50));
        await tester.pump();

        // Eraser
        await tester.tap(find.byKey(const Key('tool-eraser')));
        await tester.pump();
        expect(find.text('Eraser size'), findsOneWidget);
        await tester.drag(canvas, const Offset(20, 10));
        await tester.pump();

        // Picking a colour while erasing switches back to the last drawing tool.
        await tester.tap(find.byKey(const Key('swatch-6')));
        await tester.pump();
        expect(find.text('Brush size'), findsOneWidget);

        // Undo removes the last stroke (the eraser stroke).
        await tester.tap(find.byKey(const Key('undo-button')));
        await tester.pump();

        // Save to My Gallery, then skip the friendly drawing quiz.
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 1);
        final saved = state.gallery.first;
        expect(saved.kind, 'drawing');
        expect(saved.title, 'Drawing #1');
        expect(saved.strokes.map((s) => s.tool).toList(), ['pencil', 'brush']);
        expect(saved.strokes[1].colorValue, kPalette[2].toARGB32());
        await skipDrawingQuiz(tester);

        // Saving again adds a new artwork and never replaces the first.
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 2);
        expect(state.gallery.map((a) => a.id).toSet().length, 2);
        expect(state.gallery.any((a) => a.id == saved.id), isTrue);
        await skipDrawingQuiz(tester);
      },
    );

    testWidgets('custom colour picker chooses a colour for the brush', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));

      await tester.tap(find.byKey(const Key('custom-colour-button')));
      await tester.pumpAndSettle();
      expect(find.text('Pick a colour'), findsOneWidget);

      await tester.drag(
        find.byKey(const Key('saturation-slider')),
        const Offset(-100, 0),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('use-colour-button')));
      await tester.pumpAndSettle();

      final canvas = find.byKey(const Key('drawing-canvas'));
      await tester.drag(canvas, const Offset(70, 30));
      await tester.pump();
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await skipDrawingQuiz(tester);

      expect(state.gallery.length, 1);
      // The saved stroke is a pencil stroke with the picked custom colour.
      final stroke = state.gallery.first.strokes.first;
      expect(stroke.tool, 'pencil');
      expect(kPalette.contains(Color(stroke.colorValue)), isFalse);
    });

    testWidgets(
      'New drawing opens a fresh blank canvas and keeps every saved drawing safe',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));

        final canvas = find.byKey(const Key('drawing-canvas'));
        await tester.drag(canvas, const Offset(80, 40));
        await tester.pump();
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        await skipDrawingQuiz(tester);
        final saved = state.gallery.single;

        // Start something new without saving, then tap New drawing.
        await tester.tap(find.byKey(const Key('tool-brush')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-4')));
        await tester.pump();
        await tester.drag(canvas, const Offset(-60, 30));
        await tester.pump();

        await tester.tap(find.byKey(const Key('new-drawing-button')));
        await tester.pumpAndSettle();
        expect(find.text('Start a new drawing?'), findsOneWidget);

        // Keep drawing cancels and leaves the current work on the canvas.
        await tester.tap(find.text('Keep drawing'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('save-button')))
              .onPressed,
          isNotNull,
        );
        expect(find.text('Brush size'), findsOneWidget);

        // Confirming opens a fresh blank canvas with default tools.
        await tester.tap(find.byKey(const Key('new-drawing-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-new-drawing-button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Fresh blank canvas ready ✨ Your old drawings are safe.'),
          findsOneWidget,
        );
        expect(find.text('Pencil size'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('save-button')))
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<IconButton>(find.byKey(const Key('undo-button')))
              .onPressed,
          isNull,
        );

        // The new canvas can be drawn on and saved as a separate drawing.
        await tester.drag(canvas, const Offset(50, 20));
        await tester.pump();
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        await skipDrawingQuiz(tester);

        expect(state.gallery.length, 2);
        expect(state.gallery.first.title, 'Drawing #2');
        expect(state.gallery.first.strokes.length, 1);
        final kept = state.gallery.firstWhere((a) => a.id == saved.id);
        expect(kept.title, 'Drawing #1');
        expect(kept.strokes.length, 1);

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        expect(
          reloaded.gallery.firstWhere((a) => a.id == saved.id).strokes.length,
          1,
        );
      },
    );
  });

  group('Mandala Studio', () {
    testWidgets(
      'fills regions by click, switches designs, undoes and saves each mandala separately',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));

        final lotusTotal = mandalaRegionCount('lotus');
        expect(find.text('0 / $lotusTotal filled'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const Key('mandala-save-button')),
              )
              .onPressed,
          isNull,
        );

        // Pick red and click the centre region.
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        final canvas = find.byKey(const Key('mandala-canvas'));
        await tester.tapAt(tester.getCenter(canvas));
        await tester.pump();
        expect(find.text('1 / $lotusTotal filled'), findsOneWidget);

        // Undo goes back to empty.
        await tester.tap(find.byKey(const Key('mandala-undo-button')));
        await tester.pump();
        expect(find.text('0 / $lotusTotal filled'), findsOneWidget);

        // Fill again and save.
        await tester.tapAt(tester.getCenter(canvas));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 1);
        final firstSaved = state.gallery.first;
        expect(firstSaved.kind, 'mandala');
        expect(firstSaved.designId, 'lotus');
        expect(firstSaved.fills[0], kPalette[2].toARGB32());
        expect(firstSaved.title, 'Mandala #1');
        await skipMandalaQuiz(tester);

        // Saving the same mandala again stores a separate second artwork.
        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 2);
        expect(state.gallery.map((a) => a.id).toSet().length, 2);
        expect(state.gallery.map((a) => a.title).toSet(), {
          'Mandala #1',
          'Mandala #2',
        });
        expect(state.gallery.any((a) => a.id == firstSaved.id), isTrue);
        await skipMandalaQuiz(tester);

        // Switch to Sunburst and fill + save it.
        await tester.tap(find.byKey(const Key('mandala-design-sunburst')));
        await tester.pump();
        final sunburstTotal = mandalaRegionCount('sunburst');
        expect(find.text('0 / $sunburstTotal filled'), findsOneWidget);
        await tester.tapAt(tester.getCenter(canvas));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 3);
        expect(state.gallery.first.designId, 'sunburst');
        expect(state.gallery.first.title, 'Mandala #3');
        await skipMandalaQuiz(tester);

        // Switching back keeps the Lotus fill untouched.
        await tester.tap(find.byKey(const Key('mandala-design-lotus')));
        await tester.pump();
        expect(find.text('1 / $lotusTotal filled'), findsOneWidget);

        // Everything survives a reload.
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 3);
        expect(reloaded.gallery.where((a) => a.kind == 'mandala').length, 3);
      },
    );

    testWidgets(
      'New mandala opens a different blank design every time and keeps old saved mandalas safe',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));

        final canvas = find.byKey(const Key('mandala-canvas'));
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        await tester.tapAt(tester.getCenter(canvas));
        await tester.pump();
        expect(
          find.text('1 / ${mandalaRegionCount('lotus')} filled'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();
        await skipMandalaQuiz(tester);
        final saved = state.gallery.single;

        // New mandala asks first; cancelling keeps the current colours.
        await tester.tap(find.byKey(const Key('new-mandala-button')));
        await tester.pumpAndSettle();
        expect(find.text('Start a new mandala?'), findsOneWidget);
        await tester.tap(find.text('Keep colouring'));
        await tester.pumpAndSettle();
        expect(
          find.text('1 / ${mandalaRegionCount('lotus')} filled'),
          findsOneWidget,
        );

        // Confirming opens the next design with a fresh blank canvas.
        await tester.tap(find.byKey(const Key('new-mandala-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-new-mandala-button')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Fresh Sunburst mandala ready ✨ Your old mandalas are safe.',
          ),
          findsOneWidget,
        );
        expect(
          find.text('0 / ${mandalaRegionCount('sunburst')} filled'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const Key('mandala-save-button')),
              )
              .onPressed,
          isNull,
        );

        // Fill and save the new design as a separate artwork.
        await tester.tapAt(tester.getCenter(canvas));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();
        await skipMandalaQuiz(tester);
        expect(state.gallery.length, 2);
        expect(state.gallery.first.title, 'Mandala #2');
        expect(state.gallery.first.designId, 'sunburst');
        final old = state.gallery.firstWhere((a) => a.id == saved.id);
        expect(old.title, 'Mandala #1');
        expect(old.designId, 'lotus');
        expect(old.fills, {0: kPalette[2].toARGB32()});

        // Another New mandala opens a different design again (Flower Garden).
        await tester.tap(find.byKey(const Key('new-mandala-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-new-mandala-button')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Fresh Flower Garden mandala ready ✨ Your old mandalas are safe.',
          ),
          findsOneWidget,
        );
        expect(
          find.text('0 / ${mandalaRegionCount('garden')} filled'),
          findsOneWidget,
        );

        // Old saved mandalas survive and remain unchanged after a reload.
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        expect(reloaded.gallery.firstWhere((a) => a.id == saved.id).fills, {
          0: kPalette[2].toARGB32(),
        });
      },
    );
  });

  group('Makeup Studio', () {
    testWidgets(
      'applies lipstick, eyeshadow and blush, supports quick looks, reset and saving every look separately',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MakeupStudioScreen()));

        expect(find.byKey(const Key('applied-lips')), findsNothing);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('makeup-save-button')))
              .onPressed,
          isNull,
        );

        // Tapping a cheek on the face selects Blush, then a colour applies it.
        final canvas = find.byKey(const Key('makeup-canvas'));
        final center = tester.getCenter(canvas);
        final r = tester.getSize(canvas).shortestSide / 2 * 0.86;
        await tester.tapAt(center + Offset(0.37 * r, 0.14 * r));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-10')));
        await tester.pump();
        expect(find.byKey(const Key('applied-blush')), findsOneWidget);
        expect(find.byKey(const Key('applied-lips')), findsNothing);

        // Lips
        await tester.tap(find.byKey(const Key('feature-lips')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        expect(find.byKey(const Key('applied-lips')), findsOneWidget);

        // Eyeshadow
        await tester.tap(find.byKey(const Key('feature-eyeshadow')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-9')));
        await tester.pump();
        expect(find.byKey(const Key('applied-eyeshadow')), findsOneWidget);

        // Reset clears the look.
        await tester.tap(find.byKey(const Key('reset-look-button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('applied-lips')), findsNothing);
        expect(find.byKey(const Key('applied-eyeshadow')), findsNothing);
        expect(find.byKey(const Key('applied-blush')), findsNothing);

        // A quick look applies all three features.
        await tester.tap(find.byKey(const Key('look-party')));
        await tester.pump();
        expect(find.byKey(const Key('applied-lips')), findsOneWidget);
        expect(find.byKey(const Key('applied-eyeshadow')), findsOneWidget);
        expect(find.byKey(const Key('applied-blush')), findsOneWidget);

        // Save the Party look as its own gallery artwork.
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 1);
        final party = state.gallery.first;
        final partyLook = kMakeupLooks.firstWhere((l) => l.id == 'party');
        expect(party.kind, 'makeup');
        expect(party.title, 'Makeup Look #1');
        expect(party.makeup['lips'], partyLook.lips.toARGB32());
        expect(party.makeup['eyeshadow'], partyLook.eyeshadow.toARGB32());
        expect(party.makeup['blush'], partyLook.blush.toARGB32());
        await skipMakeupQuiz(tester);

        // Saving the same look again stores a separate second artwork.
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 2);
        expect(state.gallery.map((a) => a.id).toSet().length, 2);
        expect(state.gallery.map((a) => a.title).toSet(), {
          'Makeup Look #1',
          'Makeup Look #2',
        });
        expect(state.gallery.any((a) => a.id == party.id), isTrue);
        await skipMakeupQuiz(tester);

        // Change to the Bold look and save it as a third artwork.
        await tester.tap(find.byKey(const Key('look-bold')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 3);
        expect(state.gallery.first.title, 'Makeup Look #3');
        final boldLook = kMakeupLooks.firstWhere((l) => l.id == 'bold');
        expect(state.gallery.first.makeup['lips'], boldLook.lips.toARGB32());
        await skipMakeupQuiz(tester);

        // Earlier looks stay untouched and everything survives a reload.
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 3);
        expect(reloaded.gallery.where((a) => a.kind == 'makeup').length, 3);
        final reloadedParty = reloaded.gallery.firstWhere(
          (a) => a.id == party.id,
        );
        expect(reloadedParty.makeup['lips'], partyLook.lips.toARGB32());
        expect(reloadedParty.makeup.length, 3);
      },
    );

    testWidgets(
      'New makeup opens a fresh face template and keeps previous makeup designs safe',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MakeupStudioScreen()));

        // Create and save a first look.
        await tester.tap(find.byKey(const Key('look-fresh')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        await skipMakeupQuiz(tester);
        final saved = state.gallery.single;
        final freshLook = kMakeupLooks.firstWhere((l) => l.id == 'fresh');

        // Start another look without saving, then tap New makeup.
        await tester.tap(find.byKey(const Key('feature-lips')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        expect(find.byKey(const Key('applied-lips')), findsOneWidget);

        await tester.tap(find.byKey(const Key('new-makeup-button')));
        await tester.pumpAndSettle();
        expect(find.text('Start a new makeup design?'), findsOneWidget);

        // Keep this look cancels and leaves the face untouched.
        await tester.tap(find.text('Keep this look'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('applied-lips')), findsOneWidget);

        // Confirming clears the face template for a brand-new design.
        await tester.tap(find.byKey(const Key('new-makeup-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-new-makeup-button')));
        await tester.pumpAndSettle();
        expect(
          find.text('Fresh face ready ✨ Your old makeup designs are safe.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('applied-lips')), findsNothing);
        expect(find.byKey(const Key('applied-eyeshadow')), findsNothing);
        expect(find.byKey(const Key('applied-blush')), findsNothing);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('makeup-save-button')))
              .onPressed,
          isNull,
        );

        // On an already blank face, New makeup opens fresh immediately.
        await tester.tap(find.byKey(const Key('new-makeup-button')));
        await tester.pumpAndSettle();
        expect(find.text('Start a new makeup design?'), findsNothing);
        expect(find.byKey(const Key('applied-lips')), findsNothing);

        // A brand-new design can be applied and saved as a separate artwork.
        await tester.tap(find.byKey(const Key('feature-eyeshadow')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-9')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        await skipMakeupQuiz(tester);

        expect(state.gallery.length, 2);
        expect(state.gallery.first.title, 'Makeup Look #2');
        expect(state.gallery.first.makeup, {
          'eyeshadow': kPalette[9].toARGB32(),
        });
        final old = state.gallery.firstWhere((a) => a.id == saved.id);
        expect(old.title, 'Makeup Look #1');
        expect(old.makeup['lips'], freshLook.lips.toARGB32());
        expect(old.makeup.length, 3);

        // Previous makeup designs survive a reload untouched.
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        final reloadedOld = reloaded.gallery.firstWhere(
          (a) => a.id == saved.id,
        );
        expect(reloadedOld.makeup['lips'], freshLook.lips.toARGB32());
        expect(reloadedOld.makeup.length, 3);
      },
    );
  });

  group('Ctrl + S shortcut', () {
    testWidgets(
      'saves the current drawing and keeps older drawings untouched',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));
        await tester.pump();

        final canvas = find.byKey(const Key('drawing-canvas'));
        await tester.drag(canvas, const Offset(80, 40));
        await tester.pump();

        // Ctrl + S saves the drawing that is on the canvas right now.
        await pressCtrlS(tester);
        expect(state.gallery.length, 1);
        final first = state.gallery.first;
        expect(first.kind, 'drawing');
        expect(first.title, 'Drawing #1');
        expect(first.strokes.length, 1);
        expect(first.strokes.first.colorValue, kPalette.first.toARGB32());
        await skipDrawingQuiz(tester);

        // Change the canvas: pick a new colour, add another stroke, then Ctrl + S.
        await tester.tap(find.byKey(const Key('swatch-4')));
        await tester.pump();
        await tester.drag(canvas, const Offset(-70, 60));
        await tester.pump();
        await pressCtrlS(tester);
        await skipDrawingQuiz(tester);

        expect(state.gallery.length, 2);
        expect(state.gallery.map((a) => a.id).toSet().length, 2);
        final second = state.gallery.firstWhere((a) => a.id != first.id);
        expect(second.title, 'Drawing #2');
        expect(second.strokes.length, 2);

        // The earlier saved drawing still has its original single stroke.
        final earlier = state.gallery.firstWhere((a) => a.id == first.id);
        expect(earlier.strokes.length, 1);
        expect(earlier.strokes.first.colorValue, kPalette.first.toARGB32());

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        expect(
          reloaded.gallery.firstWhere((a) => a.id == first.id).strokes.length,
          1,
        );
      },
    );

    testWidgets(
      'saves the current mandala and keeps older mandalas untouched',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));
        await tester.pump();

        final canvas = find.byKey(const Key('mandala-canvas'));
        final center = tester.getCenter(canvas);
        final size = tester.getSize(canvas);
        final radius = size.shortestSide / 2 * 0.93;

        // Fill the centre with red and save with Ctrl + S.
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        await tester.tapAt(center);
        await tester.pump();
        expect(
          find.text('1 / ${mandalaRegionCount('lotus')} filled'),
          findsOneWidget,
        );
        await pressCtrlS(tester);
        expect(state.gallery.length, 1);

        final first = state.gallery.first;
        expect(first.kind, 'mandala');
        expect(first.title, 'Mandala #1');
        expect(first.fills, {0: kPalette[2].toARGB32()});
        await skipMandalaQuiz(tester);

        // Add a second colour on a petal, then Ctrl + S again.
        await tester.tap(find.byKey(const Key('swatch-9')));
        await tester.pump();
        await tester.tapAt(center + Offset(0, -0.25 * radius));
        await tester.pump();
        expect(
          find.text('2 / ${mandalaRegionCount('lotus')} filled'),
          findsOneWidget,
        );
        await pressCtrlS(tester);
        await skipMandalaQuiz(tester);

        expect(state.gallery.length, 2);
        final second = state.gallery.firstWhere((a) => a.id != first.id);
        expect(second.title, 'Mandala #2');
        expect(second.fills.length, 2);

        // The first saved mandala still has only its original centre fill.
        final earlier = state.gallery.firstWhere((a) => a.id == first.id);
        expect(earlier.fills, {0: kPalette[2].toARGB32()});

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        expect(reloaded.gallery.firstWhere((a) => a.id == first.id).fills, {
          0: kPalette[2].toARGB32(),
        });
      },
    );

    testWidgets(
      'saves the current makeup look and keeps older looks untouched',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MakeupStudioScreen()));
        await tester.pump();

        // Lipstick only, then Ctrl + S.
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        await pressCtrlS(tester);
        expect(state.gallery.length, 1);

        final first = state.gallery.first;
        expect(first.kind, 'makeup');
        expect(first.title, 'Makeup Look #1');
        expect(first.makeup, {'lips': kPalette[2].toARGB32()});
        await skipMakeupQuiz(tester);

        // Add eyeshadow, then Ctrl + S again.
        await tester.tap(find.byKey(const Key('feature-eyeshadow')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('swatch-9')));
        await tester.pump();
        await pressCtrlS(tester);
        await skipMakeupQuiz(tester);

        expect(state.gallery.length, 2);
        final second = state.gallery.firstWhere((a) => a.id != first.id);
        expect(second.title, 'Makeup Look #2');
        expect(second.makeup, {
          'lips': kPalette[2].toARGB32(),
          'eyeshadow': kPalette[9].toARGB32(),
        });

        // The first saved look still has only lipstick.
        final earlier = state.gallery.firstWhere((a) => a.id == first.id);
        expect(earlier.makeup, {'lips': kPalette[2].toARGB32()});

        // Ctrl + S on an empty face does nothing and never changes old saves.
        await tester.tap(find.byKey(const Key('reset-look-button')));
        await tester.pumpAndSettle();
        await pressCtrlS(tester);
        expect(state.gallery.length, 2);
        expect(state.gallery.any((a) => a.id == first.id), isTrue);
        expect(state.gallery.any((a) => a.id == second.id), isTrue);

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        expect(reloaded.gallery.firstWhere((a) => a.id == first.id).makeup, {
          'lips': kPalette[2].toARGB32(),
        });
      },
    );
  });

  group('Old artwork side panel', () {
    testWidgets(
      'phone drawer shows old drawings beside new work and keeps the canvas after viewing',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final oldDrawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await state.saveMandala(designId: 'lotus', fills: {0: kPalette[9]});

        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));
        await tester.pumpAndSettle();

        // Start something new on the canvas.
        final canvas = find.byKey(const Key('drawing-canvas'));
        await tester.drag(canvas, const Offset(70, 40));
        await tester.pump();

        // Open the side panel from the AppBar.
        await tester.tap(find.byKey(const Key('history-panel-button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('history-panel-drawing')), findsOneWidget);
        expect(find.text('Old drawings'), findsOneWidget);
        expect(
          find.byKey(Key('history-item-${oldDrawing.id}')),
          findsOneWidget,
        );
        // Only drawings appear in the Drawing Studio panel.
        expect(find.text('Mandala #1'), findsNothing);

        // Tap the old artwork to view it.
        await tester.tap(find.byKey(Key('history-item-${oldDrawing.id}')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('kept safely in My Gallery'),
          findsOneWidget,
        );

        // Coming back keeps the new unsaved work on the canvas.
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('drawing-canvas')), findsOneWidget);
        expect(
          tester
              .widget<IconButton>(find.byKey(const Key('undo-button')))
              .onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      'every studio shows its own old artworks panel from the AppBar on phones',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await state.saveMandala(designId: 'sunburst', fills: {0: kPalette[9]});
        await state.saveMakeup(makeup: {'lips': kPalette[2]});

        Future<void> checkPanel(
          Widget screen,
          String kind,
          String header,
        ) async {
          await tester.pumpWidget(studioApp(state, screen));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('history-panel-button')));
          await tester.pumpAndSettle();
          expect(find.byKey(Key('history-panel-$kind')), findsOneWidget);
          expect(find.text(header), findsOneWidget);
          expect(
            find.byKey(
              Key(
                'history-item-${state.gallery.firstWhere((a) => a.kind == kind).id}',
              ),
            ),
            findsOneWidget,
          );
        }

        await checkPanel(
          const DrawingStudioScreen(),
          'drawing',
          'Old drawings',
        );
        await checkPanel(
          const MandalaStudioScreen(),
          'mandala',
          'Old mandalas',
        );
        await checkPanel(
          const MakeupStudioScreen(),
          'makeup',
          'Old makeup looks',
        );
      },
    );

    testWidgets(
      'wide screens dock the old artwork panel beside the canvas in all three studios',
      (tester) async {
        useSurface(tester, const Size(1400, 900));
        final state = await buildState();
        final oldDrawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        final oldMandala = await state.saveMandala(
          designId: 'garden',
          fills: {0: kPalette[9]},
        );
        final oldMakeup = await state.saveMakeup(
          makeup: {'lips': kPalette[2], 'blush': kPalette[10]},
        );

        // Drawing Studio: panel is docked, no drawer button needed.
        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('history-panel-drawing')), findsOneWidget);
        expect(find.byKey(const Key('history-panel-button')), findsNothing);
        expect(
          find.byKey(Key('history-item-${oldDrawing.id}')),
          findsOneWidget,
        );
        expect(find.byKey(Key('drawing-canvas')), findsOneWidget);

        // A new save appears in the side panel straight away while old ones stay.
        await tester.drag(
          find.byKey(const Key('drawing-canvas')),
          const Offset(60, 30),
        );
        await tester.pump();
        await pressCtrlS(tester);
        await skipDrawingQuiz(tester);
        expect(state.gallery.length, 4);
        expect(find.text('Drawing #2'), findsOneWidget);
        expect(
          find.byKey(Key('history-item-${oldDrawing.id}')),
          findsOneWidget,
        );

        // Mandala Studio panel.
        await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('history-panel-mandala')), findsOneWidget);
        expect(find.text('Old mandalas'), findsOneWidget);
        expect(
          find.byKey(Key('history-item-${oldMandala.id}')),
          findsOneWidget,
        );
        expect(find.text('Drawing #1'), findsNothing);

        // Makeup Studio panel.
        await tester.pumpWidget(studioApp(state, const MakeupStudioScreen()));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('history-panel-makeup')), findsOneWidget);
        expect(find.text('Old makeup looks'), findsOneWidget);
        expect(find.byKey(Key('history-item-${oldMakeup.id}')), findsOneWidget);
        expect(find.text('Mandala #1'), findsNothing);

        // Tapping an old look opens it for viewing.
        await tester.tap(find.byKey(Key('history-item-${oldMakeup.id}')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('kept safely in My Gallery'),
          findsOneWidget,
        );
      },
    );
  });

  group('My Gallery', () {
    testWidgets(
      'shows thumbnails, saved dates and filters for drawings, mandalas and makeup looks',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final drawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await state.saveMandala(designId: 'lotus', fills: {0: kPalette[9]});
        final makeup = await state.saveMakeup(
          makeup: {'lips': kPalette[2], 'eyeshadow': kPalette[9]},
        );

        final reloaded = AppState(await SharedPreferences.getInstance());
        await tester.pumpWidget(HobbyHuntApp(state: reloaded));
        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();

        // Every artwork has its thumbnail card and a saved date.
        expect(find.byKey(Key('gallery-tile-${drawing.id}')), findsOneWidget);
        expect(find.byKey(Key('gallery-date-${drawing.id}')), findsOneWidget);
        expect(find.byKey(Key('gallery-date-${makeup.id}')), findsOneWidget);
        expect(find.text('Drawing #1'), findsOneWidget);
        expect(find.text('Mandala #1'), findsOneWidget);
        expect(find.text('Makeup Look #1'), findsOneWidget);

        // Filter to mandalas only.
        await tester.tap(find.byKey(const Key('gallery-filter-mandala')));
        await tester.pumpAndSettle();
        expect(find.text('Mandala #1'), findsOneWidget);
        expect(find.text('Drawing #1'), findsNothing);
        expect(find.text('Makeup Look #1'), findsNothing);

        // Filter to drawings only.
        await tester.tap(find.byKey(const Key('gallery-filter-drawing')));
        await tester.pumpAndSettle();
        expect(find.text('Drawing #1'), findsOneWidget);
        expect(find.text('Mandala #1'), findsNothing);
        expect(find.text('Makeup Look #1'), findsNothing);

        // Filter to makeup only.
        await tester.tap(find.byKey(const Key('gallery-filter-makeup')));
        await tester.pumpAndSettle();
        expect(find.text('Makeup Look #1'), findsOneWidget);
        expect(find.text('Drawing #1'), findsNothing);
        expect(find.text('Mandala #1'), findsNothing);

        // Back to all artwork.
        await tester.tap(find.byKey(const Key('gallery-filter-all')));
        await tester.pumpAndSettle();
        expect(find.text('Drawing #1'), findsOneWidget);
        expect(find.text('Mandala #1'), findsOneWidget);
        expect(find.text('Makeup Look #1'), findsOneWidget);
      },
    );

    testWidgets(
      'shows saved drawings, mandalas and makeup looks after reload and opens them',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await state.saveMandala(designId: 'star', fills: {0: kPalette[9]});
        await state.saveMakeup(
          makeup: {
            'lips': kPalette[2],
            'eyeshadow': kPalette[9],
            'blush': kPalette[10],
          },
        );

        final reloaded = AppState(await SharedPreferences.getInstance());
        await tester.pumpWidget(HobbyHuntApp(state: reloaded));

        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();
        expect(find.text('My Gallery'), findsOneWidget);
        expect(find.text('Drawing #1'), findsOneWidget);
        expect(find.text('Mandala #1'), findsOneWidget);
        expect(find.text('Makeup Look #1'), findsOneWidget);

        await tester.tap(find.text('Mandala #1'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('kept safely in My Gallery'),
          findsOneWidget,
        );

        // Back to the gallery and open the drawing.
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Drawing #1'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Drawing #1'), findsWidgets);
        expect(
          find.textContaining('kept safely in My Gallery'),
          findsOneWidget,
        );

        // Back again and open the saved makeup look.
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Makeup Look #1'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Makeup Look #1'), findsWidgets);
        expect(
          find.textContaining('kept safely in My Gallery'),
          findsOneWidget,
        );
      },
    );
  });

  group('Mood tracker', () {
    test(
      'stores before and after moods for an activity and persists',
      () async {
        final state = await buildState();
        expect(state.trackerMoodFor('drawing:day:1', MoodPhase.before), isNull);
        expect(TrackerMood.values.map((m) => m.label).toList(), [
          'Happy',
          'Calm',
          'Normal',
          'Bored',
          'Tired',
        ]);

        await state.setTrackerMood(
          activityId: 'drawing:day:1',
          hobbyId: 'drawing',
          day: 1,
          activityLabel: 'Day 1 · First doodle',
          phase: MoodPhase.before,
          mood: TrackerMood.tired,
        );
        // Picking another "before" mood updates it instead of duplicating.
        await state.setTrackerMood(
          activityId: 'drawing:day:1',
          hobbyId: 'drawing',
          day: 1,
          activityLabel: 'Day 1 · First doodle',
          phase: MoodPhase.before,
          mood: TrackerMood.happy,
        );
        await state.setTrackerMood(
          activityId: 'drawing:day:1',
          hobbyId: 'drawing',
          day: 1,
          activityLabel: 'Day 1 · First doodle',
          phase: MoodPhase.after,
          mood: TrackerMood.calm,
        );

        expect(
          state.trackerMoodFor('drawing:day:1', MoodPhase.before),
          TrackerMood.happy,
        );
        expect(
          state.trackerMoodFor('drawing:day:1', MoodPhase.after),
          TrackerMood.calm,
        );
        expect(state.moodChecks.length, 2);

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(
          reloaded.trackerMoodFor('drawing:day:1', MoodPhase.before),
          TrackerMood.happy,
        );
        expect(
          reloaded.trackerMoodFor('drawing:day:1', MoodPhase.after),
          TrackerMood.calm,
        );
        expect(reloaded.moodChecks.length, 2);
      },
    );

    testWidgets(
      'day activity shows before and after mood tracker with five moods',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final hobby = kHobbies.first;
        final day = hobby.days.first;
        await tester.pumpWidget(
          studioApp(state, DayScreen(hobby: hobby, day: day)),
        );

        expect(find.byKey(const Key('mood-tracker-card')), findsOneWidget);
        expect(find.text('Before you start'), findsOneWidget);
        expect(find.text('After the activity'), findsOneWidget);
        for (final mood in TrackerMood.values) {
          expect(find.byKey(Key('mood-before-${mood.name}')), findsOneWidget);
          expect(find.byKey(Key('mood-after-${mood.name}')), findsOneWidget);
          expect(find.textContaining(mood.label), findsWidgets);
        }

        final activityId = '${hobby.id}:day:${day.day}';
        await tester.tap(find.byKey(const Key('mood-before-tired')));
        await tester.pumpAndSettle();
        expect(
          state.trackerMoodFor(activityId, MoodPhase.before),
          TrackerMood.tired,
        );

        await tester.tap(find.byKey(const Key('mood-after-happy')));
        await tester.pumpAndSettle();
        expect(
          state.trackerMoodFor(activityId, MoodPhase.after),
          TrackerMood.happy,
        );
        expect(find.byKey(const Key('mood-tracker-summary')), findsOneWidget);
        expect(find.textContaining('Before 😴 Tired'), findsOneWidget);
        expect(find.textContaining('After 😊 Happy'), findsOneWidget);
      },
    );

    testWidgets('studio mood tracker logs before and after moods', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));

      await tester.tap(find.byKey(const Key('mood-tracker-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mood-tracker-sheet')), findsOneWidget);

      await tester.tap(find.byKey(const Key('mood-before-calm')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('mood-after-happy')));
      await tester.pump();
      expect(
        state.trackerMoodFor('drawing:studio', MoodPhase.before),
        TrackerMood.calm,
      );
      expect(
        state.trackerMoodFor('drawing:studio', MoodPhase.after),
        TrackerMood.happy,
      );

      await tester.tap(find.byKey(const Key('mood-tracker-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mood-tracker-sheet')), findsNothing);

      await tester.pumpWidget(
        studioApp(state, Scaffold(body: JournalScreen(onExplore: () {}))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mood-tracker-history')), findsOneWidget);
      expect(find.textContaining('Before: 😌 Calm'), findsOneWidget);
      expect(find.textContaining('After: 😊 Happy'), findsOneWidget);
    });
  });

  group('Activity completed', () {
    testWidgets(
      'shows completion message after quiz and can open the saved artwork',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));

        final canvas = find.byKey(const Key('mandala-canvas'));
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        await tester.tapAt(tester.getCenter(canvas));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('mandala-colour-happy')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-relax-little')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-enjoy-fun')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-quiz-save')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('activity-completed-dialog')),
          findsOneWidget,
        );
        expect(find.text('Activity completed!'), findsOneWidget);
        expect(find.textContaining('Mandala #1'), findsWidgets);
        expect(
          find.textContaining('mood check-in is saved in your Journal'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('activity-completed-view')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('download-artwork-button')),
          findsOneWidget,
        );
        expect(find.text('Mandala #1'), findsWidgets);
      },
    );
  });

  group('Saving quizzes', () {
    testWidgets('drawing quiz asks how it felt and whether they enjoyed it', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));

      await tester.drag(
        find.byKey(const Key('drawing-canvas')),
        const Offset(80, 40),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('mood-log-sheet')), findsOneWidget);
      expect(find.text('How did drawing feel?'), findsOneWidget);
      expect(find.text('Did you enjoy it?'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('mood-save-button')))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const Key('mood-chip-proud')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('mood-repeat-yes')));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Calm doodles');
      await tester.pump();
      await tester.tap(find.byKey(const Key('mood-save-button')));
      await tester.pumpAndSettle();

      expect(state.gallery.length, 1);
      expect(state.entries.length, 1);
      final entry = state.entries.first;
      expect(entry.hobbyId, 'drawing');
      expect(entry.mood, Mood.proud);
      expect(entry.wouldRepeat, isTrue);
      expect(entry.note, 'Calm doodles');
      expect(
        find.byKey(const Key('activity-completed-dialog')),
        findsOneWidget,
      );
      expect(find.text('Activity completed!'), findsOneWidget);
      expect(
        find.textContaining('mood check-in is saved in your Journal'),
        findsOneWidget,
      );
      await dismissActivityCompleted(tester);
    });

    testWidgets('mandala quiz asks about colours, relaxation and enjoyment', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));

      final canvas = find.byKey(const Key('mandala-canvas'));
      await tester.tap(find.byKey(const Key('swatch-2')));
      await tester.pump();
      await tester.tapAt(tester.getCenter(canvas));
      await tester.pump();
      await tester.tap(find.byKey(const Key('mandala-save-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('mandala-quiz-sheet')), findsOneWidget);
      expect(
        find.text('How do you feel about your colour choices?'),
        findsOneWidget,
      );
      expect(find.text('Did colouring help you relax?'), findsOneWidget);
      expect(find.text('How much did you enjoy it?'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('mandala-quiz-save')))
            .onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const Key('mandala-colour-love')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('mandala-relax-very')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('mandala-enjoy-loved')));
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('mandala-quiz-save')))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byKey(const Key('mandala-quiz-save')));
      await tester.pumpAndSettle();

      expect(state.gallery.length, 1);
      expect(state.entries.length, 1);
      final entry = state.entries.first;
      expect(entry.hobbyId, 'mandala');
      expect(entry.mood, Mood.playful);
      expect(entry.wouldRepeat, isTrue);
      expect(entry.note, contains('Loved them'));
      expect(entry.note, contains('Very relaxed'));
      expect(entry.note, contains('Loved it!'));
      expect(
        find.byKey(const Key('activity-completed-dialog')),
        findsOneWidget,
      );
      await dismissActivityCompleted(tester);

      // Skipping the quiz later leaves the journal unchanged.
      await tester.tap(find.byKey(const Key('mandala-save-button')));
      await tester.pumpAndSettle();
      await skipMandalaQuiz(tester);
      expect(state.gallery.length, 2);
      expect(state.entries.length, 1);
    });

    testWidgets(
      'makeup quiz asks whether creating the look was enjoyable and easy',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(studioApp(state, const MakeupStudioScreen()));

        await tester.tap(find.byKey(const Key('look-fresh')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('makeup-quiz-sheet')), findsOneWidget);
        expect(find.text('Did you enjoy creating the look?'), findsOneWidget);
        expect(find.text('Did you find it easy?'), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('makeup-quiz-save')))
              .onPressed,
          isNull,
        );

        await tester.tap(find.byKey(const Key('makeup-enjoy-loved')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-easy-very')));
        await tester.pump();
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('makeup-quiz-save')))
              .onPressed,
          isNotNull,
        );
        await tester.tap(find.byKey(const Key('makeup-quiz-save')));
        await tester.pumpAndSettle();

        expect(state.gallery.length, 1);
        expect(state.entries.length, 1);
        final entry = state.entries.first;
        expect(entry.hobbyId, 'makeup');
        expect(entry.mood, Mood.playful);
        expect(entry.wouldRepeat, isTrue);
        expect(entry.note, contains('Loved it!'));
        expect(entry.note, contains('Very easy'));
        expect(
          find.byKey(const Key('activity-completed-dialog')),
          findsOneWidget,
        );
        await dismissActivityCompleted(tester);

        // Skipping the quiz on another save does not add a journal entry.
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        await skipMakeupQuiz(tester);
        expect(state.gallery.length, 2);
        expect(state.entries.length, 1);
      },
    );
  });

  group('User profiles', () {
    test('each profile keeps a separate gallery, counters and saved data', () async {
      final state = await buildState();
      expect(state.profiles.map((p) => p.id).toList(), ['me', 'teacher']);
      expect(state.activeProfile.name, 'Me');

      final meDrawing = await state.saveDrawing(
        strokes: [
          DrawingStroke(
            points: const [Offset(10, 10), Offset(90, 60)],
            color: kPalette[2],
            width: 6,
            tool: DrawTool.brush,
          ),
        ],
        canvasSize: const Size(400, 300),
      );
      expect(state.gallery.map((a) => a.id), [meDrawing.id]);
      expect(state.artworkCountFor('me'), 1);
      expect(state.artworkCountFor('teacher'), 0);

      // Teacher starts with an empty gallery and their own #1 counters.
      await state.switchProfile('teacher');
      expect(state.activeProfile.name, 'Teacher');
      expect(state.gallery, isEmpty);
      final teacherDrawing = await state.saveDrawing(
        strokes: [
          DrawingStroke(
            points: const [Offset(20, 20), Offset(70, 50)],
            color: kPalette[7],
            width: 4,
            tool: DrawTool.pencil,
          ),
        ],
        canvasSize: const Size(400, 300),
      );
      expect(teacherDrawing.title, 'Drawing #1');
      expect(teacherDrawing.id, isNot(meDrawing.id));
      expect(state.gallery.single.id, teacherDrawing.id);

      // Me's artwork is untouched and stays separate from Teacher's.
      await state.switchProfile('me');
      expect(state.gallery.single.id, meDrawing.id);
      expect(state.gallery.any((a) => a.id == teacherDrawing.id), isFalse);

      // A brand-new profile starts fresh too; duplicate names are rejected.
      final added = await state.addProfile('  Riya  ');
      expect(added?.name, 'Riya');
      expect(state.activeProfile.name, 'Riya');
      expect(state.gallery, isEmpty);
      expect(await state.addProfile('me'), isNull);
      expect(state.profiles.length, 3);
      final riyaDrawing = await state.saveDrawing(
        strokes: [
          DrawingStroke(
            points: const [Offset(5, 5), Offset(40, 40)],
            color: kPalette[5],
            width: 5,
            tool: DrawTool.brush,
          ),
        ],
        canvasSize: const Size(400, 300),
      );
      expect(riyaDrawing.title, 'Drawing #1');

      // Profiles, active profile and every profile's gallery survive a reload.
      final reloaded = AppState(await SharedPreferences.getInstance());
      expect(reloaded.profiles.map((p) => p.name).toList(), [
        'Me',
        'Teacher',
        'Riya',
      ]);
      expect(reloaded.activeProfile.name, 'Riya');
      expect(reloaded.gallery.single.id, riyaDrawing.id);
      await reloaded.switchProfile('teacher');
      expect(reloaded.gallery.single.id, teacherDrawing.id);
      await reloaded.switchProfile('me');
      expect(reloaded.gallery.single.id, meDrawing.id);
      expect(reloaded.gallery.single.title, 'Drawing #1');
    });

    test('existing single gallery is kept safely under Me', () async {
      final base = await buildState();
      final artwork = await base.saveMandala(
        designId: 'lotus',
        fills: {0: kPalette[9]},
      );
      final legacy = await buildState({
        'hh_gallery': jsonEncode([artwork.toJson()]),
        'hh_mandala_counter': 1,
      });
      expect(legacy.activeProfile.name, 'Me');
      expect(legacy.gallery.single.id, artwork.id);
      await legacy.switchProfile('teacher');
      expect(legacy.gallery, isEmpty);
    });

    testWidgets(
      'switching profiles from the app bar keeps each gallery separate',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await state.saveMakeup(makeup: {'lips': kPalette[2]});

        await tester.pumpWidget(HobbyHuntApp(state: state));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('active-profile-name')))
              .data,
          'Me',
        );

        // Switch to Teacher from the profile bar.
        await tester.tap(find.byKey(const Key('profile-switcher-button')));
        await tester.pumpAndSettle();
        expect(find.text('Whose artworks?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('profile-option-teacher')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('active-profile-name')))
              .data,
          'Teacher',
        );

        // Teacher's gallery is empty and does not show Me's makeup look.
        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(const Key('gallery-profile-name')),
                  matching: find.byType(Text),
                ),
              )
              .data,
          contains('Teacher'),
        );
        expect(find.text('Teacher’s gallery is waiting'), findsOneWidget);
        expect(find.text('Makeup Look #1'), findsNothing);

        // Teacher saves a drawing; only Teacher sees it.
        await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await tester.pumpAndSettle();
        expect(find.text('Drawing #1'), findsOneWidget);
        expect(find.text('Makeup Look #1'), findsNothing);

        // Adding a new profile from the sheet starts a fresh empty gallery.
        await tester.tap(find.byKey(const Key('profile-switcher-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('add-profile-button')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('profile-name-field')),
          'Riya',
        );
        await tester.tap(find.byKey(const Key('save-profile-button')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('active-profile-name')))
              .data,
          'Riya',
        );
        expect(find.text('Riya’s gallery is waiting'), findsOneWidget);

        // Switching back to Me shows only Me's makeup look.
        await tester.tap(find.byKey(const Key('profile-switcher-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile-option-me')));
        await tester.pumpAndSettle();
        expect(find.text('Makeup Look #1'), findsOneWidget);
        expect(find.text('Drawing #1'), findsNothing);
      },
    );

    testWidgets(
      'studio old-artwork panels and saves follow the active profile only',
      (tester) async {
        useSurface(tester, const Size(1400, 900));
        final state = await buildState();
        final meDrawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await state.switchProfile('teacher');
        final teacherDrawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(20, 20), Offset(70, 50)],
              color: kPalette[7],
              width: 4,
              tool: DrawTool.pencil,
            ),
          ],
          canvasSize: const Size(400, 300),
        );

        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));
        await tester.pumpAndSettle();
        expect(
          find.byKey(Key('history-item-${teacherDrawing.id}')),
          findsOneWidget,
        );
        expect(find.byKey(Key('history-item-${meDrawing.id}')), findsNothing);
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('history-panel-profile-drawing')),
              )
              .data,
          contains('Teacher'),
        );

        // Switch to Me from the studio header; only Me's old drawings appear.
        await tester.tap(find.byKey(const Key('studio-profile-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile-option-me')));
        await tester.pumpAndSettle();
        expect(find.byKey(Key('history-item-${meDrawing.id}')), findsOneWidget);
        expect(
          find.byKey(Key('history-item-${teacherDrawing.id}')),
          findsNothing,
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('history-panel-profile-drawing')),
              )
              .data,
          contains('Me'),
        );
      },
    );
  });

  group('Artwork download', () {
    tearDown(() {
      artworkImageSaverOverride = null;
    });

    testWidgets('saves a saved artwork as a real PNG file', (tester) async {
      final state = await buildState();
      final artwork = await state.saveDrawing(
        strokes: [
          DrawingStroke(
            points: const [Offset(10, 10), Offset(90, 60)],
            color: kPalette[2],
            width: 6,
            tool: DrawTool.brush,
          ),
        ],
        canvasSize: const Size(400, 300),
      );

      Uint8List? captured;
      String? capturedName;
      artworkImageSaverOverride = (bytes, fileName) async {
        captured = bytes;
        capturedName = fileName;
        return '/fake-downloads/$fileName';
      };

      late ArtworkDownload download;
      await tester.runAsync(() async {
        download = await downloadArtworkImage(artwork);
      });

      expect(capturedName, 'hobby-hunt-drawing-1.png');
      expect(download.fileName, 'hobby-hunt-drawing-1.png');
      expect(download.location, '/fake-downloads/hobby-hunt-drawing-1.png');
      expect(download.savedInBrowser, isFalse);
      expect(captured, isNotNull);
      expect(captured!.sublist(0, 8), [
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]);
      expect(captured!.length, greaterThan(200));

      // Mandalas and makeup looks also render to valid PNGs.
      final mandala = await state.saveMandala(
        designId: 'lotus',
        fills: {0: kPalette[9]},
      );
      final makeup = await state.saveMakeup(makeup: {'lips': kPalette[2]});
      for (final item in [mandala, makeup]) {
        await tester.runAsync(() async {
          final bytes = await renderArtworkPng(item, width: 160);
          expect(bytes.sublist(0, 8), [
            0x89,
            0x50,
            0x4E,
            0x47,
            0x0D,
            0x0A,
            0x1A,
            0x0A,
          ]);
        });
      }
    });

    testWidgets('artwork detail screen has a working download button', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      final artwork = await state.saveDrawing(
        strokes: [
          DrawingStroke(
            points: const [Offset(10, 10), Offset(90, 60)],
            color: kPalette[2],
            width: 6,
            tool: DrawTool.brush,
          ),
        ],
        canvasSize: const Size(400, 300),
      );
      String? savedName;
      artworkImageSaverOverride = (bytes, fileName) async {
        savedName = fileName;
        return '/fake-downloads/$fileName';
      };

      await tester.pumpWidget(
        studioApp(state, ArtworkDetailScreen(artwork: artwork)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('download-artwork-button')), findsOneWidget);
      expect(
        find.byKey(const Key('download-artwork-icon-button')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('download-artwork-button')));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      });
      await tester.pumpAndSettle();
      expect(savedName, 'hobby-hunt-drawing-1.png');
      expect(
        find.textContaining('Downloaded “hobby-hunt-drawing-1.png”'),
        findsOneWidget,
      );
    });
  });

  group('Hobby quizzes', () {
    test('each hobby has its own quiz with six questions', () {
      for (final hobby in kHobbies) {
        final questions = hobbyQuizQuestionsFor(hobby.id);
        expect(questions.length, 6);
        expect(questions.map((q) => q.question).toSet().length, 6);
        for (final question in questions) {
          expect(question.question, isNotEmpty);
          expect(question.options.length, greaterThanOrEqualTo(3));
        }
      }
    });

    testWidgets('quiz hub has separate Drawing, Mandala and Makeup quizzes', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(HobbyHuntApp(state: state));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not sure what to try?'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('quiz-hub')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-drawing')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-mandala')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-makeup')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-vibe')), findsOneWidget);
      expect(find.text('Drawing Quiz'), findsOneWidget);
      expect(find.text('Mandala Art Quiz'), findsOneWidget);
      expect(find.text('Makeup Artist Quiz'), findsOneWidget);

      // Drawing quiz is its own page with six questions and saves a result.
      await tester.tap(find.byKey(const Key('quiz-pick-drawing')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('hobby-quiz-screen-drawing')),
        findsOneWidget,
      );
      expect(find.text('Question 1 of 6'), findsOneWidget);
      await completeHobbyQuiz(tester);
      expect(
        find.byKey(const Key('hobby-quiz-result-drawing')),
        findsOneWidget,
      );
      expect(find.text('Saved to your Journal ✨'), findsOneWidget);
      expect(state.entries.length, 1);
      expect(state.entries.single.hobbyId, 'drawing');
      expect(state.entries.single.note, contains('6 questions answered'));
      await tester.tap(find.byKey(const Key('hobby-quiz-done')));
      await tester.pumpAndSettle();

      // Mandala Art quiz is its own page too.
      await tester.tap(find.byKey(const Key('quiz-pick-mandala')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('hobby-quiz-screen-mandala')),
        findsOneWidget,
      );
      expect(find.textContaining('Mandala Art Quiz'), findsOneWidget);
      await completeHobbyQuiz(tester);
      expect(
        find.byKey(const Key('hobby-quiz-result-mandala')),
        findsOneWidget,
      );
      expect(state.entries.length, 2);
      expect(state.entries.first.hobbyId, 'mandala');
      await tester.tap(find.byKey(const Key('hobby-quiz-done')));
      await tester.pumpAndSettle();

      // Makeup Artist quiz is its own page too.
      await tester.ensureVisible(find.byKey(const Key('quiz-pick-makeup')));
      await tester.tap(find.byKey(const Key('quiz-pick-makeup')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hobby-quiz-screen-makeup')), findsOneWidget);
      await completeHobbyQuiz(tester);
      expect(find.byKey(const Key('hobby-quiz-result-makeup')), findsOneWidget);
      expect(state.entries.length, 3);
      expect(state.entries.first.hobbyId, 'makeup');

      // All three quiz results survive closing and reopening the app.
      final reloaded = AppState(await SharedPreferences.getInstance());
      expect(reloaded.entries.map((e) => e.hobbyId).toSet(), {
        'drawing',
        'mandala',
        'makeup',
      });
    });

    testWidgets('Quiz tab sits after Journal in the bottom navigation', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await tester.pumpWidget(HobbyHuntApp(state: state));
      await tester.pumpAndSettle();

      final navItems = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((d) => d.label)
          .toList();
      final journalIndex = navItems.indexOf('Journal');
      expect(journalIndex, greaterThanOrEqualTo(0));
      expect(navItems[journalIndex + 1], 'Quiz');
      expect(navItems[journalIndex + 2], 'Progress');

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('quiz-hub')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-drawing')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-mandala')), findsOneWidget);
      expect(find.byKey(const Key('quiz-pick-makeup')), findsOneWidget);
    });

    testWidgets('each hobby page has its own quiz button', (tester) async {
      useTallSurface(tester);
      final state = await buildState();

      await tester.pumpWidget(
        studioApp(state, HobbyDetailScreen(hobby: kHobbies.first)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('hobby-quiz-button-drawing')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('hobby-quiz-button-drawing')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('hobby-quiz-screen-drawing')),
        findsOneWidget,
      );
      await completeHobbyQuiz(tester);
      expect(
        find.byKey(const Key('hobby-quiz-result-drawing')),
        findsOneWidget,
      );
      expect(state.entries.single.hobbyId, 'drawing');
      await tester.tap(find.byKey(const Key('hobby-quiz-done')));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        studioApp(state, HobbyDetailScreen(hobby: kHobbies[1])),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('hobby-quiz-button-mandala')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('hobby-quiz-button-mandala')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('hobby-quiz-screen-mandala')),
        findsOneWidget,
      );
      await completeHobbyQuiz(tester);
      expect(state.entries.length, 2);
      expect(state.entries.first.hobbyId, 'mandala');
      await tester.tap(find.byKey(const Key('hobby-quiz-done')));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        studioApp(state, HobbyDetailScreen(hobby: kHobbies[2])),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hobby-quiz-button-makeup')), findsOneWidget);
      await tester.tap(find.byKey(const Key('hobby-quiz-button-makeup')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hobby-quiz-screen-makeup')), findsOneWidget);
      await completeHobbyQuiz(tester);
      expect(state.entries.length, 3);
      expect(state.entries.first.hobbyId, 'makeup');
    });
  });

  group('Creator feedback quizzes', () {
    test('Dream Room, Garden and Cute Pet each have 6 feedback questions', () {
      const ids = ['dream_room', 'garden', 'pet'];
      for (final id in ids) {
        final info = hobbyQuizInfoById(id);
        expect(info.id, id);
        expect(info.feedback, isNotEmpty);
        final questions = hobbyQuizQuestionsFor(id);
        expect(questions.length, 6);
        expect(questions.map((q) => q.question).toSet().length, 6);
        for (final question in questions) {
          expect(question.options.length, greaterThanOrEqualTo(3));
        }
        final allText = questions
            .map((q) => '${q.question} ${q.options.join(' ')}')
            .join(' ')
            .toLowerCase();
        expect(
          allText,
          anyOf(
            contains('colour'),
            contains('color'),
            contains('designer'),
            contains('decoration'),
            contains('garden'),
            contains('pet'),
          ),
        );
      }
      expect(
        hobbyQuizQuestionsFor('dream_room')[1].question,
        contains('designer'),
      );
      expect(
        hobbyQuizQuestionsFor('dream_room').any(
          (q) => q.options.join(' ').toLowerCase().contains('fairy lights'),
        ),
        isTrue,
      );
      expect(
        hobbyQuizQuestionsFor('garden').any(
          (q) => q.options.join(' ').toLowerCase().contains('stepping stones'),
        ),
        isTrue,
      );
      expect(
        hobbyQuizQuestionsFor('pet')
            .any((q) => q.options.join(' ').toLowerCase().contains('cute bow')),
        isTrue,
      );
    });

    testWidgets(
      'creator quizzes appear in Quiz section, save answers separately and give feedback',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(HobbyHuntApp(state: state));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quiz'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('quiz-hub')), findsOneWidget);

        Future<void> scrollTo(String key) async {
          await tester.scrollUntilVisible(
            find.byKey(Key(key)),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
        }

        // Dream Room Designer quiz.
        await scrollTo('quiz-pick-dream_room');
        expect(find.text('Dream Room Designer Quiz'), findsOneWidget);
        await tester.tap(find.byKey(const Key('quiz-pick-dream_room')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('hobby-quiz-screen-dream_room')),
          findsOneWidget,
        );
        expect(find.text('Dream Room Designer Quiz'), findsOneWidget);
        await completeHobbyQuiz(tester);
        expect(
          find.byKey(const Key('hobby-quiz-result-dream_room')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('hobby-quiz-feedback-dream_room')),
          findsOneWidget,
        );
        expect(
          find.text(hobbyQuizInfoById('dream_room').feedback),
          findsOneWidget,
        );
        expect(state.entries.single.hobbyId, 'dream_room');
        expect(state.entries.single.answers.length, 6);
        expect(state.entries.single.answers, [
          for (final q in hobbyQuizQuestionsFor('dream_room')) q.options.first,
        ]);
        expect(state.entries.single.note, contains('Dream Room Designer Quiz'));
        await tester.tap(find.byKey(const Key('hobby-quiz-done')));
        await tester.pumpAndSettle();

        // Garden Creator quiz.
        await scrollTo('quiz-pick-garden');
        expect(find.text('Garden Creator Quiz'), findsOneWidget);
        await tester.tap(find.byKey(const Key('quiz-pick-garden')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('hobby-quiz-screen-garden')),
          findsOneWidget,
        );
        await completeHobbyQuiz(tester);
        expect(
          find.byKey(const Key('hobby-quiz-feedback-garden')),
          findsOneWidget,
        );
        expect(find.text(hobbyQuizInfoById('garden').feedback), findsOneWidget);
        expect(state.entries.length, 2);
        expect(state.entries.first.hobbyId, 'garden');
        expect(state.entries.first.answers.length, 6);
        await tester.tap(find.byKey(const Key('hobby-quiz-done')));
        await tester.pumpAndSettle();

        // Cute Pet Creator quiz.
        await scrollTo('quiz-pick-pet');
        expect(find.text('Cute Pet Creator Quiz'), findsOneWidget);
        await tester.tap(find.byKey(const Key('quiz-pick-pet')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('hobby-quiz-screen-pet')), findsOneWidget);
        await completeHobbyQuiz(tester);
        expect(
          find.byKey(const Key('hobby-quiz-feedback-pet')),
          findsOneWidget,
        );
        expect(find.text(hobbyQuizInfoById('pet').feedback), findsOneWidget);
        expect(state.entries.length, 3);

        // Each quiz's answers are saved separately and survive reopening.
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.entries.map((e) => e.hobbyId).toSet(), {
          'dream_room',
          'garden',
          'pet',
        });
        for (final id in ['dream_room', 'garden', 'pet']) {
          final saved = reloaded.entries.firstWhere((e) => e.hobbyId == id);
          expect(saved.answers.length, 6);
          expect(saved.answers, [
            for (final q in hobbyQuizQuestionsFor(id)) q.options.first,
          ]);
        }

        // Existing Drawing quiz still works and keeps its own saved result.
        await tester.pumpWidget(studioApp(reloaded, const QuizScreen()));
        await tester.pumpAndSettle();
        await scrollTo('quiz-pick-drawing');
        await tester.tap(find.byKey(const Key('quiz-pick-drawing')));
        await tester.pumpAndSettle();
        await completeHobbyQuiz(tester);
        expect(
          find.byKey(const Key('hobby-quiz-result-drawing')),
          findsOneWidget,
        );
        expect(reloaded.entries.length, 4);
        expect(reloaded.entries.first.hobbyId, 'drawing');
      },
    );
  });

  group('Dream Room, Garden and Cute Pet creators', () {
    test('creator artworks save separately and survive reload', () async {
      final state = await buildState();
      final room = await state.saveCreatorArtwork(
        kind: 'dream_room',
        scene: const ['🛋️', '🪴'],
        themeName: 'Cozy',
      );
      final garden = await state.saveCreatorArtwork(
        kind: 'garden',
        scene: const ['🌻', '🦋'],
        themeName: 'Sunny',
      );
      final pet = await state.saveCreatorArtwork(
        kind: 'pet',
        scene: const ['🐶', '🎀'],
        themeName: 'Cute',
      );
      expect(room.title, 'Dream Room #1');
      expect(garden.title, 'Garden #1');
      expect(pet.title, 'Cute Pet #1');
      expect(state.gallery.length, 3);
      expect(state.gallery.map((a) => a.kind).toSet(), {
        'dream_room',
        'garden',
        'pet',
      });
      expect(room.scene, ['🛋️', '🪴']);
      expect(garden.sceneTheme, 'Sunny');

      // Saving another room never replaces the first one.
      final room2 = await state.saveCreatorArtwork(
        kind: 'dream_room',
        scene: const ['🛏️'],
        themeName: 'Pastel',
      );
      expect(room2.title, 'Dream Room #2');
      expect(state.gallery.where((a) => a.kind == 'dream_room').length, 2);

      final reloaded = AppState(await SharedPreferences.getInstance());
      expect(reloaded.gallery.length, 4);
      final reloadedRoom = reloaded.gallery.firstWhere((a) => a.id == room.id);
      expect(reloadedRoom.scene, ['🛋️', '🪴']);
      expect(reloadedRoom.sceneTheme, 'Cozy');
      final reloadedRoom2 = await reloaded.saveCreatorArtwork(
        kind: 'dream_room',
        scene: const ['📚'],
        themeName: 'Starry',
      );
      expect(reloadedRoom2.title, 'Dream Room #3');
    });

    testWidgets(
      'new creator hobbies appear in Home, Hobbies, studio, Gallery, Journal and Progress',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await tester.pumpWidget(HobbyHuntApp(state: state));
        await tester.pumpAndSettle();

        // New hobbies show on Home and Hobbies.
        for (final name in [
          'Dream Room Designer',
          'Garden Creator',
          'Cute Pet Creator',
        ]) {
          await tester.scrollUntilVisible(
            find.text(name),
            220,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text(name), findsOneWidget);
        }
        await tester.tap(find.text('Hobbies'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Dream Room Designer'),
          220,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Dream Room Designer'));
        await tester.pumpAndSettle();
        expect(find.text('Open Dream Room Studio'), findsOneWidget);
        expect(
          find.byKey(const Key('hobby-quiz-button-dream_room')),
          findsOneWidget,
        );

        // Open the studio, create a room, save, answer the quiz, finish.
        await tester.tap(find.text('Open Dream Room Studio'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('creator-canvas-dream_room')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('creator-theme-dream_room-1')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('creator-sticker-dream_room-0')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('creator-sticker-dream_room-1')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('creator-save-button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('hobby-quiz-screen-dream_room')),
          findsOneWidget,
        );
        await completeHobbyQuiz(tester);
        expect(
          find.byKey(const Key('hobby-quiz-result-dream_room')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('hobby-quiz-done')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('activity-completed-dialog')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('activity-completed-keep')));
        await tester.pumpAndSettle();
        expect(state.gallery.single.kind, 'dream_room');
        expect(state.gallery.single.scene.length, 2);
        expect(state.entries.single.hobbyId, 'dream_room');

        // Gallery shows the new artwork and its filter.
        await tester.pumpWidget(
          studioApp(state, const Scaffold(body: GalleryScreen())),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('gallery-filter-dream_room')),
          findsOneWidget,
        );
        expect(
          find.byKey(Key('gallery-tile-${state.gallery.single.id}')),
          findsOneWidget,
        );

        // Journal recognises the new hobby.
        await tester.pumpWidget(
          studioApp(state, Scaffold(body: JournalScreen(onExplore: () {}))),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Dream Room Designer'), findsWidgets);

        // Progress has cards for all new hobbies and shows the saved result.
        await tester.pumpWidget(
          studioApp(state, const Scaffold(body: ProgressScreen())),
        );
        await tester.pumpAndSettle();
        for (final id in ['dream_room', 'garden', 'pet']) {
          await tester.scrollUntilVisible(
            find.byKey(Key('progress-card-$id')),
            260,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(find.byKey(Key('progress-card-$id')), findsOneWidget);
        }
        await tester.scrollUntilVisible(
          find.byKey(const Key('progress-card-dream_room')),
          -260,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('progress-artworks-dream_room')),
              )
              .data,
          '1 artwork saved',
        );
      },
    );

    testWidgets('main shell and creator studio fit mobile and laptop widths', (
      tester,
    ) async {
      final state = await buildState();
      for (final size in [const Size(380, 780), const Size(1400, 900)]) {
        useSurface(tester, size);
        await tester.pumpWidget(HobbyHuntApp(state: state));
        await tester.pumpAndSettle();
        expect(find.text('HOBBY HUNT'), findsOneWidget);
        await tester.pumpWidget(
          studioApp(state, const CreatorStudioScreen(kind: 'dream_room')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('creator-sticker-dream_room-0')));
        await tester.pump();
        expect(
          find.byKey(const Key('creator-canvas-dream_room')),
          findsOneWidget,
        );
        for (final screen in const [
          DrawingStudioScreen(),
          MandalaStudioScreen(),
          MakeupStudioScreen(),
        ]) {
          await tester.pumpWidget(studioApp(state, screen));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    });
  });

  group('Daily designs', () {
    test('every hobby has a new design for all seven challenge days', () {
      expect(kDailyDesigns.length, 42);
      for (final hobby in kHobbies) {
        final designs = dailyDesignsFor(hobby.id);
        expect(designs.length, 7);
        expect(designs.map((d) => d.day).toList(), [1, 2, 3, 4, 5, 6, 7]);
        expect(designs.map((d) => d.id).toSet().length, 7);
        expect(designs.map((d) => d.title).toSet().length, 7);
        for (final design in designs) {
          expect(dailyDesignFor(hobby.id, design.day)?.id, design.id);
          expect(design.title, isNotEmpty);
          expect(design.description, isNotEmpty);
          expect(design.palette, isNotEmpty);
        }
      }
      expect(
        dailyDesignsFor('mandala').every((d) => d.mandalaDesignId != null),
        isTrue,
      );
      expect(dailyDesignsFor('makeup').every((d) => d.isMakeup), isTrue);
    });

    testWidgets(
      'day challenge shows today’s new drawing design and keeps yesterday’s art',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final oldDrawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        final hobby = kHobbies.first;
        await tester.pumpWidget(
          studioApp(state, DayScreen(hobby: hobby, day: hobby.days.first)),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('daily-design-card-drawing-1')),
          findsOneWidget,
        );
        expect(find.text('Cozy Sun'), findsOneWidget);
        expect(find.byKey(const Key('yesterday-safe-note')), findsOneWidget);

        await tester.tap(find.byKey(const Key('try-daily-design-button')));
        await tester.pumpAndSettle();
        expect(find.text('Drawing Studio'), findsOneWidget);
        expect(find.byKey(const Key('daily-design-banner')), findsOneWidget);
        expect(find.text('Today’s design: Cozy Sun'), findsOneWidget);

        await tester.drag(
          find.byKey(const Key('drawing-canvas')),
          const Offset(80, 40),
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 2);
        expect(state.gallery.any((a) => a.id == oldDrawing.id), isTrue);
        expect(state.gallery.first.title, 'Drawing #2');
        await skipDrawingQuiz(tester);

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.gallery.length, 2);
        expect(reloaded.gallery.any((a) => a.id == oldDrawing.id), isTrue);
      },
    );

    testWidgets('daily mandala opens its matching design and saves safely', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      final hobby = kHobbies[1];
      await tester.pumpWidget(
        studioApp(state, DayScreen(hobby: hobby, day: hobby.days[1])),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('daily-design-card-mandala-2')),
        findsOneWidget,
      );
      expect(find.text('Sunburst Joy'), findsOneWidget);

      await tester.tap(find.byKey(const Key('try-daily-design-button')));
      await tester.pumpAndSettle();
      expect(find.text('Mandala Studio'), findsOneWidget);
      expect(find.text('Today’s design: Sunburst Joy'), findsOneWidget);

      await tester.tapAt(
        tester.getCenter(find.byKey(const Key('mandala-canvas'))),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('mandala-save-button')));
      await tester.pumpAndSettle();
      expect(state.gallery.single.kind, 'mandala');
      expect(state.gallery.single.designId, 'sunburst');
      await skipMandalaQuiz(tester);
    });

    testWidgets('daily makeup look is pre-applied, can be saved and kept', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      final hobby = kHobbies[2];
      await tester.pumpWidget(
        studioApp(state, DayScreen(hobby: hobby, day: hobby.days.first)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('daily-design-card-makeup-1')),
        findsOneWidget,
      );
      expect(find.text('Fresh Start'), findsOneWidget);

      await tester.tap(find.byKey(const Key('try-daily-design-button')));
      await tester.pumpAndSettle();
      expect(find.text('Makeup Studio'), findsOneWidget);
      expect(find.text('Today’s design: Fresh Start'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('makeup-save-button')))
            .onPressed,
        isNotNull,
      );

      await tester.tap(find.byKey(const Key('makeup-save-button')));
      await tester.pumpAndSettle();
      final design = dailyDesignFor('makeup', 1)!;
      expect(state.gallery.single.kind, 'makeup');
      expect(state.gallery.single.makeup, {
        'lips': design.lips!.toARGB32(),
        'eyeshadow': design.eyeshadow!.toARGB32(),
        'blush': design.blush!.toARGB32(),
      });
      await skipMakeupQuiz(tester);

      final reloaded = AppState(await SharedPreferences.getInstance());
      expect(reloaded.gallery.single.makeup, state.gallery.single.makeup);
    });
  });

  group('Progress page', () {
    testWidgets(
      'shows only saved artworks and quiz results per hobby (no activities)',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        await state.setDayDone('drawing', 1, true);
        await state.setDayDone('drawing', 2, true);
        await state.setDayDone('mandala', 1, true);
        final drawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        await state.saveMandala(designId: 'lotus', fills: {0: kPalette[9]});
        await state.saveMakeup(makeup: {'lips': kPalette[2]});
        await state.addEntry(
          MoodEntry(
            hobbyId: 'drawing',
            day: 2,
            mood: Mood.proud,
            wouldRepeat: true,
            note: 'Loved doodling',
            createdAt: DateTime.now(),
          ),
        );
        await state.addEntry(
          MoodEntry(
            hobbyId: 'mandala',
            mood: Mood.calm,
            note: 'So calm',
            createdAt: DateTime.now().subtract(const Duration(minutes: 1)),
          ),
        );
        await state.setQuizHobbyId('drawing');

        await tester.pumpWidget(HobbyHuntApp(state: state));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Progress'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('progress-screen')), findsOneWidget);
        expect(find.text('My Progress'), findsOneWidget);
        // Activities are not shown on Progress anymore.
        expect(
          find.byKey(const Key('progress-total-activities')),
          findsNothing,
        );
        expect(find.text('Activities'), findsNothing);
        expect(find.text('Completed activities'), findsNothing);
        expect(
          find.byKey(const Key('progress-activities-drawing')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('progress-activities-mandala')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('progress-activities-makeup')),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('progress-total-artworks')),
            matching: find.text('3'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('progress-total-quizzes')),
            matching: find.text('2'),
          ),
          findsOneWidget,
        );

        // Drawing: 1 artwork, 1 quiz result and vibe match.
        expect(find.byKey(const Key('progress-card-drawing')), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('progress-artworks-drawing')))
              .data,
          '1 artwork saved',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('progress-artwork-latest-drawing')),
              )
              .data,
          'Latest: ${drawing.title}',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('progress-quiz-count-drawing')),
              )
              .data,
          '1 result saved',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('progress-quiz-latest-drawing')),
              )
              .data,
          allOf(
            contains('Proud'),
            contains('Would do it again'),
            contains('Loved doodling'),
          ),
        );
        expect(
          find.byKey(const Key('progress-vibe-match-drawing')),
          findsOneWidget,
        );

        // Mandala: 1 artwork, 1 quiz result.
        expect(find.byKey(const Key('progress-card-mandala')), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('progress-artworks-mandala')))
              .data,
          '1 artwork saved',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('progress-quiz-latest-mandala')),
              )
              .data,
          allOf(contains('Calm'), contains('Maybe again'), contains('So calm')),
        );
        expect(
          find.byKey(const Key('progress-vibe-match-mandala')),
          findsNothing,
        );

        // Makeup: 1 artwork and no quiz result yet.
        await tester.scrollUntilVisible(
          find.byKey(const Key('progress-card-makeup')),
          200,
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('progress-artworks-makeup')))
              .data,
          '1 artwork saved',
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('progress-quiz-count-makeup')))
              .data,
          '0 results saved',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('progress-quiz-latest-makeup')),
              )
              .data,
          contains('No quiz results yet'),
        );
        expect(
          find.byKey(const Key('progress-vibe-match-makeup')),
          findsNothing,
        );
      },
    );
  });

  group('Teacher can try', () {
    test(
      'startTeacherTry switches to Teacher and creates one if missing',
      () async {
        final state = await buildState({
          'hh_profiles': jsonEncode([
            {'id': 'me', 'name': 'Me'},
          ]),
          'hh_active_profile': 'me',
        });
        expect(state.profiles.map((p) => p.name).toList(), ['Me']);
        final teacher = await state.startTeacherTry();
        expect(teacher.name, 'Teacher');
        expect(state.activeProfile.name, 'Teacher');
        expect(state.profiles.any((p) => p.name == 'Teacher'), isTrue);

        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.activeProfile.name, 'Teacher');
        expect(reloaded.profiles.map((p) => p.name).toList(), [
          'Me',
          'Teacher',
        ]);
      },
    );

    testWidgets(
      'guides a teacher through opening a hobby, creating, saving and quiz',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final meDrawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );

        await tester.pumpWidget(HobbyHuntApp(state: state));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('teacher-try-card')), findsOneWidget);
        await tester.tap(find.byKey(const Key('teacher-try-button')));
        await tester.pumpAndSettle();

        expect(state.activeProfile.name, 'Teacher');
        expect(find.byKey(const Key('teacher-try-screen')), findsOneWidget);
        expect(find.text('Try Hobby Hunt as Teacher'), findsOneWidget);
        expect(find.byKey(const Key('teacher-try-steps')), findsOneWidget);
        expect(
          find.byKey(const Key('teacher-try-hobby-drawing')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('teacher-try-hobby-mandala')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('teacher-try-hobby-makeup')),
          findsOneWidget,
        );

        // Open a hobby, then open its studio for a fresh activity.
        await tester.tap(find.byKey(const Key('teacher-try-hobby-drawing')));
        await tester.pumpAndSettle();
        expect(find.text('Cheap starter list'), findsOneWidget);
        await tester.tap(find.text('Open Drawing Studio'));
        await tester.pumpAndSettle();
        expect(find.text('Drawing Studio'), findsOneWidget);

        // Create artwork, save it, and complete the friendly quiz.
        await tester.drag(
          find.byKey(const Key('drawing-canvas')),
          const Offset(90, 45),
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        expect(state.gallery.length, 1);
        expect(state.gallery.single.title, 'Drawing #1');
        expect(find.byKey(const Key('mood-log-sheet')), findsOneWidget);

        await tester.tap(find.byKey(const Key('mood-chip-proud')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mood-repeat-yes')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mood-save-button')));
        await tester.pumpAndSettle();
        expect(state.entries.single.hobbyId, 'drawing');
        expect(state.entries.single.mood, Mood.proud);
        expect(
          find.byKey(const Key('activity-completed-dialog')),
          findsOneWidget,
        );
        expect(find.text('Activity completed!'), findsOneWidget);
        await dismissActivityCompleted(tester);

        // Me's original artwork is untouched and Teacher's save survives reload.
        expect(state.artworkCountFor('me'), 1);
        expect(state.artworkCountFor('teacher'), 1);
        final reloaded = AppState(await SharedPreferences.getInstance());
        await reloaded.switchProfile('me');
        expect(reloaded.gallery.single.id, meDrawing.id);
        await reloaded.switchProfile('teacher');
        expect(reloaded.gallery.single.title, 'Drawing #1');
        expect(reloaded.gallery.single.kind, 'drawing');
      },
    );

    testWidgets('teacher can also jump straight into a new activity', (
      tester,
    ) async {
      useTallSurface(tester);
      final state = await buildState();
      await state.startTeacherTry();
      await tester.pumpWidget(HobbyHuntApp(state: state));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher-try-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher-try-start-mandala')));
      await tester.pumpAndSettle();
      expect(find.text('Mandala Studio'), findsOneWidget);
      expect(find.byKey(const Key('mandala-canvas')), findsOneWidget);
    });

    testWidgets(
      'teacher saves all three artwork kinds with Ctrl+S and quizzes, safely',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final myLook = await state.saveMakeup(makeup: {'lips': kPalette[2]});
        await state.startTeacherTry();

        // Teacher saves a drawing with Ctrl+S and completes its quiz.
        await tester.pumpWidget(studioApp(state, const DrawingStudioScreen()));
        await tester.drag(
          find.byKey(const Key('drawing-canvas')),
          const Offset(80, 40),
        );
        await tester.pump();
        await pressCtrlS(tester);
        expect(state.gallery.length, 1);
        await tester.tap(find.byKey(const Key('mood-chip-calm')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mood-repeat-yes')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mood-save-button')));
        await tester.pumpAndSettle();
        await dismissActivityCompleted(tester);

        // Teacher saves a mandala and completes its quiz.
        await tester.pumpWidget(studioApp(state, const MandalaStudioScreen()));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('swatch-2')));
        await tester.pump();
        await tester.tapAt(
          tester.getCenter(find.byKey(const Key('mandala-canvas'))),
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-save-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('mandala-colour-happy')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-relax-little')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-enjoy-fun')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('mandala-quiz-save')));
        await tester.pumpAndSettle();
        await dismissActivityCompleted(tester);

        // Teacher saves a makeup look and completes its quiz.
        await tester.pumpWidget(studioApp(state, const MakeupStudioScreen()));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('look-party')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-save-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('makeup-enjoy-loved')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-easy-very')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('makeup-quiz-save')));
        await tester.pumpAndSettle();
        await dismissActivityCompleted(tester);

        expect(state.gallery.map((a) => a.title).toSet(), {
          'Drawing #1',
          'Mandala #1',
          'Makeup Look #1',
        });
        expect(state.entries.length, 3);
        // Me's original artwork is untouched by everything Teacher saved.
        expect(state.artworkCountFor('me'), 1);
        final reloaded = AppState(await SharedPreferences.getInstance());
        expect(reloaded.activeProfile.name, 'Teacher');
        expect(reloaded.gallery.length, 3);
        await reloaded.switchProfile('me');
        expect(reloaded.gallery.single.id, myLook.id);
        expect(reloaded.gallery.single.title, 'Makeup Look #1');
      },
    );
  });

  group('Keeping artworks safe', () {
    testWidgets(
      'saved artworks survive closing, reopening and starting a new activity',
      (tester) async {
        useTallSurface(tester);
        final state = await buildState();
        final drawing = await state.saveDrawing(
          strokes: [
            DrawingStroke(
              points: const [Offset(10, 10), Offset(90, 60)],
              color: kPalette[2],
              width: 6,
              tool: DrawTool.brush,
            ),
          ],
          canvasSize: const Size(400, 300),
        );
        final mandala = await state.saveMandala(
          designId: 'lotus',
          fills: {0: kPalette[9]},
        );
        final makeup = await state.saveMakeup(makeup: {'lips': kPalette[2]});

        // Closing and reopening the app reloads every saved artwork.
        final reopened = AppState(await SharedPreferences.getInstance());
        expect(reopened.gallery.map((a) => a.id).toSet(), {
          drawing.id,
          mandala.id,
          makeup.id,
        });
        await tester.pumpWidget(HobbyHuntApp(state: reopened));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();
        expect(find.text('Drawing #1'), findsOneWidget);
        expect(find.text('Mandala #1'), findsOneWidget);
        expect(find.text('Makeup Look #1'), findsOneWidget);

        // Starting a new drawing clears only the canvas, never old work.
        await tester.pumpWidget(
          studioApp(reopened, const DrawingStudioScreen()),
        );
        await tester.pumpAndSettle();
        final canvas = find.byKey(const Key('drawing-canvas'));
        await tester.drag(canvas, const Offset(80, 40));
        await tester.pump();
        await tester.tap(find.byKey(const Key('new-drawing-button')));
        await tester.pumpAndSettle();
        expect(find.text('Start a new drawing?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('confirm-new-drawing-button')));
        await tester.pumpAndSettle();
        expect(reopened.gallery.map((a) => a.id).toSet(), {
          drawing.id,
          mandala.id,
          makeup.id,
        });

        // Saving the new drawing adds a fourth artwork and survives another
        // close and reopen with all three earlier artworks still intact.
        await tester.drag(canvas, const Offset(50, 30));
        await tester.pump();
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pumpAndSettle();
        expect(reopened.gallery.length, 4);
        await skipDrawingQuiz(tester);

        final finalState = AppState(await SharedPreferences.getInstance());
        expect(finalState.gallery.length, 4);
        final ids = finalState.gallery.map((a) => a.id).toSet();
        expect(ids, containsAll([drawing.id, mandala.id, makeup.id]));
        expect(finalState.gallery.where((a) => a.kind == 'drawing').length, 2);
        expect(
          finalState.gallery.where((a) => a.kind == 'mandala').single.id,
          mandala.id,
        );
        expect(
          finalState.gallery.where((a) => a.kind == 'makeup').single.id,
          makeup.id,
        );

        // Opening an old artwork after reopening shows its details, and
        // returning keeps every saved artwork in My Gallery.
        await tester.pumpWidget(HobbyHuntApp(state: finalState));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();
        final oldMandala = find.byKey(Key('gallery-tile-${mandala.id}'));
        await tester.ensureVisible(oldMandala);
        await tester.pumpAndSettle();
        await tester.tap(oldMandala);
        await tester.pumpAndSettle();
        expect(find.text('Mandala #1'), findsWidgets);
        expect(
          find.textContaining('kept safely in My Gallery'),
          findsOneWidget,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(
          AppState(await SharedPreferences.getInstance()).gallery.length,
          4,
        );
      },
    );
  });
}
