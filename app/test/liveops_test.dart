// The review prompt: "Done" in cooking mode counts the core action and then
// reports the success moment. When to ask is ol1n_liveops' decision
// (decideReview is tested there); here only the wiring.
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_test/flutter_test.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:papanek/data/app_state.dart';
import 'package:papanek/data/content.dart';
import 'package:papanek/l10n/app_localizations.dart';
import 'package:papanek/main.dart';
import 'package:papanek/screens/cooking.dart';
import 'package:papanek/telemetry/app_liveops.dart';
import 'package:papanek/telemetry/telemetry_dictionary.dart';

class FakeReviewPlatform implements ReviewPlatform {
  int requests = 0;
  int listings = 0;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<void> requestReview() async => requests++;
  @override
  Future<void> openStoreListing({String? appStoreId}) async => listings++;
}

void main() {
  tearDown(Ol1nLiveOps.resetForTest);

  testWidgets('Done in cooking mode counts recipe_cooked and asks for a review', (tester) async {
    var now = DateTime(2026, 12, 19, 18);
    final today = liveOpsDay(now);
    // A regular cook: installed a week ago, active on 3 days, 4 cooks so far.
    final store = MemoryLiveOpsStore({
      LiveOpsReview.kInstallDay: '${today - 7}',
      LiveOpsReview.kActiveDays: '3',
      LiveOpsReview.kLastActiveDay: '$today',
      LiveOpsReview.kCoreActions: '4',
      LiveOpsReview.kVersion: kAppVersion,
      LiveOpsReview.kVersionDays: '2',
    });
    final platform = FakeReviewPlatform();
    final meter = <String>[];
    await Ol1nLiveOps.init(
      LiveOpsConfig(
        app: kTelemetryApp,
        appVersion: kAppVersion,
        appStoreId: kAppStoreId,
        store: store,
        meter: (e, p) => meter.add('$e ${p.values.join(',')}'.trim()),
      ),
      clock: () => now,
      platform: platform,
      reviewDelay: Duration.zero,
      observeLifecycle: false,
    );

    final r = Recipe(1, 'r1', 'free', 'czech', 1, 10, 0, 4, null);
    r.text['cs'] = RecipeText('R1', '', [Step('a', 0)], '');
    final state = AppState.memory(Content.test({}, [r]));
    await tester.pumpWidget(
      Scope(
        state: state,
        child: MaterialApp(
          locale: const Locale('cs'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => CookingScreen(r))),
              child: const Text('cook'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('cook'));
    await tester.pumpAndSettle();

    now = now.add(const Duration(minutes: 2)); // a session long enough to ask
    await tester.tap(find.text('Hotovo'));
    await tester.pumpAndSettle();

    expect(find.byType(CookingScreen), findsNothing);
    expect(meter, containsAllInOrder(['core_action recipe_cooked', 'review_requested recipe_cooked']));
    expect(platform.requests, 1);
    await Ol1nLiveOps.review.idle;
    expect(store.values[LiveOpsReview.kCoreActions], '5');
  });
}
