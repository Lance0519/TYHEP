import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:netops_field_manual/data/curriculum_loader.dart';
import 'package:netops_field_manual/models/content.dart';

void main() {
  late CurriculumData curriculum;

  setUpAll(() {
    final file = File('assets/data/curriculum.json');
    expect(file.existsSync(), isTrue, reason: 'curriculum.json must exist');
    curriculum = CurriculumLoader.parseJson(file.readAsStringSync());
  });

  test('has 4 ordered tracks and 16 lessons (4 per track)', () {
    expect(curriculum.tracks.length, 4);
    expect(curriculum.lessons.length, 16);

    final ids = curriculum.lessons.map((l) => l.id).toSet();
    expect(ids.length, 16, reason: 'Lesson IDs must be unique');

    for (final track in TrackId.values) {
      final count = curriculum.lessons.where((l) => l.trackId == track).length;
      expect(count, 4, reason: 'Track ${track.value} must have 4 lessons');
    }
  });

  test('preserves seed lesson os-basics and its required blueprint', () {
    final osBasics = curriculum.lessonById('os-basics');
    expect(osBasics, isNotNull);
    expect(osBasics!.trackId, TrackId.os);
    expect(osBasics.order, 1);
    expect(osBasics.title, 'Operating Systems Basics');
    expect(osBasics.sections.length, greaterThanOrEqualTo(2));
    expect(osBasics.comparisonTables.isNotEmpty, isTrue);
    expect(osBasics.workedExamples.isNotEmpty, isTrue);
    expect(osBasics.workedExamples.first.steps.length, 5);
    expect(osBasics.quiz.length, 5);
  });

  test('all 80 quiz questions and worked examples are structurally valid', () {
    expect(curriculum.allQuizQuestions.length, 80);

    for (final lesson in curriculum.lessons) {
      expect(lesson.whyItMatters.trim().isNotEmpty, isTrue);
      expect(lesson.sections.length, greaterThanOrEqualTo(2));
      expect(lesson.comparisonTables.isNotEmpty, isTrue);
      expect(lesson.workedExamples.isNotEmpty, isTrue);
      for (final ex in lesson.workedExamples) {
        expect(ex.steps.length, greaterThanOrEqualTo(5));
      }
      expect(lesson.quiz.length, 5);
      for (final q in lesson.quiz) {
        expect(q.prompt.trim().isNotEmpty, isTrue);
        expect(q.options.length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.explanation.trim().isNotEmpty, isTrue);
      }
    }
  });

  test('cheatsheet contains >=38 unique commands and all seed essentials', () {
    expect(curriculum.cheatsheet.length, greaterThanOrEqualTo(38));

    final cmdNames =
        curriculum.cheatsheet.map((c) => c.command.toLowerCase()).toSet();
    expect(cmdNames.length, curriculum.cheatsheet.length);

    final requiredSeed = [
      'ipconfig /all',
      'ping',
      'tracert',
      'tasklist',
      'netstat -ano',
      'ip a',
      'ss -tulnp',
      'ps aux',
      'chmod',
      'ping -c 4',
    ];
    for (final cmd in requiredSeed) {
      expect(
        cmdNames.contains(cmd.toLowerCase()),
        isTrue,
        reason: 'Missing required seed command: $cmd',
      );
    }

    final platforms = curriculum.cheatsheet.map((c) => c.platform).toSet();
    final categories = curriculum.cheatsheet.map((c) => c.category).toSet();
    expect(platforms, containsAll(OsPlatform.values));
    expect(categories, containsAll(CheatSheetCategory.values));
  });
}
