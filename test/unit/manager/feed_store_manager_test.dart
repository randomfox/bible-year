import 'package:bible_year/manager/feed_store_manager.dart';
import 'package:bible_year/model/feed.dart';
import 'package:bible_year/service/store_service.dart';
import 'package:dartx/dartx.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../test_data.dart';
import 'feed_store_manager_test.mocks.dart';

@GenerateNiceMocks([MockSpec<StoreService>()])
void main() async {
  late MockStoreService mockStoreService;
  late FeedStoreManager testee;

  final DateTime yesterday = DateTime.now() - const Duration(days: 1);

  setUp(() async {
    mockStoreService = MockStoreService();
    testee = FeedStoreManager(mockStoreService);
  });

  group('day', () {
    test('should default to the first day', () {
      expect(testee.loadDay(), 0);
    });

    test('should load from store', () {
      when(mockStoreService.get('day')).thenReturn(7);
      expect(testee.loadDay(), 7);
    });

    test('should save to store', () async {
      await testee.saveDay(7);
      verify(mockStoreService.set('day', 7)).called(1);
    });

    test('isSplit should default to whole chapters', () {
      expect(testee.loadIsSplit(), false);
    });

    test('isSplit should load from and save to store', () async {
      when(mockStoreService.get('day.isSplit')).thenReturn(true);
      expect(testee.loadIsSplit(), true);
      await testee.saveIsSplit(true);
      verify(mockStoreService.set('day.isSplit', true)).called(1);
    });
  });

  group('load', () {
    test('should load defaults if store is empty', () async {
      final state = testee.load(r2);
      expect(state.bookKey, b1.key);
      expect(state.chapter, 2);
      expect(state.dateModified, null);
      expect(state.isRead, false);
      expect(state.verse, 6);
    });

    test('should load from store if store is populated', () async {
      when(mockStoreService.get('b1.2.6.dateModified')).thenReturn(yesterday);
      when(mockStoreService.get('b1.2.6.isRead')).thenReturn(true);
      final state = testee.load(r2);
      expect(state.dateModified, yesterday);
      expect(state.isRead, true);
    });
  });

  group('save', () {
    test('should save to store', () async {
      await testee.save(r2, Feed(bookKey: b1.key, chapter: 2, verse: 6, dateModified: yesterday, isRead: true));
      verify(mockStoreService.set('b1.2.6.dateModified', yesterday)).called(1);
      verify(mockStoreService.set('b1.2.6.isRead', true)).called(1);
    });

    test('should remove a null dateModified', () async {
      await testee.save(r2, Feed(bookKey: b1.key, chapter: 2, verse: 6));
      verify(mockStoreService.remove('b1.2.6.dateModified')).called(1);
    });
  });

  test('clear should remove from store', () async {
    await testee.clear(r2);
    verify(mockStoreService.remove('b1.2.6.dateModified')).called(1);
    verify(mockStoreService.remove('b1.2.6.isRead')).called(1);
  });
}
