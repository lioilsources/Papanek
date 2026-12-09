import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';
import 'cook_list.dart';
import 'shop.dart';

/// Vánoční sezóna (1. 12. – 6. 1.): banner na záložce Recepty a in-app event ve storech.
const christmasPack = 'christmas';
bool christmasSeason(DateTime d) => d.month == 12 || (d.month == 1 && d.day <= 6);

/// Jeden balíček: nákup nahoře, pod ním jeho recepty. Cíl deep linku `papanek://open/pack/<id>`.
class PackScreen extends StatelessWidget {
  const PackScreen(this.packId, {super.key});
  final String packId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Scope.of(context);
    final pack = s.content.packs.where((p) => p.id == packId).firstOrNull;
    final list = s.matches().where((m) => m.recipe.pack == packId).toList();
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(pack?.name(s.lang) ?? packId)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(child: Text(l.recipeCount(list.length), style: t.titleMedium)),
                  if (pack != null && !pack.free) BuyButton(packId, owned: s.ownsPack(packId)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: list.length,
              itemBuilder: (c, i) => RecipeCard(list[i]),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

/// Banner vánočního balíčku nad seznamem receptů, jen v sezóně a když balíček má recepty.
class ChristmasBanner extends StatelessWidget {
  const ChristmasBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Scope.of(context);
    final n = s.content.recipeCount(christmasPack);
    if (n == 0 || !christmasSeason(DateTime.now())) return const SizedBox.shrink();
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        color: c.tertiaryContainer,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Icon(Icons.cookie_outlined, size: 36, color: c.onTertiaryContainer),
          title: Text(l.christmasBannerTitle, style: TextStyle(color: c.onTertiaryContainer, fontWeight: FontWeight.w600)),
          subtitle: Text(l.christmasBannerBody, style: TextStyle(color: c.onTertiaryContainer)),
          trailing: Icon(Icons.chevron_right, color: c.onTertiaryContainer),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PackScreen(christmasPack))),
        ),
      ),
    );
  }
}

/// Deep link `papanek://open/pack/<id>` → cesta `/pack/<id>`.
Route<void>? packRoute(RouteSettings r) {
  final seg = Uri.tryParse(r.name ?? '')?.pathSegments ?? const [];
  if (seg.length == 2 && seg[0] == 'pack') {
    return MaterialPageRoute(settings: r, builder: (_) => PackScreen(seg[1]));
  }
  return null;
}
