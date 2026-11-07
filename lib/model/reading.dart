import 'package:flutter/foundation.dart';

import 'book.dart';

// a chapter or section of a chapter in the reading plan e.g. Luke 9 to verse 27, without state
@immutable
final class Reading {
  const Reading(this.book, this.chapter, this.verse, this.endVerse, this.words);

  static const _nonBreakingSpace = ' ';

  final Book book;
  final int chapter;
  final int verse; // the first verse
  final int endVerse; // the last verse, or 0 for the end of the chapter
  final int words;

  bool get isContinued => endVerse > 0; // the chapter continues in a later reading
  String get chapterName => '${book.name} $chapter'; // e.g. Luke 9
  String get key => verse == 1 ? '${book.key}.$chapter' : '${book.key}.$chapter.$verse'; // e.g. luk.9.28

  // e.g. Luke 9, Luke 9 to verse 27, Luke 9 from verse 28 or Psalm 119 verse 33-48
  String get name {
    if (verse == 1 && !isContinued) return chapterName;
    if (verse == 1) return '$chapterName to${_nonBreakingSpace}verse$_nonBreakingSpace$endVerse';
    if (!isContinued) return '$chapterName from${_nonBreakingSpace}verse$_nonBreakingSpace$verse';
    return '$chapterName verse$_nonBreakingSpace$verse-$endVerse';
  }

  String get startReference => verse == 1 ? chapterName : '$chapterName:$verse'; // e.g. Luke 9:28
  String get endReference => isContinued ? '$chapterName:$endVerse' : chapterName; // e.g. Luke 9:27
}
