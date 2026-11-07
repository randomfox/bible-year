import 'package:bible_year/manager/feeds_advance_manager.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/model/feed.dart';
import 'package:bible_year/model/feeds_advance_state.dart';
import 'package:bible_year/service/date_time_service.dart';
import 'package:dartx/dartx.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:parameterized_test/parameterized_test.dart';

import '../test_data.dart';
import 'feeds_advance_manager_test.mocks.dart';

@GenerateNiceMocks([MockSpec<DateTimeService>(), MockSpec<FeedsManager>()])
void main() async {
  late MockDateTimeService mockDateTimeService;
  late MockFeedsManager mockFeedsManager;
  late FeedsAdvanceManager testee;

  setUp(() {
    mockDateTimeService = MockDateTimeService();
    mockFeedsManager = MockFeedsManager();
    testee = FeedsAdvanceManager(mockDateTimeService, mockFeedsManager);
  });

  verifyAdvanced() => verify(mockFeedsManager.advanceDay()).called(1);

  verifyNotAdvanced() => verifyNever(mockFeedsManager.advanceDay());

  test('advance should advance the day and notify', () async {
    var notified = false;
    testee.addListener(() => notified = true);
    expect(testee.advance(), FeedsAdvanceState.dayAdvanced);
    verifyAdvanced();
    expect(notified, true);
  });

  final midMonth = DateTime(2025, 7, 15, 12);
  final newMonth = DateTime(2025, 10, 1, 12);
  final newYear = DateTime(2025, 1, 1, 12);

  parameterizedTest(
    'maybeAdvance',
    [
      [midMonth, false, const Duration(days: 1), FeedsAdvanceState.notAllRead, verifyNotAdvanced],
      [midMonth, true, const Duration(days: 0), FeedsAdvanceState.allReadAwaitingTomorrow, verifyNotAdvanced],
      [midMonth, true, const Duration(days: 1), FeedsAdvanceState.dayAdvanced, verifyAdvanced],
      [midMonth, true, const Duration(days: 7), FeedsAdvanceState.dayAdvanced, verifyAdvanced],
      [newMonth, false, const Duration(days: 1), FeedsAdvanceState.notAllRead, verifyNotAdvanced],
      [newMonth, true, const Duration(days: 0), FeedsAdvanceState.allReadAwaitingTomorrow, verifyNotAdvanced],
      [newMonth, true, const Duration(days: 1), FeedsAdvanceState.dayAdvanced, verifyAdvanced],
      [newMonth, true, const Duration(days: 7), FeedsAdvanceState.dayAdvanced, verifyAdvanced],
      [newYear, false, const Duration(days: 1), FeedsAdvanceState.notAllRead, verifyNotAdvanced],
      [newYear, true, const Duration(days: 0), FeedsAdvanceState.allReadAwaitingTomorrow, verifyNotAdvanced],
      [newYear, true, const Duration(days: 1), FeedsAdvanceState.dayAdvanced, verifyAdvanced],
      [newYear, true, const Duration(days: 7), FeedsAdvanceState.dayAdvanced, verifyAdvanced],
    ],
    customDescriptionBuilder: (_, _, values) {
      return 'when areChaptersRead=${values[1]} and lastDateModified=(Now - ${values[2]}), expect ${values[3]}';
    },
    (
      DateTime date,
      bool areChaptersRead,
      Duration sinceLastModified,
      FeedsAdvanceState expectedAdvanceState,
      Function verify,
    ) async {
      when(mockDateTimeService.now).thenReturn(date);
      when(mockFeedsManager.areChaptersRead).thenReturn(areChaptersRead);
      when(
        mockFeedsManager.lastModifiedFeed,
      ).thenReturn(Feed(bookKey: b0.key, isRead: true, dateModified: date - sinceLastModified));
      expect(testee.maybeAdvance(), expectedAdvanceState);
      verify();
    },
  );
}
