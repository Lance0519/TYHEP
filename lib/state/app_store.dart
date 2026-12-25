import 'package:material_ui/material_ui.dart';

import '../db/app_database.dart';
import '../models/content.dart';

class TrackProgressSummary {
  const TrackProgressSummary({
    required this.trackId,
    required this.completed,
    required this.total,
  });

  final TrackId trackId;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class AppStore extends ChangeNotifier {
  AppStore({
    required this.curriculum,
    required AppDatabase database,
    required Map<String, LessonProgressRecord> progress,
    required List<QuizAttemptRecord> attempts,
    required Set<String> bookmarks,
    required this._themeMode,
  }) : _db = database,
       _progress = Map<String, LessonProgressRecord>.from(progress),
       _attempts = List<QuizAttemptRecord>.from(attempts),
       _bookmarks = Set<String>.from(bookmarks);

  static const String themePreferenceKey = 'theme_mode';
  static const String quickReviewLessonId = 'quick-review';

  final CurriculumData curriculum;
  final AppDatabase _db;

  Map<String, LessonProgressRecord> _progress;
  List<QuizAttemptRecord> _attempts;
  Set<String> _bookmarks;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  List<QuizAttemptRecord> get quizAttempts => List.unmodifiable(_attempts);
  Set<String> get bookmarkedCommandIds => Set.unmodifiable(_bookmarks);

  static Future<AppStore> create({
    required CurriculumData curriculum,
    required AppDatabase database,
  }) async {
    final progress = await database.getAllLessonProgress();
    final attempts = await database.getAllQuizAttempts();
    final bookmarks = await database.getBookmarkedCommandIds();
    final savedTheme = await database.getPreference(themePreferenceKey);

    final themeMode = savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark;

    return AppStore(
      curriculum: curriculum,
      database: database,
      progress: progress,
      attempts: attempts,
      bookmarks: bookmarks,
      themeMode: themeMode,
    );
  }

  LessonStatus statusForLesson(String lessonId) {
    return _progress[lessonId]?.status ?? LessonStatus.notStarted;
  }

  bool isLessonCompleted(String lessonId) {
    return statusForLesson(lessonId) == LessonStatus.completed;
  }

  bool isBookmarked(String commandId) => _bookmarks.contains(commandId);

  int get totalLessons => curriculum.lessons.length;

  int get completedCount => curriculum.lessons
      .where((l) => statusForLesson(l.id) == LessonStatus.completed)
      .length;

  double get completionRatio =>
      totalLessons == 0 ? 0 : completedCount / totalLessons;

  int get totalQuizAttempts => _attempts.length;

  int? get averageQuizPercent {
    if (_attempts.isEmpty) return null;
    final sum = _attempts.fold<int>(0, (acc, a) => acc + a.percentage);
    return (sum / _attempts.length).round();
  }

  List<QuizAttemptRecord> attemptsForLesson(String lessonId) {
    return _attempts.where((a) => a.lessonId == lessonId).toList();
  }

  QuizAttemptRecord? bestAttemptForLesson(String lessonId) {
    final list = attemptsForLesson(lessonId);
    if (list.isEmpty) return null;
    list.sort((a, b) {
      final byPct = b.percentage.compareTo(a.percentage);
      if (byPct != 0) return byPct;
      return b.completedAt.compareTo(a.completedAt);
    });
    return list.first;
  }

  QuizAttemptRecord? lastAttemptForLesson(String lessonId) {
    final list = attemptsForLesson(lessonId);
    if (list.isEmpty) return null;
    return list.first;
  }

  TrackProgressSummary trackProgress(TrackId trackId) {
    final lessons = curriculum.lessons.where((l) => l.trackId == trackId);
    final total = lessons.length;
    final completed = lessons
        .where((l) => statusForLesson(l.id) == LessonStatus.completed)
        .length;
    return TrackProgressSummary(
      trackId: trackId,
      completed: completed,
      total: total,
    );
  }

  Future<void> openLesson(String lessonId) async {
    final updated = await _db.markLessonOpened(lessonId);
    _progress[lessonId] = updated;
    notifyListeners();
  }

  Future<void> toggleLessonCompleted(String lessonId) async {
    final next = !isLessonCompleted(lessonId);
    final updated = await _db.setLessonCompleted(lessonId, completed: next);
    _progress[lessonId] = updated;
    notifyListeners();
  }

  Future<void> recordQuizAttempt({
    required String lessonId,
    required int score,
    required int total,
  }) async {
    final inserted = await _db.insertQuizAttempt(
      lessonId: lessonId,
      score: score,
      total: total,
    );
    _attempts.insert(0, inserted);
    notifyListeners();
  }

  Future<void> toggleBookmark(String commandId) async {
    final isNowBookmarked = await _db.toggleBookmark(commandId);
    if (isNowBookmarked) {
      _bookmarks.add(commandId);
    } else {
      _bookmarks.remove(commandId);
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _db.setPreference(
      themePreferenceKey,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
    notifyListeners();
  }

  Future<void> resetAllProgress() async {
    await _db.resetAllProgress();
    _progress = {};
    _attempts = [];
    _bookmarks = {};
    notifyListeners();
  }
}

class AppStoreScope extends InheritedNotifier<AppStore> {
  const AppStoreScope({
    super.key,
    required AppStore store,
    required super.child,
  }) : super(notifier: store);

  static AppStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStoreScope>();
    assert(scope != null, 'AppStoreScope not found in widget tree');
    return scope!.notifier!;
  }
}
