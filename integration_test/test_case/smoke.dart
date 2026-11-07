import 'package:bible_year/injectable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '_helper.dart';

Future runSmokeTest() async {
  testWidgets('smoke', (t) async {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();
    await configureDependencies(environment: 'integration_test');
    await t.startApp();
    await t.tapAllFeeds();
    expectText('All done'); // onboarding should happen
    await t.dismissPopup();
    await t.tapByKey(readingKey(0));
    expectNotInteractiveByKey('all_done_fab');
    await t.tapByKey(readingKey(0));
    expectNoText('All done'); // onboarding should not happen
    expectDay(1);
    await t.tapAllDoneFab();
    await t.tapAdvanceNow();
    expectDay(2);
    await t.tapAllFeeds();
    expectNoText('All done'); // onboarding should not happen
    await t.tapAllDoneFab();
    await t.tapAdvanceNow();
    expectDay(3);
    await t.tapByKey('day_header');
    await t.scrollToLastBook(); // subsequent t.pump breaks!?
    await t.scrollToLastChapter();
    await t.pumpAndSettle();
    await t.tapText('Update');
    await t.pumpAndSettle();
    expectNoText('Day 3 of 365');
  });
}
