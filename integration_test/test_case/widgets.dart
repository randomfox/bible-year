import 'package:bible_year/injectable.dart';
import 'package:bible_year/manager/feed_manager.dart';
import 'package:bible_year/manager/feed_store_manager.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/view/book_chapter_dialog.dart';
import 'package:bible_year/view/feed.dart' as view;
import 'package:bible_year/view/feeds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:watch_it/watch_it.dart';

import '_helper.dart';

extension Helper on WidgetTester {
  Future initialiseWidget(Widget widget) async => await pumpWidget(MaterialApp(home: Scaffold(body: widget)));
}

Future runWidgetTests() async {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(environment: 'integration_test');

  final readingPlan = sl<FeedsManager>().readingPlan;
  final reading = readingPlan.readingsOn(0).first;
  final feedManager = FeedManager(reading, sl<FeedStoreManager>().load(reading));

  testWidgets('BookChapterDialog', (t) async {
    await t.initialiseWidget(BookChapterDialog(reading));
    expectText('Genesis', matcher: findsWidgets);
    expectText('Day 1: ${readingPlan.labelOn(0)}');
    await t.scrollToLastChapter();
    await t.pumpAndSettle();
    expectNoText('Day 1: ');
  });

  testWidgets('Feed', (t) async {
    await t.initialiseWidget(view.Feed(feedManager));
    expectText('${reading.words} words');
    expectText('Genesis 1');
  });

  testWidgets('Feeds', (t) async {
    await t.initialiseWidget(Feeds());
    expectDay(1);
    expect(find.byType(view.Feed), findsNWidgets(readingPlan.readingsOn(0).length));
  });
}
