import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netops_field_manual/data/curriculum_loader.dart';
import 'package:netops_field_manual/db/app_database.dart';
import 'package:netops_field_manual/main.dart';
import 'package:netops_field_manual/state/app_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase db;
  late AppStore store;

  setUp(() async {
    final raw = File('assets/data/curriculum.json').readAsStringSync();
    final curriculum = CurriculumLoader.parseJson(raw);
    db = await AppDatabase.open(
      customPath: inMemoryDatabasePath,
      forceFfi: true,
    );
    store = await AppStore.create(curriculum: curriculum, database: db);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('navigates all 4 tabs, opens lesson, takes quiz, bookmarks CLI, toggles theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(NetOpsApp(store: store));
    await tester.pumpAndSettle();

    // Tab 1: Learn hub renders progress & seed lesson
    expect(find.text('NetOps Field Manual'), findsOneWidget);
    expect(find.text('0 of 16 Lessons Completed'), findsOneWidget);
    expect(find.text('Operating Systems Basics'), findsOneWidget);

    // Filter by Networking track (scroll chip into view on 412dp width)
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
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Mark lesson completed
    expect(find.text('WHY THIS MATTERS'), findsOneWidget);
    await tester.tap(find.text('Mark Complete'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(store.completedCount, 1);

    // Verify Worked Example interactive step-through
    final lessonScroll = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    ).first;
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
    final quizScroll = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    ).first;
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

    // Tab 3: Cheat Sheet search & bookmark
    await tester.tap(find.text('Cheat Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('CLI Cheat Sheet'), findsOneWidget);
    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(store.bookmarkedCommandIds.length, 1);

    // Tab 4: Progress & Theme toggle
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Track Mastery'), findsOneWidget);
    expect(find.text('1/16'), findsOneWidget);

    await tester.ensureVisible(find.text('Light'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(store.themeMode, ThemeMode.light);
    expect(
      await tester.runAsync(() => db.getPreference(AppStore.themePreferenceKey)),
      'light',
    );
  });
}
