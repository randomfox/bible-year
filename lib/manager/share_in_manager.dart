import 'package:dartx/dartx.dart';
import 'package:injectable/injectable.dart';

import '../model/feed.dart';
import '../model/reading_plan.dart';
import '../model/share_dto.dart';
import '../service/app_service.dart';
import 'catchup_manager.dart';
import 'feeds_manager.dart';

@lazySingleton
class ShareInManager {
  final AppService _appService;
  final CatchupManager _catchupManager;
  final FeedsManager _feedsManager;
  final ReadingPlans _readingPlans;

  ShareInManager(this._appService, this._catchupManager, this._feedsManager, this._readingPlans);

  void _validate(ReadingPlan readingPlan, int day, List<Feed> feedList, String help) {
    if (day < 0 || day >= readingPlan.dayCount) {
      throw Exception('The QR-code contains an invalid day ${day + 1}. $help');
    }

    final readings = readingPlan.readingsOn(day);
    if (feedList.length != readings.length) {
      throw Exception('Expected ${readings.length} readings in the QR-code but got ${feedList.length}. $help');
    }

    for (final (index, feed) in feedList.indexed) {
      final reading = readings[index];
      if (feed.bookKey != reading.book.key || feed.chapter != reading.chapter || feed.verse != reading.verse) {
        throw Exception('The QR-code does not match the reading ${reading.name} on day ${day + 1}. $help');
      }
    }
  }

  void sync(String? json) {
    const help = 'Please ensure you are scanning a Bible Year QR-code.';

    if (json == null || json.isEmpty) {
      throw Exception('No data was found. $help');
    }

    ShareDto shareDto;

    try {
      shareDto = ShareDtoMapper.fromJson(json);
    } catch (err, stackTrace) {
      Error.throwWithStackTrace(Exception('The QR-code is not recognised. $help'), stackTrace);
    }

    if (shareDto.version != _appService.version) {
      throw Exception(
        'The Bible Year versions must be identical. Please ensure Bible Year is up to date on both devices.',
      );
    }

    _validate(_readingPlans.of(isSplit: shareDto.isSplit), shareDto.day, shareDto.feedList, help);

    _catchupManager.virtualAllDoneDate = shareDto.virtualAllDoneDate;
    _feedsManager.setShared(isSplit: shareDto.isSplit, day: shareDto.day);

    for (final (index, feedManager) in _feedsManager.feedManagers.indexed) {
      feedManager.feed = shareDto.feedList[index];
    }

    // touch the last modified feed to preserve lastModifiedDate
    final latest = shareDto.feedList.maxBy((s) => s.dateModified ?? DateTime(1970));
    _feedsManager.feedManagers.firstOrNullWhere((fm) => identical(fm.feed, latest))?.touch();
  }
}
