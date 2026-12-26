import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:netops_field_manual/data/curriculum_loader.dart';
import 'package:netops_field_manual/models/content.dart';

void main() {
  late String rawJson;
  late CurriculumData curriculum;

  setUpAll(() {
    final file = File('assets/data/curriculum.json');
    expect(file.existsSync(), isTrue, reason: 'curriculum.json must exist');
    rawJson = file.readAsStringSync();
    curriculum = CurriculumLoader.parseJson(rawJson);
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

    var totalWorkedExamples = 0;
    for (final lesson in curriculum.lessons) {
      expect(lesson.whyItMatters.trim().isNotEmpty, isTrue);
      expect(lesson.sections.length, greaterThanOrEqualTo(2));
      expect(lesson.comparisonTables.isNotEmpty, isTrue);
      for (final table in lesson.comparisonTables) {
        expect(table.headers.isNotEmpty, isTrue,
            reason: '${lesson.id}: table "${table.title}" must have headers');
        for (var r = 0; r < table.rows.length; r++) {
          expect(
            table.rows[r].length,
            table.headers.length,
            reason:
                '${lesson.id}: table "${table.title}" row $r length mismatch',
          );
        }
      }
      expect(
        lesson.workedExamples.length,
        greaterThanOrEqualTo(2),
        reason: '${lesson.id} must have at least 2 worked examples',
      );
      totalWorkedExamples += lesson.workedExamples.length;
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
    expect(totalWorkedExamples, greaterThanOrEqualTo(32));
  });

  test('curriculum text has clean typography and balanced inline formatting',
      () {
    expect(rawJson.contains('\u2014'), isFalse,
        reason: 'Em dash (\\u2014) is disallowed in curriculum.json');
    expect(rawJson.contains('\u2013'), isFalse,
        reason: 'En dash (\\u2013) is disallowed in curriculum.json');
    for (final quote in ['\u2018', '\u2019', '\u201C', '\u201D']) {
      expect(rawJson.contains(quote), isFalse,
          reason: 'Curly quote $quote is disallowed in curriculum.json');
    }

    final boldPattern = RegExp(r'\*\*[^*]+\*\*');
    void checkText(String value, String context) {
      expect(boldPattern.hasMatch(value), isFalse,
          reason: 'Raw **bold** marker found in $context');
      final backtickCount = '`'.allMatches(value).length;
      expect(backtickCount.isEven, isTrue,
          reason: 'Unclosed backtick in $context');
    }

    for (final lesson in curriculum.lessons) {
      checkText(lesson.title, '${lesson.id}.title');
      checkText(lesson.whyItMatters, '${lesson.id}.whyItMatters');
      for (final section in lesson.sections) {
        checkText(section.heading, '${lesson.id}.${section.heading}');
        if (section.intro != null) {
          checkText(section.intro!, '${lesson.id}.${section.heading}.intro');
        }
        for (final item in section.items) {
          checkText(item.term, '${lesson.id}.${section.heading}.term');
          checkText(
            item.explanation,
            '${lesson.id}.${section.heading}.${item.term}',
          );
        }
      }
      for (final table in lesson.comparisonTables) {
        if (table.title != null) {
          checkText(table.title!, '${lesson.id}.table.${table.title}');
        }
        for (final h in table.headers) {
          checkText(h, '${lesson.id}.table.${table.title}.header');
        }
        for (final row in table.rows) {
          for (final cell in row) {
            checkText(cell, '${lesson.id}.table.${table.title}.cell');
          }
        }
      }
      for (final ex in lesson.workedExamples) {
        checkText(ex.title, '${lesson.id}.${ex.id}.title');
        checkText(ex.scenario, '${lesson.id}.${ex.id}.scenario');
        for (final step in ex.steps) {
          checkText(step.title, '${lesson.id}.${ex.id}.${step.title}');
          checkText(step.detail, '${lesson.id}.${ex.id}.${step.title}.detail');
          if (step.layerTag != null) {
            checkText(
              step.layerTag!,
              '${lesson.id}.${ex.id}.${step.title}.layerTag',
            );
          }
        }
      }
      for (final q in lesson.quiz) {
        checkText(q.prompt, '${lesson.id}.${q.id}.prompt');
        for (final opt in q.options) {
          checkText(opt, '${lesson.id}.${q.id}.option');
        }
        checkText(q.explanation, '${lesson.id}.${q.id}.explanation');
      }
    }

    for (final cmd in curriculum.cheatsheet) {
      checkText(cmd.command, '${cmd.id}.command');
      checkText(cmd.description, '${cmd.id}.description');
      checkText(cmd.exampleUsage, '${cmd.id}.exampleUsage');
      if (cmd.notes != null) {
        checkText(cmd.notes!, '${cmd.id}.notes');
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
