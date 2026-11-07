import 'package:bible_year/injectable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '_helper.dart';
import '_helper_catchup.dart';

Future runCatchupTest() async {
  // beware, splitting this test causes strange issues with initialisation!?
  testWidgets('catchup', (t) async {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();
    await configureDependencies(environment: 'integration_test');

    await t.startApp();
    await t.testSettingManager(true); // enable

    /// test on fresh install, should alert tomorrow if unread
    await t.advanceDay();
    await t.testCatchupPopup('1 day', readingsOn(0) + readingsOn(1), isReset: true);
    await t.setAllFeedsAsRead();

    /// test fall behind then catch up
    await t.tapAdvanceNow();
    await t.advanceDay();
    expectNotInteractiveByKey(catchupFabKey);
    await t.advanceDay();
    await t.testCatchupPopup('1 day', readingsOn(1) + readingsOn(2));
    await t.tapByKey(readingKey(0));
    await t.tapByKey(readingKey(1));
    await t.advanceDay();
    await t.testCatchupPopup('2 days', readingsOn(1) - 2 + readingsOn(2) + readingsOn(3));
    await t.setAllFeedsAsRead();
    await t.testAllDoneButStillBehindPopup(readingsOn(2) + readingsOn(3));
    await t.setAllFeedsAsRead();
    await t.testAllDoneButStillBehindPopup(readingsOn(3));

    /// test disable then enable setting should clear alert
    await t.advanceDay();
    await t.testCatchupPopup('1 day', readingsOn(3) + readingsOn(4));
    await t.testSettingManager(false);
    await t.testSettingManager(true);

    /// test reading ahead earns days before falling behind
    await t.setAllFeedsAsRead();
    await t.tapAllDoneFab();
    await t.tapAdvanceNow();
    await t.setAllFeedsAsRead();
    await t.tapAllDoneFab();
    await t.tapAdvanceNow();
    await t.advanceDay();
    expectNotInteractiveByKey(catchupFabKey);
    await t.advanceDay();
    expectNotInteractiveByKey(catchupFabKey);
    await t.advanceDay();
    await t.testCatchupPopup('1 day', readingsOn(5) + readingsOn(6));
  });
}
