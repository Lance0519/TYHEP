import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/content.dart';

class AppDatabase {
  AppDatabase._(this._db);

  static const String _dbFileName = 'netops_field_manual.db';
  static const int _dbVersion = 1;

  final Database _db;
  static bool _ffiInitialized = false;

  static Future<AppDatabase> open({
    String? customPath,
    bool forceFfi = false,
  }) async {
    final useFfi =
        forceFfi ||
        (!kIsWeb &&
            (Platform.isWindows || Platform.isLinux || Platform.isMacOS));

    if (useFfi && !_ffiInitialized) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialized = true;
    }

    final dbPath =
        customPath ?? p.join(await getDatabasesPath(), _dbFileName);

    final db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS lesson_progress (
            lesson_id TEXT PRIMARY KEY NOT NULL,
            status TEXT NOT NULL CHECK (status IN ('not_started', 'in_progress', 'completed')),
            last_opened_at TEXT NOT NULL,
            completed_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS quiz_attempts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lesson_id TEXT NOT NULL,
            score INTEGER NOT NULL,
            total INTEGER NOT NULL,
            completed_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS bookmarked_commands (
            command_id TEXT PRIMARY KEY NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS app_preferences (
            key TEXT PRIMARY KEY NOT NULL,
            value TEXT NOT NULL
          )
        ''');
      },
    );

    return AppDatabase._(db);
  }

  Future<void> close() => _db.close();

  Future<Map<String, LessonProgressRecord>> getAllLessonProgress() async {
    final rows = await _db.query('lesson_progress');
    final map = <String, LessonProgressRecord>{};
    for (final row in rows) {
      final record = LessonProgressRecord.fromMap(row);
      map[record.lessonId] = record;
    }
    return map;
  }

  /// Marks a lesson as `in_progress` if not started; updates `last_opened_at`
  /// without ever downgrading a `completed` lesson.
  Future<LessonProgressRecord> markLessonOpened(String lessonId) async {
    final now = DateTime.now().toUtc();
    final existing = await _db.query(
      'lesson_progress',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
      limit: 1,
    );

    if (existing.isEmpty) {
      final record = LessonProgressRecord(
        lessonId: lessonId,
        status: LessonStatus.inProgress,
        lastOpenedAt: now,
      );
      await _db.insert('lesson_progress', {
        'lesson_id': lessonId,
        'status': LessonStatus.inProgress.dbValue,
        'last_opened_at': now.toIso8601String(),
        'completed_at': null,
      });
      return record;
    }

    final current = LessonProgressRecord.fromMap(existing.first);
    final nextStatus = current.status == LessonStatus.completed
        ? LessonStatus.completed
        : LessonStatus.inProgress;

    await _db.update(
      'lesson_progress',
      {
        'status': nextStatus.dbValue,
        'last_opened_at': now.toIso8601String(),
      },
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
    );

    return LessonProgressRecord(
      lessonId: lessonId,
      status: nextStatus,
      lastOpenedAt: now,
      completedAt: current.completedAt,
    );
  }

  Future<LessonProgressRecord> setLessonCompleted(
    String lessonId, {
    required bool completed,
  }) async {
    final now = DateTime.now().toUtc();
    final status = completed ? LessonStatus.completed : LessonStatus.inProgress;
    final completedAt = completed ? now : null;

    await _db.insert(
      'lesson_progress',
      {
        'lesson_id': lessonId,
        'status': status.dbValue,
        'last_opened_at': now.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return LessonProgressRecord(
      lessonId: lessonId,
      status: status,
      lastOpenedAt: now,
      completedAt: completedAt,
    );
  }

  Future<List<QuizAttemptRecord>> getAllQuizAttempts() async {
    final rows = await _db.query(
      'quiz_attempts',
      orderBy: 'completed_at DESC, id DESC',
    );
    return rows.map(QuizAttemptRecord.fromMap).toList(growable: false);
  }

  Future<QuizAttemptRecord> insertQuizAttempt({
    required String lessonId,
    required int score,
    required int total,
  }) async {
    final now = DateTime.now().toUtc();
    final id = await _db.insert('quiz_attempts', {
      'lesson_id': lessonId,
      'score': score,
      'total': total,
      'completed_at': now.toIso8601String(),
    });
    return QuizAttemptRecord(
      id: id,
      lessonId: lessonId,
      score: score,
      total: total,
      completedAt: now,
    );
  }

  Future<Set<String>> getBookmarkedCommandIds() async {
    final rows = await _db.query('bookmarked_commands');
    return rows.map((r) => r['command_id'] as String).toSet();
  }

  /// Toggles bookmark state and returns true if the command is now bookmarked.
  Future<bool> toggleBookmark(String commandId) async {
    final existing = await _db.query(
      'bookmarked_commands',
      where: 'command_id = ?',
      whereArgs: [commandId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await _db.delete(
        'bookmarked_commands',
        where: 'command_id = ?',
        whereArgs: [commandId],
      );
      return false;
    }
    await _db.insert('bookmarked_commands', {
      'command_id': commandId,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    return true;
  }

  Future<String?> getPreference(String key) async {
    final rows = await _db.query(
      'app_preferences',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> setPreference(String key, String value) async {
    await _db.insert(
      'app_preferences',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Clears lesson progress, quiz history, and bookmarks while preserving theme.
  Future<void> resetAllProgress() async {
    await _db.transaction((txn) async {
      await txn.delete('lesson_progress');
      await txn.delete('quiz_attempts');
      await txn.delete('bookmarked_commands');
    });
  }
}
