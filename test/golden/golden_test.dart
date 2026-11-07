import 'package:alchemist/alchemist.dart';
import 'package:bible_year/injectable.dart';
import 'package:bible_year/manager/feeds_manager.dart';
import 'package:bible_year/view/app.dart';
import 'package:bible_year/view/book_chapter_dialog.dart';
import 'package:bible_year/view/settings.dart';
import 'package:bible_year/view/share.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_it/watch_it.dart';

import 'helper.dart';

class Scenario {
  const Scenario(this.widget, this.constraints);
  final Widget widget;
  final List<Size> constraints;
}

final reading = sl<FeedsManager>().readingPlan.readingsOn(0).first;
final deviceConstraints = [const Size(360, 720), const Size(720, 360), const Size(180, 360), const Size(834, 1194)];
final dialogConstraints = [const Size(300, 600), const Size(600, 300), const Size(200, 300), const Size(500, 900)];

final scenarios = {
  'home': Scenario(App(), deviceConstraints),
  'book_chapter_dialog': Scenario(BookChapterDialog(reading), dialogConstraints),
  'settings': Scenario(Settings(), deviceConstraints),
  'share': Scenario(Share(), deviceConstraints),
};

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  await configureDependencies(environment: 'golden');
  WidgetsApp.debugAllowBannerOverride = false; // hide the debug banner

  Helper.initialiseFeeds();

  scenarios.forEach((name, scenario) {
    goldenTest(
      'Golden tests',
      fileName: name,
      builder: () {
        return GoldenTestGroup(
          children:
              scenario.constraints.map((constraint) {
                return GoldenTestScenario(
                  name: constraint.toString(),
                  constraints: BoxConstraints.tight(constraint),
                  child: MaterialApp(home: scenario.widget),
                );
              }).toList(),
        );
      },
    );
  });
}
