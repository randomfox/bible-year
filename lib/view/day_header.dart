import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../manager/feeds_manager.dart';
import '_build_context_extension.dart';
import '_constants.dart';
import 'book_chapter_dialog.dart';

class DayHeader extends WatchingWidget {
  @override
  build(context) {
    final feedsManager = watchIt<FeedsManager>();
    final readingPlan = feedsManager.readingPlan;
    final day = feedsManager.day;

    return InkWell(
      key: const Key('day_header'),
      onTap: () => context.showDialogWithBlurBackground(BookChapterDialog(feedsManager.feedManagers.first.reading)),
      child: Column(
        mainAxisSize: .min,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: Constants.defaultPadding,
                  child: AutoSizeText(
                    'Day ${day + 1} of ${readingPlan.dayCount}: ${readingPlan.labelOn(day)}',
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              Text('${readingPlan.wordsOn(day)} words'),
              const Padding(padding: Constants.defaultPadding, child: Icon(Icons.unfold_more)),
            ],
          ),
          LinearProgressIndicator(backgroundColor: context.colorScheme.surface, value: feedsManager.progress),
        ],
      ),
    );
  }
}
