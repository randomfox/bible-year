import 'package:injectable/injectable.dart';

import '../model/feed.dart';
import '../model/reading.dart';
import '../service/store_service.dart';

@lazySingleton
class FeedStoreManager {
  final StoreService _storeService;

  FeedStoreManager(this._storeService);

  static const _dayStoreKey = 'day';
  static const _isSplitStoreKey = 'day.isSplit'; // the plan that the stored day belongs to

  Future<void> clear(Reading reading) async {
    await _storeService.remove('${reading.key}.isRead');
    await _storeService.remove('${reading.key}.dateModified');
  }

  Feed load(Reading reading) {
    return Feed(
      bookKey: reading.book.key,
      chapter: reading.chapter,
      verse: reading.verse,
      isRead: _storeService.get('${reading.key}.isRead') ?? false,
      dateModified: _storeService.get('${reading.key}.dateModified'),
    );
  }

  int loadDay() => _storeService.get(_dayStoreKey) ?? 0;

  bool loadIsSplit() => _storeService.get(_isSplitStoreKey) ?? false;

  Future<void> save(Reading reading, Feed state) async {
    await _storeService.set('${reading.key}.isRead', state.isRead);
    final dateModified = state.dateModified;
    if (dateModified == null) {
      await _storeService.remove('${reading.key}.dateModified'); // can be null after a share
    } else {
      await _storeService.set('${reading.key}.dateModified', dateModified);
    }
  }

  Future<void> saveDay(int day) => _storeService.set(_dayStoreKey, day);

  Future<void> saveIsSplit(bool isSplit) => _storeService.set(_isSplitStoreKey, isSplit);
}
