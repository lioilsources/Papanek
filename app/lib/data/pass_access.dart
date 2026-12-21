import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ol1n_pass/ol1n_pass.dart';

import '../l10n/app_localizations.dart';
import 'app_state.dart';
import 'store.dart';

/// Ol1n Pass in Papánek: unlocks every recipe pack next to the app's own
/// purchases. Builds without the RevenueCat keys have no Pass at all: no SDK
/// start, no button. The Firebase tester APK is built without them.
class PassAccess {
  PassAccess._();

  static const _iosKey = String.fromEnvironment('RC_IOS_KEY');
  static const _androidKey = String.fromEnvironment('RC_ANDROID_KEY');
  static const _keychainGroup = String.fromEnvironment('PASS_KEYCHAIN_GROUP');

  static bool get available =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.iOS => _iosKey.isNotEmpty,
        TargetPlatform.android => _androidKey.isNotEmpty,
        _ => false,
      };

  /// Starts the Pass SDK. Not awaited by main(): the packs follow
  /// [PassService.hasPass] whenever it arrives.
  static Future<void> init() async {
    if (!available) return;
    await PassService.instance.init(const PassConfig(
      appSlug: 'papanek',
      revenueCatApiKeyIos: _iosKey,
      revenueCatApiKeyAndroid: _androidKey,
      iosKeychainAccessGroup: _keychainGroup,
    ));
  }

  /// Wires the Pass into [state] when this build has one.
  static void attach(AppState state) {
    if (!available) return;
    final pass = PassService.instance;
    state.attachPass(pass.hasPass, restore: pass.restore);
  }

  static Future<void> showPaywall(BuildContext context, AppState state) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final all = state.shop?.products[allPack];
            return PassPaywall(
              appUnlock: all == null || state.ownsPack(allPack)
                  ? null
                  : PassAppUnlock(
                      title: AppLocalizations.of(context).allPacksTitle,
                      price: all.price,
                      onBuy: () async => state.shop?.buy(allPack),
                    ),
              // Yearly is not sold, and link codes need pass-api.
              showYearly: false,
              showLinkCode: false,
            );
          },
        ),
      );
}

/// Opens the Pass paywall; nothing when the build has no Pass.
class PassButton extends StatelessWidget {
  const PassButton({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    if (!PassAccess.available) return const SizedBox.shrink();
    return TextButton(
      onPressed: () => PassAccess.showPaywall(context, state),
      child: const Text('OL1N PASS', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
    );
  }
}
