import 'package:bible_year/model/book.dart';
import 'package:bible_year/model/reading_plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_data.dart';

class _Module extends ReadingPlansModule {}

void main() {
  group('with test data', () {
    final testee = testPlan;

    test('dayCount and totalWords', () {
      expect(testee.dayCount, 3);
      expect(testee.totalWords, 500);
    });

    test('readingsOn', () {
      expect(testee.readingsOn(0).map((r) => r.key), ['b0.1', 'b1.1']);
      expect(testee.readingsOn(1).map((r) => r.key), ['b1.2']);
      expect(testee.readingsOn(2).map((r) => r.key), ['b1.2.6', 'b1.3']);
    });

    test('wordsOn', () {
      expect(testee.wordsOn(0), 150);
      expect(testee.wordsOn(1), 200);
      expect(testee.wordsOn(2), 150);
    });

    test('progressTo', () {
      expect(testee.progressTo(0, 0), 0);
      expect(testee.progressTo(1, 0), 0.3);
      expect(testee.progressTo(1, 100), 0.5);
      expect(testee.progressTo(2, 150), 1);
    });

    test('dayOf should find the first day with the chapter', () {
      expect(testee.dayOf(0, 1), 0);
      expect(testee.dayOf(1, 1), 0);
      expect(testee.dayOf(1, 2), 1);
      expect(testee.dayOf(1, 3), 2);
    });

    test('labelOn', () {
      expect(testee.labelOn(0), 'Book 0 1 – Book 1 1');
      expect(testee.labelOn(1), 'Book 1 2 to verse 5');
      expect(testee.labelOn(2), 'Book 1 2:6–3');
    });
  });

  test('lastDayOf should find the last day with the chapter', () {
    expect(testPlan.lastDayOf(1, 1), 0);
    expect(testPlan.lastDayOf(1, 2), 2);
    expect(testPlan.dayOf(1, 2), 1);
  });

  for (final (name, testee, maxDeviation, within20Percent) in [
    ('whole chapter plan', _Module().readingPlans.wholeChapters, 0.35, 340),
    ('split chapter plan', _Module().readingPlans.splitChapters, 0.3, 345),
  ]) {
    group('the $name', () {
      final days = [for (var day = 0; day < testee.dayCount; day++) day];
      final readings = days.expand(testee.readingsOn).toList();

      test('should have 365 days, none empty', () {
        expect(testee.dayCount, 365);
        expect(days.every((day) => testee.readingsOn(day).isNotEmpty), true);
      });

      test('should have all the books', () {
        expect(testee.books.length, 66);
        expect(testee.books.totalChapters, 1189);
      });

      test('should visit every chapter once and in order, with split chapters read to their end', () {
        var index = 0;
        for (final Book book in testee.books) {
          for (var chapter = 1; chapter <= book.chapterCount; chapter++) {
            var nextVerse = 1;
            while (true) {
              final reading = readings[index++];
              expect(reading.book, book, reason: reading.name);
              expect(reading.chapter, chapter, reason: reading.name);
              expect(reading.verse, nextVerse, reason: reading.name);
              if (!reading.isContinued) break;
              nextVerse = reading.endVerse + 1;
            }
          }
        }
        expect(index, readings.length);
      });

      test('should only split a chapter across days', () {
        for (final day in days) {
          final keys = testee.readingsOn(day).map((r) => '${r.book.key}.${r.chapter}');
          expect(keys.toSet().length, keys.length, reason: 'day ${day + 1}');
        }
      });

      test('should have days of roughly equal word count', () {
        final mean = testee.totalWords / testee.dayCount;
        final deviations = days.map((day) => (testee.wordsOn(day) - mean).abs() / mean).toList();
        expect(deviations.every((deviation) => deviation < maxDeviation), true);
        expect(deviations.where((deviation) => deviation < 0.2).length, greaterThanOrEqualTo(within20Percent));
      });

      test('dayOf should find the first day of every reading', () {
        for (final day in days) {
          for (final r in testee.readingsOn(day).where((r) => r.verse == 1)) {
            expect(testee.dayOf(testee.books.indexOf(r.book), r.chapter), day, reason: r.name);
          }
        }
      });
    });
  }

  test('the whole chapter plan should not split any chapter', () {
    final testee = _Module().readingPlans.wholeChapters;
    for (var day = 0; day < testee.dayCount; day++) {
      expect(testee.readingsOn(day).every((r) => r.verse == 1 && !r.isContinued), true, reason: 'day ${day + 1}');
    }
  });

  test('the split chapter plan should be closer to the mean than the whole chapter plan', () {
    double spread(ReadingPlan plan) {
      final mean = plan.totalWords / plan.dayCount;
      var total = 0.0;
      for (var day = 0; day < plan.dayCount; day++) {
        total += (plan.wordsOn(day) - mean) * (plan.wordsOn(day) - mean);
      }
      return total;
    }

    final plans = _Module().readingPlans;
    expect(spread(plans.splitChapters), lessThan(spread(plans.wholeChapters)));
  });
}
