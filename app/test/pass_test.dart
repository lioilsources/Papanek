import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papanek/data/app_state.dart';
import 'package:papanek/data/content.dart';
import 'package:papanek/data/store.dart';

void main() {
  group('Ol1n Pass', () {
    test('owns every pack while it lasts, and gives them back after', () {
      final s = AppState.memory(Content.test({}, []));
      final pass = ValueNotifier(false);
      s.attachPass(pass);
      expect(s.ownsPack('christmas'), isFalse);
      expect(s.ownsPack(allPack), isFalse);

      pass.value = true;
      expect(s.ownsPack('christmas'), isTrue);
      // The "all" card hides: nothing left to sell.
      expect(s.ownsPack(allPack), isTrue);
      // Never cached as bought.
      expect(s.owned, isEmpty);

      pass.value = false;
      expect(s.ownsPack('christmas'), isFalse);
      expect(s.ownsPack(freePack), isTrue);
    });

    test('Pass products are left to RevenueCat', () {
      expect(Shop.isPassProduct('com.ol1n.pass.lifetime.papanek'), isTrue);
      expect(Shop.isPassProduct('pass_lifetime'), isTrue);
      expect(Shop.isPassProduct(allProduct), isFalse);
    });
  });
}
