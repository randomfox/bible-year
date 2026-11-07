import 'package:bible_year/manager/catchup_manager.dart';
import 'package:bible_year/manager/feed_manager.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/manager/share_in_manager.dart';
import 'package:bible_year/model/feed.dart';
import 'package:bible_year/model/share_dto.dart';
import 'package:bible_year/service/app_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../test_data.dart';
import 'share_in_manager_test.mocks.dart';

@GenerateNiceMocks([MockSpec<AppService>(), MockSpec<CatchupManager>(), MockSpec<FeedManager>(), MockSpec<FeedsManager>()])
void main() {
  late MockAppService mockAppService;
  late MockCatchupManager mockCatchupManager;
  late MockFeedsManager mockFeedsManager;
  late ShareInManager testee;

  final version = '1.2.3';
  final virtualAllDoneDate = DateTime(2025, 12, 30);

  String json(int day, List<Feed> feedList, {String? withVersion, bool isSplit = true}) => ShareDto(
    isSplit: isSplit,
    day: day,
    feedList: feedList,
    version: withVersion ?? version,
    virtualAllDoneDate: virtualAllDoneDate,
  ).toJson();

  void verifyNothingChanged() {
    verifyNever(mockCatchupManager.virtualAllDoneDate = any);
    verifyNever(mockFeedsManager.setShared(isSplit: anyNamed('isSplit'), day: anyNamed('day')));
  }

  setUp(() {
    mockAppService = MockAppService();
    mockCatchupManager = MockCatchupManager();
    mockFeedsManager = MockFeedsManager();
    when(mockAppService.version).thenReturn(version);
    testee = ShareInManager(mockAppService, mockCatchupManager, mockFeedsManager, testPlans);
  });

  test('sync throws exception on null or empty JSON', () {
    expect(() => testee.sync(null), throwsException);
    expect(() => testee.sync(''), throwsException);
  });

  test('sync throws exception on invalid JSON', () {
    expect(() => testee.sync('invalid json'), throwsException);
  });

  test('sync throws exception on mismatched version', () {
    final feed = Feed(bookKey: b1.key, chapter: 2);
    expect(() => testee.sync(json(1, [feed], withVersion: 'wrong_version')), throwsException);
    verifyNothingChanged();
  });

  test('sync updates the day, feed states and CatchupManager.virtualAllDoneDate on valid JSON', () {
    final feed1 = Feed(bookKey: b1.key, chapter: 2, verse: 6, isRead: true, dateModified: DateTime(2025, 12, 30, 1));
    final feed2 = Feed(bookKey: b1.key, chapter: 3, dateModified: DateTime(2025, 12, 30, 2));
    final mockFeed1 = MockFeedManager();
    final mockFeed2 = MockFeedManager();
    when(mockFeedsManager.feedManagers).thenReturn([mockFeed1, mockFeed2]);

    // AI fails to improve this code!?
    DateTime? capturedDate;
    when(mockCatchupManager.virtualAllDoneDate = any).thenAnswer((invocation) {
      capturedDate = invocation.positionalArguments[0] as DateTime;
    });

    testee.sync(json(2, [feed1, feed2]));

    verify(mockFeedsManager.setShared(isSplit: true, day: 2)).called(1);
    expect(verify(mockFeed1.feed = captureAny).captured.single.verse, 6);
    expect(verify(mockFeed2.feed = captureAny).captured.single.chapter, 3);
    expect(capturedDate?.millisecondsSinceEpoch, virtualAllDoneDate.millisecondsSinceEpoch);
  });

  test('sync validates against the plan of the sender', () {
    final wholeFeed = Feed(bookKey: b1.key, chapter: 3);
    final mockFeed = MockFeedManager();
    when(mockFeedsManager.feedManagers).thenReturn([mockFeed]);
    testee.sync(json(2, [wholeFeed], isSplit: false));
    verify(mockFeedsManager.setShared(isSplit: false, day: 2)).called(1);
    expect(() => testee.sync(json(2, [wholeFeed], isSplit: true)), throwsException);
  });

  test('sync rejects a day outside the plan', () {
    expect(() => testee.sync(json(3, [Feed(bookKey: b1.key, chapter: 2)])), throwsException);
    expect(() => testee.sync(json(-1, [Feed(bookKey: b1.key, chapter: 2)])), throwsException);
    verifyNothingChanged();
  });

  test('sync rejects the wrong number of readings', () {
    expect(() => testee.sync(json(1, [])), throwsException);
    verifyNothingChanged();
  });

  test('sync rejects readings which are not those of the day', () {
    expect(() => testee.sync(json(1, [Feed(bookKey: 'unknown', chapter: 2)])), throwsException);
    expect(() => testee.sync(json(1, [Feed(bookKey: b1.key, chapter: 99)])), throwsException);
    expect(() => testee.sync(json(1, [Feed(bookKey: b1.key, chapter: 2, verse: 6)])), throwsException);
    verifyNothingChanged();
  });
}
