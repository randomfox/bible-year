import 'dart:math';

import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../manager/feeds_manager.dart';
import '../model/list_wheel_state.dart';
import '../model/reading.dart';
import '_build_context_extension.dart';
import '_constants.dart';
import 'book_chapter_dialog_footer.dart';
import 'book_chapter_dialog_wheels.dart';

class BookChapterDialog extends StatelessWidget {
  final Reading reading;

  BookChapterDialog(this.reading) {
    sl<BookListWheelState>().index = sl<FeedsManager>().readingPlan.books.indexOf(reading.book);
    sl<ChapterListWheelState>().index = reading.chapter - 1;
  }

  @override
  build(context) {
    withBackground(Widget child) => // fix 3.19 -> 3.22 background color regression
        Container(alignment: .center, color: context.colorScheme.surfaceContainerHigh, child: child);

    return LayoutBuilder(
      builder: (_, constraints) {
        final maxHeight = constraints.maxHeight * 1.8;
        final maxWidth = [300, constraints.maxWidth * 0.5].reduce(max).toDouble();
        final isVisible = constraints.maxHeight > 280;

        return Dialog(
          clipBehavior: .hardEdge,
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: maxWidth),
            child: Column(
              children: [
                Visibility(
                  visible: isVisible,
                  child: withBackground(
                    const Padding(
                      padding: Constants.defaultPadding,
                      child: Text('Go to the day with', style: TextStyle(fontWeight: .bold)),
                    ),
                  ),
                ),
                Expanded(child: BookChapterDialogWheels(sl<FeedsManager>().readingPlan.books)),
                withBackground(BookChapterDialogFooter()),
              ],
            ),
          ),
        );
      },
    );
  }
}
