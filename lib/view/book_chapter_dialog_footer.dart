import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../manager/feeds_manager.dart';
import '../model/list_wheel_state.dart';
import '_build_context_extension.dart';

class BookChapterDialogFooter extends WatchingWidget {
  @override
  build(context) {
    var bookIndex = watchIt<BookListWheelState>().index;
    var chapter = watchIt<ChapterListWheelState>().index + 1;
    final readingPlan = sl<FeedsManager>().readingPlan;
    // the book wheel can briefly point at a chapter its new book does not have
    final day = readingPlan.dayOf(bookIndex, chapter.clamp(1, readingPlan.books[bookIndex].chapterCount));

    return Column(
      children: [
        LinearProgressIndicator(backgroundColor: context.colorScheme.surface, value: readingPlan.progressTo(day, 0)),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: AutoSizeText('Day ${day + 1}: ${readingPlan.labelOn(day)}', maxLines: 1, overflow: .ellipsis),
              ),
            ),
            TextButton(
              onPressed: () {
                sl<FeedsManager>().day = day;
                Navigator.pop(context);
              },
              child: const Padding(padding: EdgeInsets.only(right: 8.0), child: Text('Update')),
            ),
          ],
        ),
      ],
    );
  }
}
