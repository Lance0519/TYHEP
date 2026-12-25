import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netops_field_manual/data/curriculum_loader.dart';
import 'package:netops_field_manual/db/app_database.dart';
import 'package:netops_field_manual/main.dart';
import 'package:netops_field_manual/models/content.dart';
import 'package:netops_field_manual/screens/lesson_screen.dart';
import 'package:netops_field_manual/screens/quiz_screen.dart';
import 'package:netops_field_manual/state/app_store.dart';
import 'package:netops_field_manual/theme/app_theme.dart';
import 'package:netops_field_manual/theme/app_tokens.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FailingPrefStorage extends MemoryAppStorage {
  @override
  Future<void> setPreference(String key, String value) {
    throw StateError('Simulated write failure');
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late CurriculumData curriculum;
  late AppDatabase db;
  late AppStore store;

  setUp(() async {
    final raw = File('assets/data/curriculum.json').readAsStringSync();
    curriculum = CurriculumLoader.parseJson(raw);
    db = await AppDatabase.open(
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    store = await AppStore.create(curriculum: curriculum, database: db);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
      'navigates all 4 tabs, opens lesson, takes quiz, bookmarks CLI, toggles theme',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(NetOpsApp(store: store));
    await tester.pumpAndSettle();

    // Tab 1: Learn hub renders progress & seed lesson
    expect(find.text('NetOps Field Manual'), findsOneWidget);
    expect(find.text('0 of 16 Lessons Completed'), findsOneWidget);
    expect(find.text('Operating Systems Basics'), findsOneWidget);

    // Filter by Networking track
    await tester.ensureVisible(find.text('Networking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Networking'));
    await tester.pumpAndSettle();
    expect(find.text('OSI Model, TCP/IP & Common Ports'), findsOneWidget);

    // Switch back to All and open OS Basics
    await tester.ensureVisible(find.text('All (16)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All (16)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Operating Systems Basics'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    // Mark lesson completed
    expect(find.text('WHY THIS MATTERS'), findsOneWidget);
    await tester.tap(find.text('Mark Complete'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(store.completedCount, 1);

    // Verify Worked Example interactive step-through
    final lessonScroll = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    final nextStepFinder = find.text('Next Step (1/5)');
    await tester.scrollUntilVisible(
      nextStepFinder,
      300,
      scrollable: lessonScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(nextStepFinder.first);
    await tester.pumpAndSettle();
    expect(find.text('Next Step (2/5)'), findsOneWidget);

    // Launch quiz from lesson bottom bar and answer first question
    await tester.tap(find.text('Take Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5'), findsOneWidget);
    await tester.ensureVisible(find.text('A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    final quizScroll = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Next Question'),
      200,
      scrollable: quizScroll,
    );
    expect(find.text('Next Question'), findsOneWidget);

    // Return to Learn tab and scroll back to top
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('1 of 16 Lessons Completed'), findsOneWidget);

    // Tab 2: Quiz Hub
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Quick Review (All Lessons)'), findsOneWidget);

    // Tab 3: CLI Cheat Sheet search & bookmark (tab label is 'CLI')
    await tester.tap(find.text('CLI'));
    await tester.pumpAndSettle();
    expect(find.text('CLI Cheat Sheet'), findsOneWidget);
    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(store.bookmarkedCommandIds.length, 1);

    // Verify Copy & Bookmark button heights meet >=44dp rule
    expect(tester.getSize(find.byTooltip('Copy command').first).height,
        greaterThanOrEqualTo(44));
    expect(tester.getSize(find.byTooltip('Remove bookmark').first).height,
        greaterThanOrEqualTo(44));
    final copyExampleButton = find.ancestor(
      of: find.text('Copy').first,
      matching: find.byType(TextButton),
    );
    expect(tester.getSize(copyExampleButton.first).height,
        greaterThanOrEqualTo(44));

    // Tab 4: Progress & Theme toggle
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Track Mastery'), findsOneWidget);
    expect(find.text('1/16'), findsOneWidget);

    await tester.ensureVisible(find.text('Light'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(store.themeMode, ThemeMode.light);
    expect(
      await tester.runAsync(() => db.getPreference(AppStore.themePreferenceKey)),
      'light',
    );
  });

  testWidgets('setThemeMode does not mutate state when persistence fails',
      (tester) async {
    final failingStore = await AppStore.create(
      curriculum: curriculum,
      database: _FailingPrefStorage(),
    );
    expect(failingStore.themeMode, ThemeMode.dark);
    await expectLater(
      failingStore.setThemeMode(ThemeMode.light),
      throwsStateError,
    );
    expect(failingStore.themeMode, ThemeMode.dark);
  });

  for (final themeMode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets(
        '320x640 @ 1.3x (${themeMode.name}) renders all tabs, lesson, quiz results & reset dialog with zero errors',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final testStore = await AppStore.create(
        curriculum: curriculum,
        database: MemoryAppStorage(),
      );
      if (themeMode == ThemeMode.light) {
        await testStore.setThemeMode(ThemeMode.light);
      }

      await tester.pumpWidget(NetOpsApp(store: testStore));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('CLI'), findsOneWidget);

      // Quiz tab
      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // CLI Cheat Sheet tab
      await tester.tap(find.text('CLI'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byTooltip('Copy command').first).height,
          greaterThanOrEqualTo(44));
      final allPill = find.ancestor(
        of: find.text('All').first,
        matching: find.byType(InkWell),
      );
      final allCategoriesPill = find.ancestor(
        of: find.text('All Categories').first,
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(allPill.first).height, greaterThanOrEqualTo(44));
      expect(tester.getSize(allCategoriesPill.first).height,
          greaterThanOrEqualTo(44));

      // Progress tab & Reset dialog
      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final resetBtn = find.text('Reset All Progress');
      final progressScroll = find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        resetBtn,
        200,
        scrollable: progressScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final resetConfirm = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Reset'),
      );
      final fg = resetConfirm.style?.foregroundColor?.resolve({});
      expect(
        fg,
        themeMode == ThemeMode.dark
            ? const Color(0xFF0D1117)
            : Colors.white,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Lesson Reader with ComparisonTable
      final osLesson = curriculum.lessonById('os-basics')!;
      await tester.pumpWidget(
        AppStoreScope(
          store: testStore,
          child: MaterialApp(
            key: ValueKey('lesson-${themeMode.name}'),
            theme: buildAppTheme(
              themeMode == ThemeMode.dark ? AppPalette.dark : AppPalette.light,
              themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
            ),
            home: LessonScreen(lesson: osLesson),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Complete'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);

      // Quiz Results screen
      await tester.pumpWidget(
        AppStoreScope(
          store: testStore,
          child: MaterialApp(
            key: ValueKey('quiz-${themeMode.name}'),
            theme: buildAppTheme(
              themeMode == ThemeMode.dark ? AppPalette.dark : AppPalette.light,
              themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
            ),
            home: QuizScreen(
              title: osLesson.title,
              lessonId: osLesson.id,
              questions: [osLesson.quiz.first],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      final quizScroll = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('See Results'),
        200,
        scrollable: quizScroll,
      );
      await tester.tap(find.text('See Results'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });
  }

  testWidgets('all 16 lessons render cleanly at 360x780 with zero errors',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final testStore = await AppStore.create(
      curriculum: curriculum,
      database: MemoryAppStorage(),
    );

    for (final lesson in curriculum.lessons) {
      await tester.pumpWidget(
        AppStoreScope(
          store: testStore,
          child: MaterialApp(
            key: ValueKey('all-lessons-${lesson.id}'),
            theme: buildAppTheme(AppPalette.dark, Brightness.dark),
            home: LessonScreen(lesson: lesson),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Lesson ${lesson.id} threw an exception at 360x780',
      );
    }
  });
}
