import 'package:bible_year/injectable.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/model/chapter_split_setting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:watch_it/watch_it.dart';

import '_helper.dart';

const _lukeBookIndex = 41;

Future runChapterSplitTest() async {
  testWidgets('chapter split setting', (t) async {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();
    await configureDependencies(environment: 'integration_test');
    await t.startApp();

    final feedsManager = sl<FeedsManager>();
    final setting = sl<ChapterSplitSetting>();

    /// whole chapters by default
    expect(setting.value, false);
    feedsManager.day = feedsManager.readingPlan.dayOf(_lukeBookIndex, 9);
    await t.pumpAndSettle();
    expectNoText('to verse');

    /// turning it on should keep the place, and show the split reading
    final unreadBefore = feedsManager.feedManagers.firstWhere((fm) => !fm.feed.isRead).reading.chapterName;
    setting.value = true;
    await t.pumpAndSettle();
    expect(feedsManager.feedManagers.firstWhere((fm) => !fm.feed.isRead).reading.chapterName, unreadBefore);

    /// turning it off should not leave a split reading behind
    setting.value = false;
    await t.pumpAndSettle();
    expectNoText('to verse');
    expectNoText('from verse');
    expect(feedsManager.isSplit, false);
  });
}
