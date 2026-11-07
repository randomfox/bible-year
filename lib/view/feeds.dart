import 'package:dartx/dartx.dart';
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../manager/feed_manager.dart';
import '../manager/feeds_manager.dart';
import 'day_header.dart';
import 'feed.dart';

class Feeds extends WatchingWidget {
  static const _minRowHeight = 100.0; // compact cards hide their title bar, but stay readable
  static const _maxSingleColumnCards = 3;

  // Columns and Rows work better than a GridView
  @override
  build(context) {
    final feedManagers = watchIt<FeedsManager>().feedManagers;
    final columns = feedManagers.length <= _maxSingleColumnCards ? 1 : 2;
    final rows = feedManagers.chunked(columns).toList();

    Widget row(List<FeedManager> feedsInRow) => Row(children: [for (final fm in feedsInRow) Expanded(child: Feed(fm))]);

    return Column(
      children: [
        DayHeader(),
        Expanded(
          child: LayoutBuilder(
            builder: (_, BoxConstraints c) {
              // the number of chapters varies by day, so scroll the days which do not fit
              if (c.maxHeight / rows.length >= _minRowHeight) {
                return Column(children: [for (final r in rows) Expanded(child: row(r))]);
              }
              return RawScrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  child: Column(children: [for (final r in rows) SizedBox(height: _minRowHeight, child: row(r))]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
