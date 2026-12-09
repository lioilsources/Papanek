// Store screenshots for one language and device, Christmas pack included.
// Shop prices are injected ($0.99 per pack, $4.99 for all) so the shop renders
// without a StoreKit connection. Run on a fresh install (nothing owned yet):
//
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/store_screenshots_test.dart \
//     --dart-define=LANG=en --dart-define=DEVICE=iphone -d <simulator>
//
// Output: ../out/screenshots/<lang>/<device>_NN_<name>.png
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:integration_test/integration_test.dart';
import 'package:papanek/data/app_state.dart';
import 'package:papanek/data/store.dart';
import 'package:papanek/main.dart';
import 'package:papanek/screens/cook_list.dart';
import 'package:papanek/screens/pack.dart';
import 'package:papanek/screens/recipe.dart';

const lang = String.fromEnvironment('LANG', defaultValue: 'cs');
const device = String.fromEnvironment('DEVICE', defaultValue: 'iphone');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  var n = 0;
  Future<void> shot(String name) => binding.takeScreenshot('$lang/${device}_${(++n).toString().padLeft(2, '0')}_$name');

  testWidgets('store screenshots', (tester) async {
    // UI language follows the system locale; pin it to the screenshot language.
    binding.platformDispatcher.localesTestValue = [Locale(lang, lang == 'cs' ? 'CZ' : 'US')];
    addTearDown(binding.platformDispatcher.clearLocalesTestValue);
    final state = await AppState.load(lang);
    await state.setLang(lang);
    const have = ['egg', 'butter', 'parmesan', 'spaghetti', 'garlic', 'chilli_flakes', 'potato', 'onion',
      'chicken_breast', 'rice_white', 'soy_sauce', 'tomato', 'parsley', 'milk', 'flour_plain', 'sugar'];
    final bySlug = {for (final i in state.content.ingredients.values) i.slug: i.id};
    await state.addToPantry([for (final s in have) if (bySlug[s] != null) bySlug[s]!]);

    final shop = state.shop!;
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    shop
      ..available = true
      ..loading = false;
    for (final p in state.content.packs.where((p) => !p.free)) {
      shop.products[p.id] = _product(p.productIos ?? p.id, 0.99);
    }
    shop.products[allPack] = _product(allProduct, 4.99);

    await tester.pumpWidget(PapanekApp(state: state));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await settleImages(tester);
    await settleImages(tester); // the first grid needs longer to decode photos
    await shot('cook'); // Christmas banner on top in December

    await tester.tap(find.byType(ChristmasBanner));
    await settleImages(tester);
    await settleImages(tester);
    await shot('christmas_pack'); // also the IAP review screenshot
    _home(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.storefront));
    await settleImages(tester);
    await shot('shop');
    await tester.tap(find.byIcon(Icons.restaurant_menu));
    await tester.pumpAndSettle();

    // Unlock the pack to show a Christmas recipe with photos.
    await state.grant(christmasPack);
    await tester.pumpAndSettle();
    final crescents = state.content.recipes.firstWhere((r) => r.slug == 'vanilla_crescents');
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => RecipeScreen(crescents)));
    await settleImages(tester);
    await shot('christmas_recipe');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await settleImages(tester);
    await shot('christmas_ingredients');
    _home(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(RecipeCard).first);
    await settleImages(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton).last);
    await settleImages(tester);
    await shot('cooking');
    _home(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.kitchen));
    await settleImages(tester);
    await shot('pantry');
  });
}

void _home(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first).popUntil((r) => r.isFirst);

ProductDetails _product(String id, double price) => ProductDetails(
      id: id,
      title: id,
      description: '',
      price: '\$${price.toStringAsFixed(2)}',
      rawPrice: price,
      currencyCode: 'USD',
      currencySymbol: r'$',
    );

/// Asset images decode asynchronously; pumpAndSettle does not wait for them.
Future<void> settleImages(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 3000)));
  await tester.pumpAndSettle();
}
