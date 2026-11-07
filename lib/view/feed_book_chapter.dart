import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import '../manager/feed_manager.dart';
import '_constants.dart';

class FeedBookChapter extends StatelessWidget {
  final FeedManager feedManager;
  const FeedBookChapter(this.feedManager);

  @override
  build(context) {
    const maxLines = 2;

    return Expanded(
      child: Padding(
        padding: Constants.defaultPadding,
        child: Center(
          child: AutoSizeText(
            feedManager.reading.name,
            maxLines: maxLines,
            overflow: .ellipsis,
            textAlign: .center,
          ),
        ),
      ),
    );
  }
}
