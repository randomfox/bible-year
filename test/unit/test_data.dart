import 'package:bible_year/model/bible_reader.dart';
import 'package:bible_year/model/bible_reader_key.dart';
import 'package:bible_year/model/bible_reader_type.dart';
import 'package:bible_year/model/book.dart';
import 'package:bible_year/model/book_key_externaliser.dart';
import 'package:bible_year/model/reading.dart';
import 'package:bible_year/model/reading_list.dart';
import 'package:bible_year/model/reading_plan.dart';
import 'package:bible_year/model/url_template.dart';

const b0 = Book('b0', 'Book 0', 1);
const b1 = Book('b1', 'Book 1', 3);
const b2 = Book('b2', 'Book 2', 5);

final rl0 = ReadingList('rl0', 'Reading List 0', const [b0]);
final rl1 = ReadingList('rl1', 'Reading List 1', const [b0, b1]);

const r0 = Reading(b0, 1, 1, 0, 100);
const r1 = Reading(b1, 2, 1, 5, 200);
const r2 = Reading(b1, 2, 6, 0, 100);

// day 0 is b0:1 and b1:1, day 1 is b1:2 to verse 5, day 2 is b1:2 from verse 6 and b1:3
ReadingPlan get testPlan => ReadingPlan(rl1, const [
  [(0, 1, 1, 0, 100), (1, 1, 1, 0, 50)],
  [(1, 2, 1, 5, 200)],
  [(1, 2, 6, 0, 100), (1, 3, 1, 0, 50)],
]);

// day 0 is b0:1 and b1:1, day 1 is b1:2, day 2 is b1:3
ReadingPlan get testWholePlan => ReadingPlan(rl1, const [
  [(0, 1, 1, 0, 100), (1, 1, 1, 0, 50)],
  [(1, 2, 1, 0, 300)],
  [(1, 3, 1, 0, 50)],
]);

ReadingPlans get testPlans => ReadingPlans(testWholePlan, testPlan);

final noneBibleReader = BibleReader(
  key: BibleReaderKey.none,
  type: BibleReaderType.none,
  name: '',
  certifiedPlatforms: const [],
  urlTemplate: UrlTemplate(''),
);

final blbBibleReader = BibleReader(
  key: BibleReaderKey.blueLetterApp,
  type: BibleReaderType.app,
  name: 'name',
  certifiedPlatforms: const [],
  urlTemplate: UrlTemplate.byPlatform(android: 'blb://android/BOOK/CHAPTER', iOS: 'blb://ios/BOOK/CHAPTER'),
  urlVersePath: '/VERSE',
  bookKeyExternaliser: BookKeyExternaliser.blueLetter,
);
