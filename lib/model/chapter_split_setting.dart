import 'package:injectable/injectable.dart';

import 'setting.dart';

@lazySingleton
class ChapterSplitSetting extends Setting<bool> {
  @override
  bool get defaultValue => false;

  @override
  String get storeKeyFragment => 'splitChapters';

  @override
  String get title => 'Split Chapters';

  @override
  String get subtitle => 'Split some long chapters across two days, to bring the days closer to the same length.';
}
