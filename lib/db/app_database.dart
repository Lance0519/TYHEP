import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/content.dart';

/// Persistence contract implemented by SQLite ([AppDatabase]) and the
/// in-memory fallback ([MemoryAppStorage]) for Web or desktop previews.
abstract class AppStorage {
  Future<void> close();
  Future<Map<String, LessonProgressRecord>> getAllLessonProgress();
  Future<LessonProgressRecord> markLessonOpened(String lessonId);
  Future<LessonProgressRecord> setLessonCompleted(
    String lessonId, {
    required bool completed,
  });
  Future<List<QuizAttemptRecord>> getAllQuizAttempts();
  Future<QuizAttemptRecord> insertQuizAttempt({
    required String lessonId,
    required int score,
    required int total,
  });
  Future<Set<String>> getBookmarkedCommandIds();
  Future<bool> toggleBookmark(String commandId);
  Future<String?> getPreference(String key);
  Future<void> setPreference(String key, String value);
  Future<void> resetAllProgress();
}

/// Non-persistent fallback used on Web or platforms where no SQLite
/// [DatabaseFactory] is configured, preventing blank-screen crashes at startup.
class MemoryAppStorage implements AppStorage {
  final Map<String, LessonProgressRecord> _progress = {};
  final List<QuizAttemptRecord> _attempts = [];
  final Set<String> _bookmarks = {};
  final Map<String, String> _preferences = {};
  int _nextAttemptId = 1;

  @override
  Future<void> close() async {}

  @override
  Future<Map<String, LessonProgressRecord>> getAllLessonProgress() async {
    return Map<String, LessonProgressRecord>.from(_progress);
  }

  @override
  Future<LessonProgressRecord> markLessonOpened(String lessonId) async {
    final now = DateTime.now().toUtc();
    final existing = _progress[lessonId];
    final next = LessonProgressRecord(
      lessonId: lessonId,
      status: existing?.status == LessonStatus.completed
          ? LessonStatus.completed
          : LessonStatus.inProgress,
      lastOpenedAt: now,
      completedAt: existing?.completedAt,
    );
    _progress[lessonId] = next;
    return next;
  }

  @override
  Future<LessonProgressRecord> setLessonCompleted(
    String lessonId, {
    required bool completed,
  }) async {
    final now = DateTime.now().toUtc();
    final next = LessonProgressRecord(
      lessonId: lessonId,
      status: completed ? LessonStatus.completed : LessonStatus.inProgress,
      lastOpenedAt: now,
      completedAt: completed ? now : null,
    );
    _progress[lessonId] = next;
    return next;
  }

  @override
  Future<List<QuizAttemptRecord>> getAllQuizAttempts() async {
    final list = List<QuizAttemptRecord>.from(_attempts);
    list.sort((a, b) {
      final byDate = b.completedAt.compareTo(a.completedAt);
      if (byDate != 0) return byDate;
      return b.id.compareTo(a.id);
    });
    return list;
  }

  @override
  Future<QuizAttemptRecord> insertQuizAttempt({
    required String lessonId,
    required int score,
    required int total,
  }) async {
    final record = QuizAttemptRecord(
      id: _nextAttemptId++,
      lessonId: lessonId,
      score: score,
      total: total,
      completedAt: DateTime.now().toUtc(),
    );
    _attempts.add(record);
    return record;
  }

  @override
  Future<Set<String>> getBookmarkedCommandIds() async {
    return Set<String>.from(_bookmarks);
  }

  @override
  Future<bool> toggleBookmark(String commandId) async {
    if (_bookmarks.remove(commandId)) {
      return false;
    }
    _bookmarks.add(commandId);
    return true;
  }

  @override
  Future<String?> getPreference(String key) async => _preferences[key];

  @override
  Future<void> setPreference(String key, String value) async {
    _preferences[key] = value;
  }

  @override
  Future<void> resetAllProgress() async {
    _progress.clear();
    _attempts.clear();
    _bookmarks.clear();
  }
}

class AppDatabase implements AppStorage {
  AppDatabase._(this._db);

  static const String _dbFileName = 'netops_field_manual.db';
  static const int _dbVersion = 1;

  final Database _db;

  static bool get _supportsNativeSqflite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Opens SQLite when supported or when [factory] is explicitly supplied,
  /// otherwise returns an in-memory [MemoryAppStorage] fallback.
  static Future<AppStorage> openStorage({
    String? customPath,
    DatabaseFactory? factory,
  }) async {
    if (factory == null && !_supportsNativeSqflite) {
      return MemoryAppStorage();
    }
    return open(customPath: customPath, factory: factory);
  }

  static Future<AppDatabase> open({
    String? customPath,
    DatabaseFactory? factory,
  }) async {
    final dbFactory = factory ??
        (_supportsNativeSqflite
            ? databaseFactory
            : throw UnsupportedError(
                'Native sqflite is unavailable on this platform. '
                'Pass a DatabaseFactory (e.g. databaseFactoryFfi) or use '
                'AppDatabase.openStorage().',
              ));

    final dbPath =
        customPath ?? p.join(await dbFactory.getDatabasesPath(), _dbFileName);

    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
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
      ),
    );

    return AppDatabase._(db);
  }

  @override
  Future<void> close() => _db.close();

  @override
  Future<Map<String, LessonProgressRecord>> getAllLessonProgress() async {
    final rows = await _db.query('lesson_progress');
    final map = <String, LessonProgressRecord>{};
    for (final row in rows) {
      final record = LessonProgressRecord.fromMap(row);
      map[record.lessonId] = record;
    }
    return map;
  }

  /// Atomically marks a lesson as `in_progress` if not started and updates
  /// `last_opened_at` without ever downgrading a `completed` lesson.
  @override
  Future<LessonProgressRecord> markLessonOpened(String lessonId) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    return _db.transaction((txn) async {
      await txn.rawInsert(
        '''
        INSERT INTO lesson_progress (lesson_id, status, last_opened_at, completed_at)
        VALUES (?, ?, ?, NULL)
        ON CONFLICT(lesson_id) DO UPDATE SET
          status = CASE
            WHEN lesson_progress.status = 'completed' THEN 'completed'
            ELSE 'in_progress'
          END,
          last_opened_at = excluded.last_opened_at
        ''',
        [lessonId, LessonStatus.inProgress.dbValue, nowIso],
      );
      final rows = await txn.query(
        'lesson_progress',
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
        limit: 1,
      );
      return LessonProgressRecord.fromMap(rows.first);
    });
  }

  @override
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

  @override
  Future<List<QuizAttemptRecord>> getAllQuizAttempts() async {
    final rows = await _db.query(
      'quiz_attempts',
      orderBy: 'completed_at DESC, id DESC',
    );
    return rows.map(QuizAttemptRecord.fromMap).toList(growable: false);
  }

  @override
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

  @override
  Future<Set<String>> getBookmarkedCommandIds() async {
    final rows = await _db.query('bookmarked_commands');
    return rows.map((r) => r['command_id'] as String).toSet();
  }

  /// Atomically toggles bookmark state and returns true if now bookmarked.
  @override
  Future<bool> toggleBookmark(String commandId) async {
    return _db.transaction((txn) async {
      final deleted = await txn.delete(
        'bookmarked_commands',
        where: 'command_id = ?',
        whereArgs: [commandId],
      );
      if (deleted > 0) {
        return false;
      }
      await txn.insert('bookmarked_commands', {
        'command_id': commandId,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
      return true;
    });
  }

  @override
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

  @override
  Future<void> setPreference(String key, String value) async {
    await _db.insert(
      'app_preferences',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Clears lesson progress, quiz history, and bookmarks while preserving theme.
  @override
  Future<void> resetAllProgress() async {
    await _db.transaction((txn) async {
      await txn.delete('lesson_progress');
      await txn.delete('quiz_attempts');
      await txn.delete('bookmarked_commands');
    });
  }
}
