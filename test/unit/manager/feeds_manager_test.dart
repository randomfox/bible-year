import 'package:bible_year/manager/feed_store_manager.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/model/chapter_split_setting.dart';
import 'package:bible_year/model/feed.dart';
import 'package:bible_year/model/reading.dart';
import 'package:bible_year/model/reading_plan.dart';
import 'package:bible_year/service/date_time_service.dart';
import 'package:bible_year/service/stub/stub_date_time_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:watch_it/watch_it.dart';

import '../test_data.dart';
import 'feeds_manager_test.mocks.dart';

class _Module extends ReadingPlansModule {}

@GenerateNiceMocks([MockSpec<FeedStoreManager>()])
void main() async {
  late StubDateTimeService dateTimeService;
  late FeedsManager testee;
  late MockFeedStoreManager mockFeedStoreManager;
  late ChapterSplitSetting chapterSplitSetting;

  FeedsManager newTestee() => FeedsManager(chapterSplitSetting, mockFeedStoreManager, testPlans);

  setUpAll(() {
    dateTimeService = StubDateTimeService();
    sl.registerSingleton<DateTimeService>(dateTimeService);
    provideDummy(r0);
  });

  setUp(() {
    dateTimeService.reset();
    mockFeedStoreManager = MockFeedStoreManager();
    chapterSplitSetting = ChapterSplitSetting()..value = true;
    when(mockFeedStoreManager.loadDay()).thenReturn(0);
    when(mockFeedStoreManager.loadIsSplit()).thenReturn(true);
    when(mockFeedStoreManager.load(any)).thenAnswer((i) => Feed(bookKey: (i.positionalArguments[0] as Reading).book.key));
    testee = newTestee();
  });

  group('property', () {
    test('day should load from store', () {
      when(mockFeedStoreManager.loadDay()).thenReturn(1);
      expect(newTestee().day, 1);
    });

    test('day should guard against a value outside the plan', () {
      when(mockFeedStoreManager.loadDay()).thenReturn(999);
      expect(newTestee().day, 2);
    });

    test('feedManagers should be the readings of the day', () {
      expect(testee.feedManagers.map((fm) => fm.reading.key), ['b0.1', 'b1.1']);
    });

    test('areChaptersRead and chaptersToRead', () {
      expect(testee.areChaptersRead, false);
      expect(testee.chaptersToRead, 2);
      testee.feedManagers[0].toggleIsRead();
      expect(testee.areChaptersRead, false);
      expect(testee.chaptersToRead, 1);
      testee.feedManagers[1].toggleIsRead();
      expect(testee.areChaptersRead, true);
      expect(testee.chaptersToRead, 0);
    });

    test('progress should count words read', () {
      expect(testee.progress, 0);
      testee.feedManagers[0].toggleIsRead();
      expect(testee.progress, 0.2);
      testee.feedManagers[1].toggleIsRead();
      expect(testee.progress, 0.3);
    });

    group('lastModifiedFeed', () {
      test('should initialise from store', () {
        when(mockFeedStoreManager.load(any)).thenAnswer((i) {
          final reading = i.positionalArguments[0] as Reading;
          final hour = identical(reading.book, b0) ? 1 : 2;
          return Feed(bookKey: reading.book.key, dateModified: DateTime(2025, 1, 1, hour));
        });
        testee = newTestee();
        expect(testee.lastModifiedFeed, testee.feedManagers[1].feed);
      });

      test('should update on toggle', () {
        testee.feedManagers[0].toggleIsRead();
        expect(testee.lastModifiedFeed, testee.feedManagers[0].feed);
        testee.feedManagers[1].toggleIsRead();
        expect(testee.lastModifiedFeed, testee.feedManagers[1].feed);
      });
    });
  });

  test('updating a feed should store it and notify', () {
    var notified = false;
    testee.addListener(() => notified = true);
    final fm = testee.feedManagers[1];
    fm.toggleIsRead();
    verify(mockFeedStoreManager.save(fm.reading, fm.feed)).called(1);
    expect(notified, true);
  });

  group('day set', () {
    test('should do nothing if unchanged', () {
      testee.day = 0;
      verifyNever(mockFeedStoreManager.saveDay(any));
    });

    test('should store the day, forget the old day and load the new feeds', () {
      final oldFeedManagers = testee.feedManagers;
      var notified = false;
      testee.addListener(() => notified = true);
      oldFeedManagers[0].toggleIsRead();
      testee.day = 2;
      verify(mockFeedStoreManager.saveDay(2)).called(1);
      verify(mockFeedStoreManager.clear(oldFeedManagers[0].reading)).called(1);
      verify(mockFeedStoreManager.clear(oldFeedManagers[1].reading)).called(1);
      expect(testee.day, 2);
      expect(testee.feedManagers.map((fm) => fm.reading.key), ['b1.2.6', 'b1.3']);
      expect(testee.lastModifiedFeed, null);
      expect(notified, true);
    });
  });

  group('advanceDay', () {
    test('should go to the next day', () {
      testee.advanceDay();
      expect(testee.day, 1);
    });

    test('should start the plan over after the last day', () {
      testee.day = 2;
      testee.advanceDay();
      expect(testee.day, 0);
    });
  });

  group('chaptersToReadWithNextDays', () {
    test('should count the real readings of the following days', () {
      expect(testee.chaptersToReadWithNextDays(0), 2);
      expect(testee.chaptersToReadWithNextDays(1), 3);
      expect(testee.chaptersToReadWithNextDays(2), 5);
      testee.feedManagers[0].toggleIsRead();
      expect(testee.chaptersToReadWithNextDays(2), 4);
    });

    test('should wrap around the end of the plan', () {
      testee.day = 2;
      expect(testee.chaptersToReadWithNextDays(1), 4);
    });
  });

  group('chapter split setting', () {
    List<String> keys() => testee.feedManagers.map((fm) => fm.reading.key).toList();
    List<bool> reads() => testee.feedManagers.map((fm) => fm.feed.isRead).toList();
    void readAll() {
      for (final fm in testee.feedManagers) {
        fm.toggleIsRead();
      }
    }

    void startOn({required bool isSplit, required int day}) {
      chapterSplitSetting = ChapterSplitSetting()..value = isSplit;
      when(mockFeedStoreManager.loadIsSplit()).thenReturn(isSplit);
      when(mockFeedStoreManager.loadDay()).thenReturn(day);
      testee = newTestee();
    }

    test('should use the plan the stored day belongs to, even if the setting has not loaded yet', () {
      chapterSplitSetting = ChapterSplitSetting();
      testee = newTestee();
      expect(testee.isSplit, true);
      chapterSplitSetting.value = true; // now loaded
      verifyNever(mockFeedStoreManager.saveIsSplit(any));
      expect(testee.day, 0);
    });

    test('should store the plan and day on change, and forget the old readings', () {
      startOn(isSplit: false, day: 1);
      final oldReading = testee.feedManagers.first.reading;
      var notified = false;
      testee.addListener(() => notified = true);
      chapterSplitSetting.value = true;
      expect(testee.isSplit, true);
      verify(mockFeedStoreManager.saveIsSplit(true)).called(1);
      verify(mockFeedStoreManager.saveDay(1)).called(1);
      verify(mockFeedStoreManager.clear(oldReading)).called(1);
      expect(notified, true);
    });

    test('whole to split: should go to the start of the next unread chapter', () {
      startOn(isSplit: false, day: 1);
      chapterSplitSetting.value = true;
      expect(testee.day, 1);
      expect(keys(), ['b1.2']);
      expect(reads(), [false]);
    });

    test('whole to split: should keep earlier readings of the new day read', () {
      startOn(isSplit: false, day: 2);
      chapterSplitSetting.value = true;
      expect(testee.day, 2);
      expect(keys(), ['b1.2.6', 'b1.3']);
      expect(reads(), [true, false]);
    });

    test('whole to split: when all read, should go past the whole of the chapter', () {
      startOn(isSplit: false, day: 1);
      readAll();
      chapterSplitSetting.value = true;
      expect(testee.day, 2);
      expect(keys(), ['b1.2.6', 'b1.3']);
      expect(reads(), [true, false]);
    });

    test('split to whole: a partly read chapter should become unread, so none of it is skipped', () {
      startOn(isSplit: true, day: 1);
      readAll();
      chapterSplitSetting.value = false;
      expect(testee.day, 1);
      expect(keys(), ['b1.2']);
      expect(reads(), [false]);
    });

    test('split to whole: should go to the next unread chapter', () {
      startOn(isSplit: true, day: 2);
      testee.feedManagers.first.toggleIsRead();
      chapterSplitSetting.value = false;
      expect(testee.day, 2);
      expect(keys(), ['b1.3']);
      expect(reads(), [false]);
    });

    test('split to whole: should stay all read when the place is read too', () {
      startOn(isSplit: true, day: 2);
      readAll();
      chapterSplitSetting.value = false;
      expect(testee.day, 2);
      expect(reads(), [true]);
      expect(testee.areChaptersRead, true);
    });

    group('on the real plans', () {
      final plans = _Module().readingPlans;

      FeedsManager start({required bool isSplit, required int day}) {
        chapterSplitSetting = ChapterSplitSetting()..value = isSplit;
        when(mockFeedStoreManager.loadIsSplit()).thenReturn(isSplit);
        when(mockFeedStoreManager.loadDay()).thenReturn(day);
        return FeedsManager(chapterSplitSetting, mockFeedStoreManager, plans);
      }

      for (final fromSplit in [false, true]) {
        test('switching from ${fromSplit ? 'split' : 'whole'} on any day should never skip the next unread chapter', () {
          for (var day = 0; day < 365; day++) {
            final manager = start(isSplit: fromSplit, day: day);
            final first = manager.feedManagers.first.reading;
            chapterSplitSetting.value = !fromSplit;
            final next = manager.feedManagers.firstWhere((fm) => !fm.feed.isRead).reading;
            expect(next.book, first.book, reason: 'day ${day + 1}');
            expect(next.chapter, first.chapter, reason: 'day ${day + 1}');
          }
        });
      }
    });
  });

  group('setShared', () {
    test('should move to the plan and day, and update the setting without moving again', () {
      chapterSplitSetting = ChapterSplitSetting()..value = false;
      when(mockFeedStoreManager.loadIsSplit()).thenReturn(false);
      testee = newTestee();
      testee.setShared(isSplit: true, day: 2);
      expect(testee.isSplit, true);
      expect(testee.day, 2);
      expect(chapterSplitSetting.value, true);
      expect(testee.feedManagers.map((fm) => fm.reading.key), ['b1.2.6', 'b1.3']);
      verify(mockFeedStoreManager.saveIsSplit(true)).called(1);
    });

    test('should do nothing if already there', () {
      testee.setShared(isSplit: true, day: 0);
      verifyNever(mockFeedStoreManager.saveIsSplit(any));
    });
  });
}
