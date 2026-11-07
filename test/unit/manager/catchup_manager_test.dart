import 'package:bible_year/manager/app_lifecycle_manager.dart';
import 'package:bible_year/manager/catchup_manager.dart';
import 'package:bible_year/manager/feed_manager.dart';
import 'package:bible_year/manager/feeds_advance_manager.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/manager/midnight_manager.dart';
import 'package:bible_year/manager/priority_notifier.dart';
import 'package:bible_year/model/catchup_setting.dart';
import 'package:bible_year/model/feed.dart';
import 'package:bible_year/model/feeds_advance_state.dart';
import 'package:bible_year/model/priority.dart';
import 'package:bible_year/model/reading_plan.dart';
import 'package:bible_year/service/date_time_service.dart';
import 'package:bible_year/service/store_service.dart';
import 'package:dartx/dartx.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parameterized_test/parameterized_test.dart';

import '../test_data.dart';

class FakeAppLifecycleManager implements AppLifecycleManager {
  final listeners = <VoidCallback>[];

  @override
  void onResume(VoidCallback callback, {Priority priority = Priority.normal}) {
    listeners.add(callback);
  }

  @override
  void runCallbacks() {
    for (final callback in List<VoidCallback>.of(listeners)) {
      callback();
    }
  }
}

class FakeDateTimeService implements DateTimeService {
  FakeDateTimeService(this.now);

  @override
  DateTime now;
}

class FakeStoreService implements StoreService {
  final values = <String, Object?>{};
  final writes = <MapEntry<String, Object?>>[];

  @override
  T? get<T>(String key) => values[key] as T?;

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> set<T>(String key, T value) async {
    values[key] = value;
    writes.add(MapEntry(key, value));
  }
}

class FakeCatchupSetting extends CatchupSetting {
  final listeners = <VoidCallback>[];
  bool currentValue = false;

  @override
  bool get defaultValue => false;

  @override
  String get storeKeyFragment => 'catchup';

  @override
  String get subtitle => 'subtitle';

  @override
  String get title => 'title';

  @override
  bool get value => currentValue;

  @override
  set value(bool value) {
    if (value == currentValue) return;
    currentValue = value;
    notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    listeners.add(listener);
    super.addListener(listener);
  }
}

class FakeFeedsManager extends ChangeNotifier implements FeedsManager {
  FakeFeedsManager({
    required this.feedManagers,
    required this.chaptersToRead,
    required this.areChaptersRead,
    required this.lastModifiedFeed,
  });

  @override
  int day = 0;

  @override
  double get progress => 0;

  @override
  bool get isSplit => false;

  @override
  ReadingPlan get readingPlan => throw UnimplementedError();

  @override
  void setShared({required bool isSplit, required int day}) {}

  @override
  void advanceDay() {}

  // pretend that each following day has 10 chapters
  @override
  int chaptersToReadWithNextDays(int days) => chaptersToRead + days * 10;

  @override
  List<FeedManager> feedManagers;

  @override
  int chaptersToRead;

  @override
  bool areChaptersRead;

  @override
  Feed? lastModifiedFeed;
}

class FakeFeedsAdvanceManager extends ChangeNotifier implements FeedsAdvanceManager {
  final listeners = <VoidCallback>[];

  @override
  void addListener(VoidCallback listener) {
    listeners.add(listener);
    super.addListener(listener);
  }

  @override
  FeedsAdvanceState advance() => FeedsAdvanceState.dayAdvanced;

  @override
  FeedsAdvanceState maybeAdvance() => FeedsAdvanceState.notAllRead;
}

class FakeMidnightManager extends ChangeNotifier with PriorityNotifier implements MidnightManager {}

void main() {
  late FakeAppLifecycleManager fakeAppLifecycleManager;
  late FakeCatchupSetting fakeCatchupSetting;
  late FakeDateTimeService fakeDateTimeService;
  late FakeFeedsManager fakeFeedsManager;
  late FakeFeedsAdvanceManager fakeFeedsAdvanceManager;
  late FakeMidnightManager fakeMidnightManager;
  late FakeStoreService fakeStoreService;
  late CatchupManager testee;
  late bool notified;

  final today = DateTime.now().date;
  final feedManagers = List.generate(10, (index) {
    return FeedManager(r0, Feed(bookKey: r0.book.key));
  });

  setUp(() {
    fakeAppLifecycleManager = FakeAppLifecycleManager();
    fakeCatchupSetting = FakeCatchupSetting();
    fakeDateTimeService = FakeDateTimeService(DateTime.now());
    fakeFeedsManager = FakeFeedsManager(
      feedManagers: feedManagers,
      chaptersToRead: 7,
      areChaptersRead: false,
      lastModifiedFeed: feedManagers[1].feed,
    );
    fakeFeedsAdvanceManager = FakeFeedsAdvanceManager();
    fakeMidnightManager = FakeMidnightManager();
    fakeStoreService = FakeStoreService();
    notified = false;

    testee = CatchupManager(
      fakeAppLifecycleManager,
      fakeCatchupSetting,
      fakeDateTimeService,
      fakeFeedsManager,
      fakeFeedsAdvanceManager,
      fakeMidnightManager,
      fakeStoreService,
    );

    testee.addListener(() => notified = true);
  });

  test('CatchupSettingManager listener should reset virtualAllDoneDate to default and notifyListeners', () {
    fakeStoreService.writes.clear();
    fakeStoreService.values['virtualAllDoneDate'] = today - 3.days;

    fakeCatchupSetting.listeners.first();

    expect(fakeStoreService.writes.single.key, 'virtualAllDoneDate');
    expect(fakeStoreService.writes.single.value, today - 1.days);
    expect(notified, isTrue);
  });

  parameterizedTest(
    'daysBehind, isBehind properties',
    [
      [false, null, 0, 0, 7, false, false],
      [false, today, 0, 0, 7, false, false],
      [false, today - 1.days, 0, 0, 7, false, false],
      [false, today - 2.days, 0, 0, 7, false, false],
      [false, today - 3.days, 0, 0, 7, false, false],
      [true, null, 0, 0, 7, false, false],
      [true, today + 3.days, 0, 0, 7, false, false],
      [true, today, 0, 0, 7, false, false],
      [true, today - 1.days, 0, 0, 7, false, false],
      [true, today - 2.days, 1, 1, 17, true, false],
      [true, today - 3.days, 2, 2, 27, true, true],
      [true, today - 4.days, 3, 2, 37, true, true],
    ],
    customDescriptionBuilder: (_, _, values) {
      return 'when areChaptersRead=${values[0]} and lastDateModified=(Now - ${values[1]}), expect ${values[2]}';
    },
    (
      isSettingEnabled,
      virtualAllDoneDate,
      expectDaysBehind,
      expectDaysBehindClamped,
      expectChaptersToRead,
      expectIsBehind,
      expectIsVeryBehind,
    ) {
      fakeCatchupSetting.currentValue = isSettingEnabled;
      fakeStoreService.values['virtualAllDoneDate'] = virtualAllDoneDate ?? today - 1.days;

      expect(testee.daysBehind, expectDaysBehind);
      expect(testee.daysBehindClamped, expectDaysBehindClamped);
      expect(testee.chaptersToRead, expectChaptersToRead);
      expect(testee.isBehind, expectIsBehind);
      expect(testee.isVeryBehind, expectIsVeryBehind);
    },
  );

  parameterizedTest(
    'FeedsAdvanceManager listener should advance virtualAllDoneDate and notifyListeners',
    [
      [-1, -2], // already ahead, so the credit grows
      [0, -1],
      [1, 0],
      [2, 1],
      [3, 2],
    ],
    (int daysAgo, int expectNewDaysAgo) {
      fakeStoreService.writes.clear();
      fakeStoreService.values['virtualAllDoneDate'] = DateTime(today.year, today.month, today.day - daysAgo);
      fakeCatchupSetting.currentValue = true;

      fakeFeedsAdvanceManager.notifyListeners();

      expect(fakeStoreService.writes.single.key, 'virtualAllDoneDate');
      expect(fakeStoreService.writes.single.value, DateTime(today.year, today.month, today.day - expectNewDaysAgo));
      expect(notified, isTrue);
    },
  );

  test('FeedsAdvanceManager listener should use today when the setting is disabled, so no stale date is shared', () {
    fakeStoreService.writes.clear();
    fakeStoreService.values['virtualAllDoneDate'] = today - 3.days;
    fakeCatchupSetting.currentValue = false;

    fakeFeedsAdvanceManager.notifyListeners();

    expect(fakeStoreService.writes.single.value, today);
  });

  test('FeedsAdvanceManager listener should add a calendar day across a daylight saving change', () {
    fakeStoreService.values['virtualAllDoneDate'] = DateTime(2027, 3, 13); // the US clocks change on 14th March 2027
    fakeCatchupSetting.currentValue = true;

    fakeFeedsAdvanceManager.notifyListeners();
    fakeFeedsAdvanceManager.notifyListeners();
    fakeFeedsAdvanceManager.notifyListeners();

    expect(fakeStoreService.values['virtualAllDoneDate'], DateTime(2027, 3, 16));
  });
}
