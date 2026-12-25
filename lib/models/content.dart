enum TrackId {
  os('os', 'OS & Hardware', 'OS'),
  networking('networking', 'Networking', 'Net'),
  cli('cli', 'CLI & Tools', 'CLI'),
  helpdesk('helpdesk', 'Helpdesk & Sec', 'Helpdesk');

  const TrackId(this.value, this.label, this.shortLabel);
  final String value;
  final String label;
  final String shortLabel;

  static TrackId fromString(String value) {
    return TrackId.values.firstWhere(
      (t) => t.value == value,
      orElse: () => throw FormatException('Unknown TrackId: $value'),
    );
  }
}

enum OsPlatform {
  windows('Windows'),
  linux('Linux'),
  macos('macOS'),
  crossPlatform('Cross-Platform');

  const OsPlatform(this.label);
  final String label;

  static OsPlatform fromString(String value) {
    return OsPlatform.values.firstWhere(
      (p) => p.label == value,
      orElse: () => OsPlatform.crossPlatform,
    );
  }
}

enum CheatSheetCategory {
  networking('Networking'),
  processes('Processes'),
  filesPermissions('Files & Permissions'),
  systemInfo('System Info');

  const CheatSheetCategory(this.label);
  final String label;

  static CheatSheetCategory fromString(String value) {
    return CheatSheetCategory.values.firstWhere(
      (c) => c.label == value,
      orElse: () => CheatSheetCategory.systemInfo,
    );
  }
}

enum LessonStatus {
  notStarted('not_started', 'Not Started'),
  inProgress('in_progress', 'In Progress'),
  completed('completed', 'Completed');

  const LessonStatus(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static LessonStatus fromDbValue(String value) {
    return LessonStatus.values.firstWhere(
      (s) => s.dbValue == value,
      orElse: () => LessonStatus.notStarted,
    );
  }
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.order,
  });

  final TrackId id;
  final String title;
  final String subtitle;
  final int order;

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: TrackId.fromString(json['id'] as String),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      order: json['order'] as int,
    );
  }
}

class ConceptItem {
  const ConceptItem({required this.term, required this.explanation});

  final String term;
  final String explanation;

  factory ConceptItem.fromJson(Map<String, dynamic> json) {
    return ConceptItem(
      term: json['term'] as String,
      explanation: json['explanation'] as String,
    );
  }
}

class ConceptSection {
  const ConceptSection({
    required this.heading,
    this.intro,
    required this.items,
  });

  final String heading;
  final String? intro;
  final List<ConceptItem> items;

  factory ConceptSection.fromJson(Map<String, dynamic> json) {
    return ConceptSection(
      heading: json['heading'] as String,
      intro: json['intro'] as String?,
      items: (json['items'] as List<dynamic>)
          .map((e) => ConceptItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class ComparisonTableData {
  const ComparisonTableData({
    this.title,
    required this.headers,
    required this.rows,
  });

  final String? title;
  final List<String> headers;
  final List<List<String>> rows;

  factory ComparisonTableData.fromJson(Map<String, dynamic> json) {
    return ComparisonTableData(
      title: json['title'] as String?,
      headers: (json['headers'] as List<dynamic>)
          .map((e) => e as String)
          .toList(growable: false),
      rows: (json['rows'] as List<dynamic>)
          .map(
            (row) => (row as List<dynamic>)
                .map((cell) => cell as String)
                .toList(growable: false),
          )
          .toList(growable: false),
    );
  }
}

class WorkedExampleStep {
  const WorkedExampleStep({
    required this.stepNumber,
    required this.title,
    required this.detail,
    this.layerTag,
  });

  final int stepNumber;
  final String title;
  final String detail;
  final String? layerTag;

  factory WorkedExampleStep.fromJson(Map<String, dynamic> json) {
    return WorkedExampleStep(
      stepNumber: json['stepNumber'] as int,
      title: json['title'] as String,
      detail: json['detail'] as String,
      layerTag: json['layerTag'] as String?,
    );
  }
}

class WorkedExample {
  const WorkedExample({
    required this.id,
    required this.title,
    required this.scenario,
    required this.steps,
  });

  final String id;
  final String title;
  final String scenario;
  final List<WorkedExampleStep> steps;

  factory WorkedExample.fromJson(Map<String, dynamic> json) {
    return WorkedExample(
      id: json['id'] as String,
      title: json['title'] as String,
      scenario: json['scenario'] as String,
      steps: (json['steps'] as List<dynamic>)
          .map((e) => WorkedExampleStep.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      options: (json['options'] as List<dynamic>)
          .map((e) => e as String)
          .toList(growable: false),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String,
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.trackId,
    required this.order,
    required this.title,
    required this.estimatedMinutes,
    required this.whyItMatters,
    required this.sections,
    required this.comparisonTables,
    required this.workedExamples,
    required this.quiz,
  });

  final String id;
  final TrackId trackId;
  final int order;
  final String title;
  final int estimatedMinutes;
  final String whyItMatters;
  final List<ConceptSection> sections;
  final List<ComparisonTableData> comparisonTables;
  final List<WorkedExample> workedExamples;
  final List<QuizQuestion> quiz;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      trackId: TrackId.fromString(json['trackId'] as String),
      order: json['order'] as int,
      title: json['title'] as String,
      estimatedMinutes: json['estimatedMinutes'] as int,
      whyItMatters: json['whyItMatters'] as String,
      sections: (json['sections'] as List<dynamic>)
          .map((e) => ConceptSection.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      comparisonTables: (json['comparisonTables'] as List<dynamic>? ?? const [])
          .map((e) => ComparisonTableData.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      workedExamples: (json['workedExamples'] as List<dynamic>)
          .map((e) => WorkedExample.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      quiz: (json['quiz'] as List<dynamic>)
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class CheatSheetCommand {
  const CheatSheetCommand({
    required this.id,
    required this.platform,
    required this.category,
    required this.command,
    required this.description,
    required this.exampleUsage,
    this.notes,
  });

  final String id;
  final OsPlatform platform;
  final CheatSheetCategory category;
  final String command;
  final String description;
  final String exampleUsage;
  final String? notes;

  factory CheatSheetCommand.fromJson(Map<String, dynamic> json) {
    return CheatSheetCommand(
      id: json['id'] as String,
      platform: OsPlatform.fromString(json['platform'] as String),
      category: CheatSheetCategory.fromString(json['category'] as String),
      command: json['command'] as String,
      description: json['description'] as String,
      exampleUsage: json['exampleUsage'] as String,
      notes: json['notes'] as String?,
    );
  }
}

class CurriculumData {
  const CurriculumData({
    required this.tracks,
    required this.lessons,
    required this.cheatsheet,
  });

  final List<Track> tracks;
  final List<Lesson> lessons;
  final List<CheatSheetCommand> cheatsheet;

  Lesson? lessonById(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  Track trackById(TrackId id) {
    return tracks.firstWhere((t) => t.id == id);
  }

  List<QuizQuestion> get allQuizQuestions {
    return lessons.expand((l) => l.quiz).toList(growable: false);
  }

  factory CurriculumData.fromJson(Map<String, dynamic> json) {
    final tracks = (json['tracks'] as List<dynamic>)
        .map((e) => Track.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    final lessons = (json['lessons'] as List<dynamic>)
        .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    final cheatsheet = (json['cheatsheet'] as List<dynamic>)
        .map((e) => CheatSheetCommand.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return CurriculumData(
      tracks: tracks,
      lessons: lessons,
      cheatsheet: cheatsheet,
    );
  }
}

class LessonProgressRecord {
  const LessonProgressRecord({
    required this.lessonId,
    required this.status,
    required this.lastOpenedAt,
    this.completedAt,
  });

  final String lessonId;
  final LessonStatus status;
  final DateTime lastOpenedAt;
  final DateTime? completedAt;

  factory LessonProgressRecord.fromMap(Map<String, Object?> map) {
    final completedRaw = map['completed_at'] as String?;
    return LessonProgressRecord(
      lessonId: map['lesson_id'] as String,
      status: LessonStatus.fromDbValue(map['status'] as String),
      lastOpenedAt: DateTime.parse(map['last_opened_at'] as String),
      completedAt: completedRaw != null ? DateTime.parse(completedRaw) : null,
    );
  }
}

class QuizAttemptRecord {
  const QuizAttemptRecord({
    required this.id,
    required this.lessonId,
    required this.score,
    required this.total,
    required this.completedAt,
  });

  final int id;
  final String lessonId;
  final int score;
  final int total;
  final DateTime completedAt;

  int get percentage => total == 0 ? 0 : ((score / total) * 100).round();

  factory QuizAttemptRecord.fromMap(Map<String, Object?> map) {
    return QuizAttemptRecord(
      id: map['id'] as int,
      lessonId: map['lesson_id'] as String,
      score: map['score'] as int,
      total: map['total'] as int,
      completedAt: DateTime.parse(map['completed_at'] as String),
    );
  }
}
