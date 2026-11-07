// Generates lib/model/reading_plan_data.dart from a Bible text, so that each day
// of the plan has roughly the same number of words.
//
// Usage: dart run tool/generate_reading_plan.dart <bible.json> [output.dart]
//
// The input is a JSON array of 66 books in canonical order, each shaped like
// {"chapters": [["verse text", ...], ...]}. Only word counts reach the app, not the text.
//
// Days hold consecutive readings, and the division is optimal for the sum of squared
// differences from the mean daily word count, found by dynamic programming. There are two
// plans: in one a day can only start at a chapter, and in the other it can also start at
// one of the verses in chapter_splits.dart, where that brings the days closer together.

import 'dart:convert';
import 'dart:io';

import 'chapter_splits.dart';

// dart format off
const bookKeys = [
  'gen', 'exo', 'lev', 'num', 'deu', 'jos', 'jdg', 'rth', '1sa', '2sa', '1ki', '2ki', '1cr', '2cr', 'ezr', 'neh', 'est',
  'job', 'psa', 'prv', 'ecc', 'sos', 'isa', 'jer', 'lam', 'eze', 'dan', 'hos', 'joe', 'amo', 'obd', 'jon', 'mic', 'nah',
  'hab', 'zep', 'hag', 'zec', 'mal', 'mat', 'mar', 'luk', 'jhn', 'act', 'rom', '1co', '2co', 'gal', 'eph', 'php', 'col',
  '1th', '2th', '1ti', '2ti', 'tit', 'phm', 'heb', 'jam', '1pe', '2pe', '1jn', '2jn', '3jn', 'jud', 'rev',
];
// dart format on

const dayCount = 365;

final wordPattern = RegExp(r"[A-Za-z]+(?:['’-][A-Za-z]+)*");

// a stretch of verses which can not be divided
class Section {
  Section(this.book, this.chapter, this.verse, this.endVerse, this.words);

  final int book; // zero-based
  final int chapter; // one-based
  final int verse; // one-based
  final int endVerse; // inclusive
  final int words;

  bool isChapterContinuedBy(Section next) => next.book == book && next.chapter == chapter;
}

List<Section> readSections(String path, {required bool isSplit}) {
  final books = jsonDecode(File(path).readAsStringSync().replaceFirst('﻿', '')) as List;
  if (books.length != bookKeys.length) throw 'expected ${bookKeys.length} books but found ${books.length}';

  final sections = <Section>[];
  for (final (book, bookJson) in books.indexed) {
    for (final (chapterIndex, chapterJson) in (bookJson['chapters'] as List).indexed) {
      final verses = (chapterJson as List).cast<String>();
      final chapter = chapterIndex + 1;
      final starts = [1, if (isSplit) ...?chapterSplits['${bookKeys[book]}.$chapter']];
      for (final (index, start) in starts.indexed) {
        final end = index + 1 < starts.length ? starts[index + 1] - 1 : verses.length;
        final words = verses
            .sublist(start - 1, end)
            .fold<int>(0, (total, verse) => total + wordPattern.allMatches(verse).length);
        sections.add(Section(book, chapter, start, end, words));
      }
    }
  }
  return sections;
}

// returns the index of the first section of each day
List<int> balance(List<Section> sections, int days) {
  final prefix = List<int>.filled(sections.length + 1, 0);
  for (var i = 0; i < sections.length; i++) {
    prefix[i + 1] = prefix[i] + sections[i].words;
  }
  final target = prefix.last / days;

  double cost(int from, int to) {
    final difference = prefix[to] - prefix[from] - target;
    return difference * difference;
  }

  // best[to] is the lowest cost of splitting the first `to` sections into the current number of days
  var best = List<double>.generate(sections.length + 1, (to) => to == 0 ? 0 : double.infinity);
  final previous = <List<int>>[];
  for (var day = 1; day <= days; day++) {
    final next = List<double>.filled(sections.length + 1, double.infinity);
    final from = List<int>.filled(sections.length + 1, -1);
    for (var to = day; to <= sections.length - (days - day); to++) {
      // a day never needs more than 3x the target, even with a long section at its end
      for (var start = to - 1; start >= day - 1 && prefix[to] - prefix[start] < target * 3; start--) {
        final total = best[start] + cost(start, to);
        if (total < next[to]) {
          next[to] = total;
          from[to] = start;
        }
      }
    }
    best = next;
    previous.add(from);
  }

  final starts = List<int>.filled(days, 0);
  var to = sections.length;
  for (var day = days - 1; day >= 0; day--) {
    to = previous[day][to];
    starts[day] = to;
  }
  return starts;
}

// merges neighbouring sections of the same chapter which are read on the same day
List<Section> toReadings(List<Section> sections) {
  final readings = <Section>[];
  for (final section in sections) {
    if (readings.isNotEmpty && readings.last.isChapterContinuedBy(section)) {
      final last = readings.removeLast();
      readings.add(Section(last.book, last.chapter, last.verse, section.endVerse, last.words + section.words));
    } else {
      readings.add(section);
    }
  }
  return readings;
}

// writes the days of a plan to data, and returns its statistics
String writePlan(StringBuffer data, String name, List<Section> sections) {
  final starts = balance(sections, dayCount);

  final lastVerse = <String, int>{};
  for (final section in sections) {
    lastVerse['${section.book}.${section.chapter}'] = section.endVerse;
  }

  data.writeln('const $name = <List<(int, int, int, int, int)>>[');

  final totals = <int>[];
  final counts = <int>[];
  final splitChapters = <String>{};
  for (var day = 0; day < dayCount; day++) {
    final end = day + 1 < dayCount ? starts[day + 1] : sections.length;
    final readings = toReadings(sections.sublist(starts[day], end));
    totals.add(readings.fold(0, (total, reading) => total + reading.words));
    counts.add(readings.length);
    data.writeln('  [');
    for (final r in readings) {
      final key = '${r.book}.${r.chapter}';
      final endVerse = r.endVerse == lastVerse[key]! ? 0 : r.endVerse;
      if (r.verse > 1 || endVerse > 0) splitChapters.add(key);
      data.writeln('    (${r.book}, ${r.chapter}, ${r.verse}, $endVerse, ${r.words}),');
    }
    data.writeln('  ],');
  }
  data
    ..writeln('];')
    ..writeln();

  final total = totals.fold<int>(0, (t, w) => t + w);
  final mean = total / dayCount;
  int within(double ratio) => totals.where((t) => (t - mean).abs() < mean * ratio).length;
  totals.sort();
  counts.sort();
  return '''
$name: words $total, mean ${mean.round()} words/day
  words/day min ${totals.first}, p5 ${totals[18]}, median ${totals[182]}, p95 ${totals[346]}, max ${totals.last}
  within 10% ${within(.1)}, within 20% ${within(.2)}, within 30% ${within(.3)}
  readings/day min ${counts.first}, median ${counts[182]}, max ${counts.last}
  chapters spanning two days ${splitChapters.length}''';
}

void main(List<String> args) {
  if (args.isEmpty || args.length > 2) {
    stderr.writeln('usage: dart run tool/generate_reading_plan.dart <bible.json> [output.dart]');
    exit(64);
  }

  final data = StringBuffer()
    ..writeln('// GENERATED by tool/generate_reading_plan.dart - DO NOT MODIFY BY HAND')
    ..writeln()
    ..writeln('// the readings of each day, each one of')
    ..writeln('// (zero-based book index, chapter, first verse, last verse or 0 for the end of the chapter, words)')
    ..writeln();
  final stats = [
    writePlan(data, 'wholeChapterDays', readSections(args[0], isSplit: false)),
    writePlan(data, 'splitChapterDays', readSections(args[0], isSplit: true)),
  ];
  File(
    args.length == 2 ? args[1] : 'lib/model/reading_plan_data.dart',
  ).writeAsStringSync('${data.toString().trimRight()}\n');
  stats.forEach(stdout.writeln);
}
