import 'package:bible_year/manager/feed_manager.dart';
import 'package:bible_year/model/feed.dart';
import 'package:bible_year/service/date_time_service.dart';
import 'package:bible_year/service/stub/stub_date_time_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watch_it/watch_it.dart';

import '../test_data.dart';

void main() async {
  late StubDateTimeService dateTimeService;
  late FeedManager testee;
  late Feed feed;

  setUpAll(() {
    dateTimeService = StubDateTimeService();
    sl.registerSingleton<DateTimeService>(dateTimeService);
  });

  setUp(() {
    dateTimeService.reset();
    feed = Feed(bookKey: b1.key, chapter: 2);
    testee = FeedManager(r1, feed);
  });

  group('property', () {
    test('book get', () {
      expect(testee.book, b1);
    });

    test('reading get', () {
      expect(testee.reading, r1);
    });

    test('state get', () {
      expect(testee.feed, feed);
    });

    test('state set', () {
      final feed0 = Feed(bookKey: b0.key);
      testee.feed = feed0;
      expect(testee.feed, feed0);
    });
  });

  test('toggleIsRead should toggle and set dateModified', () {
    expect(testee.feed.dateModified, null);
    testee.toggleIsRead();
    expect(testee.feed.isRead, true);
    expect(testee.feed.dateModified, dateTimeService.now);
    testee.toggleIsRead();
    expect(testee.feed.isRead, false);
  });
}
