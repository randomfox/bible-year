import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'book.dart';
import 'reading.dart';
import 'reading_list.dart';
import 'reading_plan_data.dart';

// the whole Bible split into days of roughly equal word count, without state
@immutable
final class ReadingPlan {
  ReadingPlan(this.books, List<List<(int, int, int, int, int)>> days)
    : _days = [
        for (final day in days)
          [
            for (final (bookIndex, chapter, verse, endVerse, words) in day)
              Reading(books[bookIndex], chapter, verse, endVerse, words),
          ],
      ] {
    var total = 0;
    for (final day in _days) {
      _wordsBeforeDay.add(total);
      total += day.fold(0, (t, reading) => t + reading.words);
    }
    _wordsBeforeDay.add(total);
  }

  final ReadingList books;
  final List<List<Reading>> _days;
  final List<int> _wordsBeforeDay = [];

  int get dayCount => _days.length;
  int get totalWords => _wordsBeforeDay.last;

  /// methods, where day is zero-based
  double progressTo(int day, int wordsReadOnDay) => (_wordsBeforeDay[day] + wordsReadOnDay) / totalWords;
  List<Reading> readingsOn(int day) => _days[day];
  int wordsOn(int day) => _wordsBeforeDay[day + 1] - _wordsBeforeDay[day];

  // the first day with any of the chapter, which is one-based
  int dayOf(int bookIndex, int chapter) {
    final book = books[bookIndex];
    return _days.indexWhere((day) => day.any((reading) => identical(reading.book, book) && reading.chapter == chapter));
  }

  // the last day with any of the chapter, which is one-based
  int lastDayOf(int bookIndex, int chapter) {
    final book = books[bookIndex];
    return _days.lastIndexWhere(
      (day) => day.any((reading) => identical(reading.book, book) && reading.chapter == chapter),
    );
  }

  // e.g. Genesis 3, Genesis 1–3, Luke 9:28–10, or Ruth 4 – 1 Samuel 2
  String labelOn(int day) {
    final readings = _days[day];
    final first = readings.first;
    final last = readings.last;
    if (identical(first, last)) return first.name;
    if (!identical(first.book, last.book)) return '${first.startReference} – ${last.endReference}';
    return '${first.startReference}–${last.endReference.substring(last.book.name.length + 1)}';
  }
}

const bibleBooks = [
  Book('gen', 'Genesis', 50),
  Book('exo', 'Exodus', 40),
  Book('lev', 'Leviticus', 27),
  Book('num', 'Numbers', 36),
  Book('deu', 'Deuteronomy', 34),
  Book('jos', 'Joshua', 24),
  Book('jdg', 'Judges', 21),
  Book('rth', 'Ruth', 4),
  Book('1sa', '1 Samuel', 31),
  Book('2sa', '2 Samuel', 24),
  Book('1ki', '1 Kings', 22),
  Book('2ki', '2 Kings', 25),
  Book('1cr', '1 Chronicles', 29),
  Book('2cr', '2 Chronicles', 36),
  Book('ezr', 'Ezra', 10),
  Book('neh', 'Nehemiah', 13),
  Book('est', 'Esther', 10),
  Book('job', 'Job', 42),
  Book('psa', 'Psalm', 150),
  Book('prv', 'Proverbs', 31),
  Book('ecc', 'Ecclesiastes', 12),
  Book('sos', 'Song of Solomon', 8),
  Book('isa', 'Isaiah', 66),
  Book('jer', 'Jeremiah', 52),
  Book('lam', 'Lamentations', 5),
  Book('eze', 'Ezekiel', 48),
  Book('dan', 'Daniel', 12),
  Book('hos', 'Hosea', 14),
  Book('joe', 'Joel', 3),
  Book('amo', 'Amos', 9),
  Book('obd', 'Obadiah', 1),
  Book('jon', 'Jonah', 4),
  Book('mic', 'Micah', 7),
  Book('nah', 'Nahum', 3),
  Book('hab', 'Habakkuk', 3),
  Book('zep', 'Zephaniah', 3),
  Book('hag', 'Haggai', 2),
  Book('zec', 'Zechariah', 14),
  Book('mal', 'Malachi', 4),
  Book('mat', 'Matthew', 28),
  Book('mar', 'Mark', 16),
  Book('luk', 'Luke', 24),
  Book('jhn', 'John', 21),
  Book('act', 'Acts', 28),
  Book('rom', 'Romans', 16),
  Book('1co', '1 Corinthians', 16),
  Book('2co', '2 Corinthians', 13),
  Book('gal', 'Galatians', 6),
  Book('eph', 'Ephesians', 6),
  Book('php', 'Philippians', 4),
  Book('col', 'Colossians', 4),
  Book('1th', '1 Thessalonians', 5),
  Book('2th', '2 Thessalonians', 3),
  Book('1ti', '1 Timothy', 6),
  Book('2ti', '2 Timothy', 4),
  Book('tit', 'Titus', 3),
  Book('phm', 'Philemon', 1),
  Book('heb', 'Hebrews', 13),
  Book('jam', 'James', 5),
  Book('1pe', '1 Peter', 5),
  Book('2pe', '2 Peter', 3),
  Book('1jn', '1 John', 5),
  Book('2jn', '2 John', 1),
  Book('3jn', '3 John', 1),
  Book('jud', 'Jude', 1),
  Book('rev', 'Revelation', 22),
];

// the same Bible with days of whole chapters, or with days closer in length by splitting some long chapters
@immutable
final class ReadingPlans {
  const ReadingPlans(this.wholeChapters, this.splitChapters);

  final ReadingPlan wholeChapters;
  final ReadingPlan splitChapters;

  ReadingPlan of({required bool isSplit}) => isSplit ? splitChapters : wholeChapters;
}

@module
abstract class ReadingPlansModule {
  @lazySingleton
  ReadingPlans get readingPlans {
    final books = ReadingList('bible', 'Bible', bibleBooks);
    return ReadingPlans(ReadingPlan(books, wholeChapterDays), ReadingPlan(books, splitChapterDays));
  }
}
