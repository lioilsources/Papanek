# Papánek: video pro App Review (Guideline 2.1)

Apple u verze 1.0.5 chtěl záznam obrazovky z **fyzického iPhonu**, který
ukáže hlavní funkce appky, nákupy v appce a obnovu nákupů. K videu posílá
Store-Macbook písemné odpovědi na Appleovy otázky: účel, externí služby,
nákupy, obsah třetích stran, regiony.

## Příprava (5 min)

- iPhone, build z TestFlightu, který jde do review: 1.0.6 nebo 1.1.0 (zeptej se Store-Macbook).
- Jazyk iPhonu **angličtina** (Nastavení → Obecné → Jazyk), recepty přepnout na `EN`. Reviewer čte anglicky.
- Sandbox účet: Nastavení → App Store → Sandbox Account. Přihlášení děláš ty.
- Režim Nerušit zapnutý, aby do záznamu nevlezla notifikace.
- Spíž prázdná: appku smazat a nainstalovat znovu, ať je vidět první spuštění.
- Nahrávání: Ovládací centrum → Záznam obrazovky, bez mikrofonu. Bez střihu, jeden záběr.

## Scénář (cca 2,5 min)

| # | Čas | Co udělat | Co Apple uvidí |
|---|---|---|---|
| 1 | 0:00 | Spustit Papánek z plochy | Appka běží na skutečném zařízení, bez účtu a přihlášení |
| 2 | 0:10 | Tab **What can I cook**: prázdný stav s nápovědou | Princip: řekni, co máš doma, a appka vybere recept |
| 3 | 0:20 | Tab **Pantry**: napsat `eggs`, přidat; pak `rice`, `onion` | Spíž, vyhledávání surovin, offline databáze |
| 4 | 0:40 | Zpět na **What can I cook**: skupiny *Ready to cook* a *Missing 1 thing* | Výběr receptů podle spíže |
| 5 | 0:50 | Otevřít bezplatný recept: suroviny, kroky, porce | Obsah receptu (vlastní, ne převzatý) |
| 6 | 1:05 | **Add missing to shopping** → tab **Shopping** → odškrtnout → **Bought** | Nákupní seznam a přesun do spíže |
| 7 | 1:20 | Zpět v receptu **Cook**: 2–3 kroky přes **Next**, u kroku s časovačem **Start timer** a pár sekund počkat, pak **Done** → **Keep** | Režim vaření krok po kroku |
| 8 | 1:40 | Tab **Cuisines**: seznam balíčků s cenami ($0,99 za balíček, *All cuisines*) | Placený obsah = další balíčky receptů, non-consumable |
| 9 | 1:50 | Koupit jeden balíček přes sandbox (systémový list Applu → potvrdit) → balíček **Unlocked**, otevřít z něj recept | Nákup proběhne přes StoreKit a obsah se hned odemkne |
| 10 | 2:10 | **Restore purchases** | Obnova nákupů je dostupná |
| 11 | 2:15 | Jen u 1.1.0: tlačítko **Ol1n Pass** ukázat a zavřít, nekupovat | Pass je volitelné předplatné od téhož vývojáře |
| 12 | 2:20 | Ozubené kolo → **Settings**: *Anonymous statistics* (vypnout a zapnout), *Rate the app* (jen ukázat) | Statistiky jdou vypnout, hodnocení vede do App Storu |
| 13 | 2:30 | Ukončit záznam | |

## Neukazovat

- Zamčený recept s tlačítkem **Unlock** odklepnout bez nákupu, ať se nenakupuje dvakrát.
- Nepřihlašovat se k ničemu dalšímu. Appka žádný účet nemá.

## Předání

Video (MP4 nebo MOV, do 500 MB) pošli do chatu Store-Macbook. Ta ho přiloží
k odpovědi v App Store Connect a verzi znovu odešle do review.
