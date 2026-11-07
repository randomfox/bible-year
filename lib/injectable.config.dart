// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:bible_year/manager/all_done_popup_manager.dart' as _i448;
import 'package:bible_year/manager/app_install_manager.dart' as _i50;
import 'package:bible_year/manager/app_lifecycle_manager.dart' as _i598;
import 'package:bible_year/manager/auto_advance_manager.dart' as _i725;
import 'package:bible_year/manager/bible_reader_launch_manager.dart' as _i60;
import 'package:bible_year/manager/bible_reader_link_manager.dart' as _i84;
import 'package:bible_year/manager/bible_readers_certified_manager.dart'
    as _i946;
import 'package:bible_year/manager/catchup_manager.dart' as _i1062;
import 'package:bible_year/manager/catchup_popup_manager.dart' as _i963;
import 'package:bible_year/manager/debounce_manager.dart' as _i932;
import 'package:bible_year/manager/deeplink_in_manager.dart' as _i351;
import 'package:bible_year/manager/deeplink_out_manager.dart' as _i1057;
import 'package:bible_year/manager/feed_store_manager.dart' as _i159;
import 'package:bible_year/manager/feed_tap_manager.dart' as _i859;
import 'package:bible_year/manager/feeds_advance_manager.dart' as _i138;
import 'package:bible_year/manager/feeds_manager.dart' as _i722;
import 'package:bible_year/manager/haptic_manager.dart' as _i214;
import 'package:bible_year/manager/json_encoding_manager.dart' as _i90;
import 'package:bible_year/manager/midnight_manager.dart' as _i971;
import 'package:bible_year/manager/settings_store_manager.dart' as _i1041;
import 'package:bible_year/manager/share_in_manager.dart' as _i400;
import 'package:bible_year/manager/share_out_manager.dart' as _i741;
import 'package:bible_year/manager/stub/stub_midnight_manager.dart' as _i927;
import 'package:bible_year/model/bible_reader.dart' as _i1003;
import 'package:bible_year/model/bible_readers.dart' as _i163;
import 'package:bible_year/model/catchup_setting.dart' as _i519;
import 'package:bible_year/model/chapter_split_setting.dart' as _i552;
import 'package:bible_year/model/haptic_setting.dart' as _i633;
import 'package:bible_year/model/list_wheel_state.dart' as _i219;
import 'package:bible_year/model/reading_plan.dart' as _i928;
import 'package:bible_year/service/app_service.dart' as _i983;
import 'package:bible_year/service/date_time_service.dart' as _i93;
import 'package:bible_year/service/deeplink_service.dart' as _i343;
import 'package:bible_year/service/haptic_service.dart' as _i209;
import 'package:bible_year/service/platform_event_service.dart' as _i357;
import 'package:bible_year/service/platform_service.dart' as _i687;
import 'package:bible_year/service/store_service.dart' as _i276;
import 'package:bible_year/service/stub/stub_app_service.dart' as _i760;
import 'package:bible_year/service/stub/stub_date_time_service.dart' as _i636;
import 'package:bible_year/service/stub/stub_haptic_service.dart' as _i361;
import 'package:bible_year/service/stub/stub_platform_event_service.dart'
    as _i981;
import 'package:bible_year/service/stub/stub_platform_service.dart' as _i991;
import 'package:bible_year/service/stub/stub_store_service.dart' as _i647;
import 'package:bible_year/service/toast_service.dart' as _i708;
import 'package:bible_year/service/url_launch_service.dart' as _i342;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

const String _golden = 'golden';
const String _prod = 'prod';
const String _integration_test = 'integration_test';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final bibleReadersModule = _$BibleReadersModule();
    final readingPlansModule = _$ReadingPlansModule();
    gh.factory<_i932.DebounceManager>(() => _i932.DebounceManager());
    gh.lazySingleton<_i598.AppLifecycleManager>(
      () => _i598.AppLifecycleManager(),
    );
    gh.lazySingleton<_i90.JsonEncodingManager>(
      () => _i90.JsonEncodingManager(),
    );
    gh.lazySingleton<List<_i1003.BibleReader>>(
      () => bibleReadersModule.bibleReader,
    );
    gh.lazySingleton<_i519.CatchupSetting>(() => _i519.CatchupSetting());
    gh.lazySingleton<_i552.ChapterSplitSetting>(
      () => _i552.ChapterSplitSetting(),
    );
    gh.lazySingleton<_i633.HapticSetting>(() => _i633.HapticSetting());
    gh.lazySingleton<_i219.BookListWheelState>(
      () => _i219.BookListWheelState(),
    );
    gh.lazySingleton<_i219.ChapterListWheelState>(
      () => _i219.ChapterListWheelState(),
    );
    gh.lazySingleton<_i928.ReadingPlans>(() => readingPlansModule.readingPlans);
    gh.lazySingleton<_i708.ToastService>(() => _i708.ToastService());
    gh.lazySingleton<_i342.UrlLaunchService>(() => _i342.UrlLaunchService());
    await gh.lazySingletonAsync<_i276.StoreService>(
      () => _i276.StoreService.create(),
      registerFor: {_golden, _prod},
      preResolve: true,
    );
    await gh.lazySingletonAsync<_i276.StoreService>(
      () => _i647.StubStoreService.create(),
      registerFor: {_integration_test},
      preResolve: true,
    );
    await gh.lazySingletonAsync<_i983.AppService>(
      () => _i760.StubAppService.create(),
      registerFor: {_golden},
      preResolve: true,
    );
    await gh.lazySingletonAsync<_i983.AppService>(
      () => _i983.ProductionAppService.create(),
      registerFor: {_integration_test, _prod},
      preResolve: true,
    );
    gh.lazySingleton<_i93.DateTimeService>(
      () => _i636.StubDateTimeService(),
      registerFor: {_golden, _integration_test},
    );
    await gh.lazySingletonAsync<_i209.HapticService>(
      () => _i209.ProductionHapticService.create(),
      registerFor: {_integration_test, _prod},
      preResolve: true,
    );
    gh.lazySingleton<_i687.PlatformService>(
      () => _i991.StubPlatformService(),
      registerFor: {_golden},
    );
    gh.lazySingleton<_i343.DeepLinkService>(
      () => _i343.DeepLinkService(gh<_i708.ToastService>()),
    );
    gh.lazySingleton<_i159.FeedStoreManager>(
      () => _i159.FeedStoreManager(gh<_i276.StoreService>()),
    );
    gh.lazySingleton<_i93.DateTimeService>(
      () => _i93.NowDateTimeService(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i971.MidnightManager>(
      () => _i927.StubMidnightManager(),
      registerFor: {_golden, _integration_test},
    );
    gh.lazySingleton<_i163.BibleReaders>(
      () => _i163.BibleReaders(gh<List<_i1003.BibleReader>>()),
    );
    gh.singleton<_i1041.SettingsStoreManager>(
      () => _i1041.SettingsStoreManager(
        gh<_i276.StoreService>(),
        gh<_i519.CatchupSetting>(),
        gh<_i552.ChapterSplitSetting>(),
        gh<_i633.HapticSetting>(),
      ),
    );
    gh.lazySingleton<_i209.HapticService>(
      () => _i361.StubHapticService(),
      registerFor: {_golden},
    );
    gh.lazySingleton<_i687.PlatformService>(
      () => _i687.ProductionPlatformService(),
      registerFor: {_integration_test, _prod},
    );
    gh.lazySingleton<_i357.PlatformEventService>(
      () => _i981.StubPlatformEventService(),
      registerFor: {_golden},
    );
    gh.lazySingleton<_i946.BibleReadersCertifiedManager>(
      () => _i946.BibleReadersCertifiedManager(
        gh<_i687.PlatformService>(),
        gh<_i163.BibleReaders>(),
      ),
    );
    gh.lazySingleton<_i722.FeedsManager>(
      () => _i722.FeedsManager(
        gh<_i552.ChapterSplitSetting>(),
        gh<_i159.FeedStoreManager>(),
        gh<_i928.ReadingPlans>(),
      ),
    );
    gh.lazySingleton<_i60.BibleReaderLaunchManager>(
      () => _i60.BibleReaderLaunchManager(
        gh<_i932.DebounceManager>(),
        gh<_i687.PlatformService>(),
        gh<_i342.UrlLaunchService>(),
      ),
    );
    gh.singleton<_i971.MidnightManager>(
      () => _i971.ProdMidnightManager(
        gh<_i598.AppLifecycleManager>(),
        gh<_i93.DateTimeService>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i84.BibleReaderLinkManager>(
      () => _i84.BibleReaderLinkManager(
        gh<_i276.StoreService>(),
        gh<_i946.BibleReadersCertifiedManager>(),
      ),
    );
    gh.lazySingleton<_i357.PlatformEventService>(
      () => _i357.ProductionPlatformEventService(gh<_i687.PlatformService>()),
      registerFor: {_integration_test, _prod},
    );
    gh.lazySingleton<_i50.AppInstallManager>(
      () => _i50.AppInstallManager(
        gh<_i60.BibleReaderLaunchManager>(),
        gh<_i84.BibleReaderLinkManager>(),
        gh<_i357.PlatformEventService>(),
      ),
    );
    gh.lazySingleton<_i138.FeedsAdvanceManager>(
      () => _i138.FeedsAdvanceManager(
        gh<_i93.DateTimeService>(),
        gh<_i722.FeedsManager>(),
      ),
    );
    gh.lazySingleton<_i859.FeedTapManager>(
      () => _i859.FeedTapManager(
        gh<_i60.BibleReaderLaunchManager>(),
        gh<_i84.BibleReaderLinkManager>(),
      ),
    );
    gh.singleton<_i214.HapticManager>(
      () => _i214.HapticManager(
        gh<_i932.DebounceManager>(),
        gh<_i209.HapticService>(),
        gh<_i633.HapticSetting>(),
        gh<_i84.BibleReaderLinkManager>(),
        gh<_i219.BookListWheelState>(),
        gh<_i519.CatchupSetting>(),
        gh<_i219.ChapterListWheelState>(),
        gh<_i552.ChapterSplitSetting>(),
        gh<_i859.FeedTapManager>(),
      ),
    );
    gh.lazySingleton<_i1062.CatchupManager>(
      () => _i1062.CatchupManager(
        gh<_i598.AppLifecycleManager>(),
        gh<_i519.CatchupSetting>(),
        gh<_i93.DateTimeService>(),
        gh<_i722.FeedsManager>(),
        gh<_i138.FeedsAdvanceManager>(),
        gh<_i971.MidnightManager>(),
        gh<_i276.StoreService>(),
      ),
    );
    gh.lazySingleton<_i725.AutoAdvanceManager>(
      () => _i725.AutoAdvanceManager(
        gh<_i598.AppLifecycleManager>(),
        gh<_i138.FeedsAdvanceManager>(),
        gh<_i971.MidnightManager>(),
      ),
    );
    gh.lazySingleton<_i448.AllDonePopupManager>(
      () => _i448.AllDonePopupManager(
        gh<_i276.StoreService>(),
        gh<_i1062.CatchupManager>(),
        gh<_i722.FeedsManager>(),
      ),
    );
    gh.lazySingleton<_i963.CatchupPopupManager>(
      () => _i963.CatchupPopupManager(
        gh<_i276.StoreService>(),
        gh<_i1062.CatchupManager>(),
        gh<_i722.FeedsManager>(),
      ),
    );
    gh.lazySingleton<_i741.ShareOutManager>(
      () => _i741.ShareOutManager(
        gh<_i983.AppService>(),
        gh<_i1062.CatchupManager>(),
        gh<_i722.FeedsManager>(),
      ),
    );
    gh.singleton<_i1057.DeepLinkOutManager>(
      () => _i1057.DeepLinkOutManager(
        gh<_i90.JsonEncodingManager>(),
        gh<_i741.ShareOutManager>(),
      ),
    );
    gh.lazySingleton<_i400.ShareInManager>(
      () => _i400.ShareInManager(
        gh<_i983.AppService>(),
        gh<_i1062.CatchupManager>(),
        gh<_i722.FeedsManager>(),
        gh<_i928.ReadingPlans>(),
      ),
    );
    gh.singleton<_i351.DeepLinkInManager>(
      () => _i351.DeepLinkInManager(
        gh<_i343.DeepLinkService>(),
        gh<_i90.JsonEncodingManager>(),
        gh<_i400.ShareInManager>(),
        gh<_i708.ToastService>(),
      ),
    );
    return this;
  }
}

class _$BibleReadersModule extends _i163.BibleReadersModule {}

class _$ReadingPlansModule extends _i928.ReadingPlansModule {}
