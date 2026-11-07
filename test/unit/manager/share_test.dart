import 'dart:convert';

import 'package:bible_year/manager/catchup_manager.dart';
import 'package:bible_year/manager/feed_store_manager.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/manager/json_encoding_manager.dart';
import 'package:bible_year/manager/share_in_manager.dart';
import 'package:bible_year/manager/share_out_manager.dart';
import 'package:bible_year/model/chapter_split_setting.dart';
import 'package:bible_year/model/reading_plan.dart';
import 'package:bible_year/service/app_service.dart';
import 'package:bible_year/service/date_time_service.dart';
import 'package:bible_year/service/stub/stub_date_time_service.dart';
import 'package:bible_year/service/store_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:watch_it/watch_it.dart';

import '../test_data.dart';
import 'share_test.mocks.dart';

class _Module extends ReadingPlansModule {}

@GenerateNiceMocks([MockSpec<AppService>(), MockSpec<CatchupManager>(), MockSpec<StoreService>()])
void main() {
  final dateModified = DateTime(2026, 1, 2, 3);
  final virtualAllDoneDate = DateTime(2025, 12, 30);
  late MockAppService mockAppService;
  late MockCatchupManager mockCatchupManager;

  setUpAll(() {
    sl.registerSingleton<DateTimeService>(StubDateTimeService());
  });

  setUp(() {
    mockAppService = MockAppService();
    mockCatchupManager = MockCatchupManager();
    when(mockAppService.version).thenReturn('1.2.3');
    when(mockCatchupManager.virtualAllDoneDate).thenReturn(virtualAllDoneDate);
  });

  test('sync-out sync-in interaction: should transfer across', () {
    final mockOutStoreService = MockStoreService();
    when(mockOutStoreService.get('day')).thenReturn(2);
    when(mockOutStoreService.get('day.isSplit')).thenReturn(true);
    when(mockOutStoreService.get('b1.3.isRead')).thenReturn(true);
    when(mockOutStoreService.get('b1.3.dateModified')).thenReturn(dateModified);
    final outFeedsManager = FeedsManager(ChapterSplitSetting()..value = true, FeedStoreManager(mockOutStoreService), testPlans);
    final chapterSplitSetting = ChapterSplitSetting();
    final inFeedsManager = FeedsManager(chapterSplitSetting, FeedStoreManager(MockStoreService()), testPlans);
    final shareInManager = ShareInManager(mockAppService, mockCatchupManager, inFeedsManager, testPlans);
    final shareOutManager = ShareOutManager(mockAppService, mockCatchupManager, outFeedsManager);

    // AI fails to improve this code!?
    DateTime? capturedDate;
    when(mockCatchupManager.virtualAllDoneDate = any).thenAnswer((invocation) {
      capturedDate = invocation.positionalArguments[0] as DateTime;
    });

    shareInManager.sync(shareOutManager.getJson());

    expect(inFeedsManager.isSplit, true);
    expect(chapterSplitSetting.value, true);
    expect(inFeedsManager.day, 2);
    final feed0 = inFeedsManager.feedManagers[0].feed;
    final feed1 = inFeedsManager.feedManagers[1].feed;
    expect(feed0.bookKey, b1.key);
    expect(feed0.chapter, 2);
    expect(feed0.verse, 6);
    expect(feed0.isRead, false);
    expect(feed0.dateModified, null);
    expect(feed1.bookKey, b1.key);
    expect(feed1.chapter, 3);
    expect(feed1.verse, 1);
    expect(feed1.isRead, true);
    expect(feed1.dateModified?.millisecondsSinceEpoch, dateModified.millisecondsSinceEpoch);
    expect(inFeedsManager.lastModifiedFeed, feed1);
    expect(capturedDate?.millisecondsSinceEpoch, virtualAllDoneDate.millisecondsSinceEpoch);
  });

  test('the busiest day of the plan should fit in a QR-code, even with every reading read', () {
    final plans = _Module().readingPlans;
    final plan = plans.wholeChapters; // this plan has the busiest day
    var busiest = 0;
    for (var day = 0; day < plan.dayCount; day++) {
      if (plan.readingsOn(day).length > plan.readingsOn(busiest).length) busiest = day;
    }
    final mockStoreService = MockStoreService();
    when(mockStoreService.get('day')).thenReturn(busiest);
    final feedsManager = FeedsManager(ChapterSplitSetting(), FeedStoreManager(mockStoreService), plans);
    for (final fm in feedsManager.feedManagers) {
      fm.toggleIsRead();
    }
    final json = ShareOutManager(mockAppService, mockCatchupManager, feedsManager).getJson();
    final url = 'bibleyear://app/share?json=${JsonEncodingManager().encode(json)}';
    expect(jsonDecode(json)['feedList'].length, greaterThan(10));
    const qrCapacityAtMediumErrorCorrection = 2331;
    expect(url.length, lessThan(qrCapacityAtMediumErrorCorrection));
  });
}
