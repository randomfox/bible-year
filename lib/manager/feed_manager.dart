import 'package:flutter/foundation.dart';
import 'package:watch_it/watch_it.dart';

import '../model/book.dart';
import '../model/feed.dart';
import '../model/reading.dart';
import '../service/date_time_service.dart';

class FeedManager with ChangeNotifier {
  final Reading _reading;
  Feed _feed;

  FeedManager(this._reading, this._feed);

  Book get book => _reading.book;
  Reading get reading => _reading;
  Feed get feed => _feed;

  set feed(Feed value) {
    _feed = value;
    notifyListeners();
  }

  void toggleIsRead() {
    _feed.isRead = !_feed.isRead;
    _feed.dateModified = sl<DateTimeService>().now;
    notifyListeners();
  }

  void touch() => notifyListeners();
}
