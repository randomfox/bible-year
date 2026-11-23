# Bible Year

An Android and iOS app for reading the whole Bible in a year, with roughly the same number of words each day. The number of chapters varies from day to day, from part of a long chapter to a run of short psalms.

Tap a reading to mark it read, optionally opening it in your Bible reader. When a day's readings are all read, the next day starts at midnight, or straight away if you choose. A missed day never skips ahead: the plan waits for you, and it starts over after day 365. Turn on Catch Up in the settings to be told how far behind the calendar you are, with days read ahead counting in your favour, and use the share button to copy your progress to another device with a QR code.

## The plan

The Bible is read in canonical order, from Genesis to Revelation, in 365 days of about 2,160 words. Word counts are from the King James Version, and other translations are proportionally similar.

By default, days hold whole chapters. Turn on Split Chapters in the settings to bring the days closer to the same length, by letting some long chapters span two days. Changing it keeps your place: you go to the day with your next unread chapter, with earlier readings of that day still marked read.

| Measure | Whole chapters | Split chapters |
|:--|--:|--:|
| Words per day, mean | 2,164 | 2,164 |
| Words per day, 5th to 95th percentile | 1,787 to 2,543 | 1,804 to 2,511 |
| Words per day, lowest and highest | 1,482 to 2,888 | 1,615 to 2,708 |
| Days within 10% of the mean | 242 of 365 | 250 of 365 |
| Days within 20% of the mean | 343 of 365 | 349 of 365 |
| Days within 30% of the mean | 363 of 365 | 365 of 365 |
| Readings per day, lowest and highest | 1 to 17 | 1 to 15 |
| Chapters spanning two days | 0 | 20 |

A chapter can only span two days at one of the verses in `tool/chapter_splits.dart`. The generator picks the division with the smallest sum of squared differences from the mean, so a chapter only spans two days if that brings the days closer together.

To regenerate both plans in `lib/model/reading_plan_data.dart`, using a JSON Bible such as [en_kjv.json](https://github.com/thiagobodruk/bible):

```bash
dart run tool/generate_reading_plan.dart en_kjv.json
```

## Bible readers

Choose a bible reader in the settings, and tapping a reading to mark it read also opens it there. The readers are Blue Letter Bible (app or web), Logos, Olive Tree and YouVersion, plus OpenBible and [Bible Reader](https://github.com/randomfox/bible-translation/tree/master/android) on Android and WeDevote on iOS. Bible Reader has the Claude Translation built in.

The readings use KJV chapter and verse numbers, and so do the links that open them. Bible Reader converts them to the numbering of the translation you are reading. In most English translations that is the same reference. But the Claude Translation and the Hebrew & Greek texts follow the numbering of the Hebrew Bible and the SBL Greek New Testament, so some readings open at a different number from the one shown in Bible Year. For example, Malachi 4 opens at Malachi 3:19, Joel 3 at Joel 4:1, and Genesis 32 at verse 2. The text is the same. See [how Bible Reader's links work](https://github.com/randomfox/bible-translation/tree/master/android#opening-a-passage-from-another-app).

## Build

This needs Flutter 3.47 or newer, and the Android SDK.

```bash
flutter pub get
```

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter build apk --release
```

Android only installs an update over the app if both are signed with the same key, and uninstalling the app to get past that deletes the reading progress. So build every release with the same key. To use one, add `signing=/path/to/file` to `android/local.properties` (or set the `ORG_GRADLE_PROJECT_signing` environment variable), where `/path/to/file.gradle` sets `android.buildTypes.release.signingConfig`. Without it, the APK is signed with your machine's debug key, which differs from one machine to the next.

## Licence and credits

This is a modified version of [Bible Feed](https://github.com/RisenCodeLab/bible-feed) 1.13.0, a tracker for the Professor Grant Horner reading system, which is licensed under the GNU GPL v3. This version is too, see [LICENSE](LICENSE). See [CHANGELOG.md](CHANGELOG.md) for what changed. The verses at which chapters can split are also from Bible Feed.
