import 'package:bible_year/model/reading.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_data.dart';

void main() {
  const nbsp = ' ';

  test('whole chapter', () {
    expect(r0.key, 'b0.1');
    expect(r0.name, 'Book 0 1');
    expect(r0.startReference, 'Book 0 1');
    expect(r0.endReference, 'Book 0 1');
  });

  test('start of a split chapter', () {
    expect(r1.key, 'b1.2');
    expect(r1.name, 'Book 1 2 to${nbsp}verse${nbsp}5');
    expect(r1.startReference, 'Book 1 2');
    expect(r1.endReference, 'Book 1 2:5');
  });

  test('end of a split chapter', () {
    expect(r2.key, 'b1.2.6');
    expect(r2.name, 'Book 1 2 from${nbsp}verse${nbsp}6');
    expect(r2.startReference, 'Book 1 2:6');
    expect(r2.endReference, 'Book 1 2');
  });

  test('middle of a split chapter', () {
    const testee = Reading(b1, 2, 6, 9, 10);
    expect(testee.key, 'b1.2.6');
    expect(testee.name, 'Book 1 2 verse${nbsp}6-9');
  });
}
