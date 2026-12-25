import 'package:flutter_test/flutter_test.dart';
import 'package:netops_field_manual/db/app_database.dart';
import 'package:netops_field_manual/models/content.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = await AppDatabase.open(
      customPath: inMemoryDatabasePath,
      forceFfi: true,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('lesson open and completion states persist without downgrading', () async {
    final opened = await db.markLessonOpened('os-basics');
    expect(opened.status, LessonStatus.inProgress);

    final completed = await db.setLessonCompleted('os-basics', completed: true);
    expect(completed.status, LessonStatus.completed);
    expect(completed.completedAt, isNotNull);

    // Re-opening a completed lesson must keep it completed
    final reopened = await db.markLessonOpened('os-basics');
    expect(reopened.status, LessonStatus.completed);
    expect(reopened.completedAt, isNotNull);

    final all = await db.getAllLessonProgress();
    expect(all['os-basics']?.status, LessonStatus.completed);
  });

  test('quiz attempts persist and return newest first', () async {
    await db.insertQuizAttempt(lessonId: 'os-basics', score: 3, total: 5);
    await db.insertQuizAttempt(lessonId: 'os-basics', score: 5, total: 5);

    final attempts = await db.getAllQuizAttempts();
    expect(attempts.length, 2);
    expect(attempts.first.score, 5);
    expect(attempts.first.percentage, 100);
    expect(attempts.last.score, 3);
    expect(attempts.last.percentage, 60);
  });

  test('bookmarks toggle on and off cleanly', () async {
    final added = await db.toggleBookmark('cmd-tasklist');
    expect(added, isTrue);
    expect(await db.getBookmarkedCommandIds(), {'cmd-tasklist'});

    final removed = await db.toggleBookmark('cmd-tasklist');
    expect(removed, isFalse);
    expect(await db.getBookmarkedCommandIds(), isEmpty);
  });

  test('resetAllProgress clears study data but keeps theme preference', () async {
    await db.setPreference('theme_mode', 'light');
    await db.setLessonCompleted('os-basics', completed: true);
    await db.insertQuizAttempt(lessonId: 'os-basics', score: 4, total: 5);
    await db.toggleBookmark('cmd-tasklist');

    await db.resetAllProgress();

    expect(await db.getAllLessonProgress(), isEmpty);
    expect(await db.getAllQuizAttempts(), isEmpty);
    expect(await db.getBookmarkedCommandIds(), isEmpty);
    expect(await db.getPreference('theme_mode'), 'light');
  });
}
