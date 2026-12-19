import 'package:flutter/material.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';

import '../l10n/app_localizations.dart';

/// Nastavení: vypínač anonymních statistik (jen v buildu, který je umí
/// poslat, docs/telemetry.md) a řádek „Ohodnotit appku“ (stránka ve storu,
/// nikdy nativní dialog).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        children: [
          if (Telemetry.isConfigured)
            SwitchListTile(
              title: Text(l.statsToggle),
              subtitle: Text(l.statsToggleBody),
              value: Telemetry.isEnabled,
              onChanged: (on) async {
                await Telemetry.setEnabled(on);
                if (mounted) setState(() {});
              },
            ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: Text(l.rateApp),
            onTap: Ol1nLiveOps.review.openStorePage,
          ),
        ],
      ),
    );
  }
}

void openSettings(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute(
    settings: const RouteSettings(name: '/settings'),
    builder: (_) => const SettingsScreen(),
  ),
);
