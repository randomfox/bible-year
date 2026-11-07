import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/model/feed.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_it/watch_it.dart';

class Helper {
  static Future clearSharedPrefs() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }

  static void initialiseFeeds() {
    final baseDateTime = DateTime(2026, 7, 12);
    final feedsManager = sl<FeedsManager>();
    feedsManager.day = feedsManager.readingPlan.dayOf(1, 30); // a day in the middle of Exodus
    for (final (index, feedManager) in feedsManager.feedManagers.indexed) {
      feedManager.feed = Feed(
        bookKey: feedManager.feed.bookKey,
        chapter: feedManager.feed.chapter,
        verse: feedManager.feed.verse,
        isRead: index == 0,
        dateModified: baseDateTime.add(Duration(minutes: index)),
      );
    }
  }
}
