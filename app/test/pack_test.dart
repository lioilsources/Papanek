import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papanek/screens/pack.dart';

void main() {
  test('vánoční sezóna je od 1. 12. do Tří králů', () {
    expect(christmasSeason(DateTime(2026, 11, 30)), isFalse);
    expect(christmasSeason(DateTime(2026, 12, 1)), isTrue);
    expect(christmasSeason(DateTime(2027, 1, 6)), isTrue);
    expect(christmasSeason(DateTime(2027, 1, 7)), isFalse);
  });

  test('deep link /pack/<id> otevře balíček, jiné cesty ne', () {
    expect(packRoute(const RouteSettings(name: '/pack/christmas')), isNotNull);
    expect(packRoute(const RouteSettings(name: '/pack')), isNull);
    expect(packRoute(const RouteSettings(name: '/recipe/x')), isNull);
  });
}
