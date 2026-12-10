# Vánoční cukroví: balíček a jeho propagace

Stav k 4. 12. 2026. Cíl: 50 receptů na vánoční cukroví v appce do ~11. 12. a pak co nejvíc
viditelnosti v App Storu a na Google Play až do Tří králů (6. 1. 2027).

## 1. Obsah

- Seznam: `seed/christmas50.yaml`. Jen cukroví, žádný kapr, salát, dorty ani nápoje.
  - 10 nejznámějších českých druhů;
  - po 5 druzích z 8 oblastí: německy mluvící země, sever, Středomoří, Británie a USA, Latinská Amerika, Asie, Blízký východ, Afrika a Oceánie;
  - kde se Vánoce neslaví, je sváteční cukroví k jiným svátkům, např. ramadánské a íd maamoul a kahk.
- Balíček `christmas` (`seed/packs.yaml`): „Vánoční cukroví / Christmas Cookies“. Produkt `com.ol1n.papanek.pack.christmas`, non-consumable za $0,99. Balíček „vše“ ($4,99) ho obsahuje.
- Recepty píše `papanek-enrich recipes` na SPARKu (qwen36). Fotky dělá Qwen-Image přes frontu L40S:
  - 50 fotek hotového cukroví;
  - zhruba 500 kroků;
  - nové suroviny: kandovaná kůra, lepkavá rýžová mouka, pomerančová květová voda, oplatky.
- V appce:
  - balíček se objeví v obchodě sám, jakmile má recepty;
  - přidat vánoční banner na záložku Recepty, viditelný 1. 12.–6. 1., který vede do obchodu na balíček;
  - přidat deep link `papanek://pack/christmas` pro in-app event.

## 2. Časová osa

| Kdy | Co | Kdo |
|---|---|---|
| 4.–6. 12. | recepty, kontrola, fotky (fronta L40S ~4 h), `make content` | Claude |
| 6.–7. 12. | banner, deep link, vánoční screenshoty (handoff pro MacBook), texty pro story v 45 jazycích | Claude |
| 7. 12. | IAP `pack.christmas` v ASC i Play: název a popis v 45 jazycích, review screenshot, $0,99 | Claude |
| 7.–8. 12. | release v1.0.3 (TestFlight a Firebase), test nákupu v sandboxu | Claude |
| 8. 12. | **odeslání verze a IAP ke kontrole**: jen na Olinovo „odešli“ | Olin |
| 8. 12. | In-App Event a Promotional content odeslat ke kontrole hned s verzí | Olin schválí |
| ~10.–11. 12. | verze schválená, event a promo obsah se zapnou | |
| 12. 12.–6. 1. | běží event; promo text a obrázky s vánoční tematikou | |
| 7. 1. | vrátit promo texty, obrázky a custom pages na celoroční | Claude |

Apple kontroluje obvykle 1–2 dny. Google Play dává promo obsah do kontroly ideálně 7 a více dní předem; nejpozději 4 dny předem. Kvůli tomu je potřeba odeslat 8. 12.

## 3. App Store (Apple)

1. **In-App Event**
   - Hlavní nástroj, viditelný ve vyhledávání, na stránce appky a v doporučovaných výběrech.
   - Odznak: „Special Event“. Trvání 12. 12.–6. 1. (25 dní, limit je 31 dní). Propagace se může zapnout až 14 dní před začátkem.
   - Název do 30 znaků, krátký popis do 50 znaků, dlouhý popis do 120 znaků, ve všech 45 jazycích.
   - Obrázek karty 16:9 (1920×1080) a detail 9:16 (1080×1920): fotky cukroví na vánočním stole, bez textu v obraze.
   - Deep link `papanek://pack/christmas`.
2. **Promoted In-App Purchase**
   - Balíček `pack.christmas` jako propagovaný nákup na stránce appky: obrázek 1024×1024, pořadí na 1. místě.
   - Lze ho koupit přímo ze storu, takže appka musí umět `shouldAddStorePayment`. Ověřit v `in_app_purchase`.
3. **Promotional Text** (170 znaků): mění se bez nové verze. Na 12. 12.–6. 1. vánoční text ve všech 45 jazycích. Připravit soubory `fastlane/metadata/ios/*/promotional_text.txt`.
4. **Custom Product Page „Vánoce“**: vánoční screenshoty a promo text. Jejím odkazem se pak sdílí na sociálních sítích a v reklamě.
5. **Featuring Nomination**: v ASC nominovat „New content / Christmas cookies from 9 regions“ hned dnes. Doporučený předstih jsou 3 týdny, je to pozdě, ale nominace nic nestojí.
6. **Offer codes**: od roku 2025 jdou i pro non-consumable. Kódy na `pack.christmas` pro food blogery a recenzenty.
7. Screenshoty verze: na 1. místo dát vánoční screenshot (cukroví a obchod s balíčkem), od 7. 1. vrátit zpět.

## 4. Google Play

1. **Promotional content (LiveOps)**
   - Typ „Event“, 12. 12.–6. 1.
   - Obrázek 16:9 (1920×1080), název a popis ve všech jazycích.
   - Odeslat 8. 12. kvůli předstihu kontroly.
2. **Custom store listing** pro CZ a SK s vánočním textem, feature graphic (1024×500) a screenshoty.
   - Globálně stačí vyměnit feature graphic a první screenshot.
3. **Store listing experiment**: vánoční feature graphic proti stávající, 50 %, jen v CZ, ať je do Vánoc výsledek.
4. **Promo kódy** na jednorázový produkt `pack.christmas`: blogeři a recenzenti stejně jako u Apple.
5. Krátký popis (80 znaků) v CZ a EN dočasně s Vánocemi, celý popis doplnit o odstavec o balíčku.

## 5. Mimo store

- Krátká videa z appky (natáčí MacBook, viz `Prompts/NN-VIDEO_HANDOFF.md`): „cukroví z 9 koutů světa“, jeden druh za 10 s.
  - Nic se nepublikuje bez schválení v promo botovi.
- olin.now: stránka appky s vánočním bannerem a odkazem na custom product page a Play listing.
- Release notes v1.0.3 ve všech jazycích: „50 receptů na vánoční cukroví z celého světa“.

## 6. Podklady (připravené 5. 12.)

- Texty ve 45 jazycích: `app/fastlane/christmas.yaml`, limity hlídá `tools/check_christmas_texts.py`.
  - Název nákupu a eventu: `christmasBannerTitle` z ARB.
  - `iap`: popis IAP.
  - `short` a `long`: popisy In-App Eventu a Play promo obsahu.
  - `promo`: Promotional Text na 12. 12.–6. 1.
- Poznámky k verzi 1.0.3: `app/fastlane/metadata/ios/*/release_notes.txt`.
- Obrázky v `app/fastlane/christmas_images/`:
  - karta eventu 1920×1080;
  - detail eventu 1080×1920;
  - propagovaný IAP 1024×1024;
  - Play feature graphic 1024×500.
- Screenshoty a review screenshot IAP: handoff `Prompts/02-VANOCE_SCREENSHOTS_HANDOFF.md` pro MacBook.

## 7. Stav v obchodech (6. 12.)

- App Store Connect, vše jako koncept, nic není odesláno:
  - IAP `pack.christmas`: non-consumable, $0,99, 175 zemí, cs + en-US, obrázek 1024 a poznámka pro review. Chybí review screenshot z MacBooku.
  - In-App Event „Christmas cookies 2026“: Special Event, 12. 12. 0:00–6. 1. 23:30, publikace od 9. 12., deep link, vyžaduje IAP, en-US + cs, oba obrázky.
- Pozor: Papánek 1.0.0 ještě nebyl v App Storu odeslán ke kontrole. První non-consumable IAP musí jít s verzí, takže 8. 12. se odesílá celá appka a 9 IAP najednou.
- Google Play (účet organizace):
  - jednorázový produkt `com.ol1n.papanek.pack.christmas` je koncept, $0,99, 174 zemí, cs + en-US, zpětně kompatibilní nákup `buy`;
  - ostatních 8 balíčků na Play vůbec není;
  - Propagační obsah Papánek v menu nemá, nejspíš na něj zatím nemá nárok.
- Zbývá:
  - IAP a event do dalších 43 jazyků (texty jsou v `christmas.yaml`);
  - nominace na featuring.

## 7a. Odesláno 9. 12.

- App Store: verze 1.0.5 (build 9), IAP `pack.christmas` a In-App Event odeslány ke kontrole 9. 12. ráno.
  - Event je vidět od 10. 12., běží 12. 12.–6. 1.
  - IAP i event mají všech 50 jazyků. Screenshoty jsou en-US a cs pro iPhone 6,9" a iPad 13", ostatní jazyky používají en-US.
  - Pevninská Čína je vyřazená z dostupnosti, protože vyžaduje bezpečnostní posouzení a hlášení AIGC.
  - Ostatních 8 IAP zůstává jako koncept. Obchod v appce od 1.0.5 nabízí jen balíčky, které mají recepty.
- Google Play: založeno všech 9 produktů jako koncept. Chybí nahrát AAB 1.0.5 do produkce (CI ho na Play nenahrává) a aktivovat `pack.christmas`.

## 8. Co potřebuju od Olina

1. ~~Souhlas se seznamem cukroví a povolení založit IAP a koncepty eventů~~: odsouhlaseno 5. 12.
2. Přihlásit mě v Chromu do ASC a Play Console.
3. „Odešli“ pro verzi 1.0.3, IAP, event a promo obsah, ideálně 8. 12.
