// Wiring of ol1n_liveops, review prompt only (no drops, no notifications).
// The package decides when the native dialog may show; the app only reports
// the success moment. Forbidden: an own star dialog, a "do you like the app?"
// question, a reward for rating, a button that calls the native dialog.
import 'dart:async';

import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'telemetry_dictionary.dart';

/// Numeric App Store id of Papánek (`apple_id` in StoreMetrics `apps.yaml`);
/// without it the "Rate the app" row cannot open the store page on iOS.
const kAppStoreId = '6831058908';

/// The app's core action (`core_action` in `apps.yaml`), also the only
/// moment that may ask for a review.
const kCoreAction = 'recipe_cooked';

/// [LiveOpsStore] over the same file store the telemetry uses, in its own
/// directory.
class FileLiveOpsStore implements LiveOpsStore {
  FileLiveOpsStore(String dir) : _files = FileTelemetryStore(dir);
  final FileTelemetryStore _files;

  @override
  Future<String?> read(String key) => _files.read(key);
  @override
  Future<void> write(String key, String value) => _files.write(key, value);
  @override
  Future<void> remove(String key) => _files.remove(key);
}

/// Starts LiveOps. Never awaited by the app.
Future<void> startLiveOps() async {
  final dir = await getApplicationSupportDirectory();
  await Ol1nLiveOps.init(
    LiveOpsConfig(
      app: kTelemetryApp,
      appVersion: kAppVersion,
      appStoreId: kAppStoreId,
      store: FileLiveOpsStore(p.join(dir.path, 'liveops')),
      meter: Telemetry.track,
    ),
  );
}

/// A recipe was cooked to the end ("Done" in cooking mode).
void recipeCooked() => Ol1nLiveOps.coreAction(kCoreAction);

/// After the cook screen closed: the success moment. The package waits
/// 1.5 s and asks for the native dialog only if all its rules agree.
void recipeCookedMoment() => Ol1nLiveOps.review.happyMoment(kCoreAction);
