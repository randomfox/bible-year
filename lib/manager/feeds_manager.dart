import 'dart:core';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../model/chapter_split_setting.dart';
import '../model/feed.dart';
import '../model/reading_plan.dart';
import 'feed_manager.dart';
import 'feed_store_manager.dart';

@lazySingleton
class FeedsManager with ChangeNotifier {
  final ChapterSplitSetting _chapterSplitSetting;
  final FeedStoreManager _feedStoreManager;
  final ReadingPlans _readingPlans;

  FeedsManager(this._chapterSplitSetting, this._feedStoreManager, this._readingPlans)
    : _isSplit = _feedStoreManager.loadIsSplit(),
      _day = 0 {
    _day = _feedStoreManager.loadDay().clamp(0, readingPlan.dayCount - 1);
    _loadFeeds();
    _chapterSplitSetting.addListener(_onChapterSplitSettingChanged);
  }

  int _day;
  List<FeedManager> _feedManagers = [];
  bool _isSplit;
  Feed? _lastModifiedFeed;

  void _clearFeeds() {
    for (FeedManager fm in _feedManagers) {
      _feedStoreManager.clear(fm.reading);
    }
  }

  void _loadFeeds() {
    _lastModifiedFeed = null;
    _feedManagers = readingPlan.readingsOn(_day).map((r) => FeedManager(r, _feedStoreManager.load(r))).toList();
    for (FeedManager fm in _feedManagers) {
      if (fm.feed.dateModified?.isAfter(_lastModifiedFeed?.dateModified ?? DateTime(0)) ?? false) {
        _lastModifiedFeed = fm.feed;
      }

      fm.addListener(() {
        _lastModifiedFeed = fm.feed;
        notifyListeners();
        _feedStoreManager.save(fm.reading, fm.feed);
      });
    }
  }

  // also runs when the setting is loaded from the store, which is ignored because the plan is already that one
  void _onChapterSplitSettingChanged() {
    if (_chapterSplitSetting.value != _isSplit) _switchPlanKeepingPlace(_chapterSplitSetting.value);
  }

  void _setPlanAndDay(bool isSplit, int day) {
    _clearFeeds();
    _isSplit = isSplit;
    _day = day;
    _feedStoreManager.saveIsSplit(isSplit);
    _feedStoreManager.saveDay(day);
    _loadFeeds();
  }

  // The plans divide the days differently, so go to the day with the next unread chapter, and keep earlier readings
  // of that day read. A chapter which was only partly read becomes unread, rather than risk skipping any of it.
  void _switchPlanKeepingPlace(bool isSplit) {
    final firstUnread = _feedManagers.where((fm) => !fm.feed.isRead).firstOrNull;
    final place = (firstUnread ?? _feedManagers.last).reading;
    final isPlaceRead = firstUnread == null && !place.isContinued;
    final plan = _readingPlans.of(isSplit: isSplit);
    final bookIndex = plan.books.indexOf(place.book);

    _setPlanAndDay(
      isSplit,
      isPlaceRead ? plan.lastDayOf(bookIndex, place.chapter) : plan.dayOf(bookIndex, place.chapter),
    );

    for (FeedManager fm in _feedManagers) {
      final isPlace = identical(fm.book, place.book) && fm.reading.chapter == place.chapter;
      if (isPlace && !isPlaceRead) break;
      fm.toggleIsRead();
      if (isPlace && !fm.reading.isContinued) break;
    }
    notifyListeners();
  }

  bool get areChaptersRead => chaptersToRead == 0;
  int get chaptersToRead => _feedManagers.where((fm) => !fm.feed.isRead).length;
  int get day => _day;
  List<FeedManager> get feedManagers => _feedManagers;
  bool get isSplit => _isSplit;
  Feed? get lastModifiedFeed => _lastModifiedFeed;
  ReadingPlan get readingPlan => _readingPlans.of(isSplit: _isSplit);

  double get progress => readingPlan.progressTo(
    _day,
    _feedManagers.where((fm) => fm.feed.isRead).fold(0, (total, fm) => total + fm.reading.words),
  );

  set day(int value) {
    if (value == _day) return;
    _setPlanAndDay(_isSplit, value);
    notifyListeners();
  }

  // the plan starts over after the last day
  void advanceDay() => day = (_day + 1) % readingPlan.dayCount;

  // the chapters to read today, plus those of the given number of following days
  int chaptersToReadWithNextDays(int days) {
    var total = chaptersToRead;
    for (var offset = 1; offset <= days; offset++) {
      total += readingPlan.readingsOn((_day + offset) % readingPlan.dayCount).length;
    }
    return total;
  }

  // for a share from another device, whose place in its plan replaces ours
  void setShared({required bool isSplit, required int day}) {
    if (isSplit == _isSplit && day == _day) return;
    _setPlanAndDay(isSplit, day);
    _chapterSplitSetting.value = isSplit; // already on this plan, so this does not move the place again
    notifyListeners();
  }
}
