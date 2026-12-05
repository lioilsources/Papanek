# Handoff pro MacBook: vánoční screenshoty

Pro balíček Vánoční cukroví (plán: `Prompts/01-VANOCNI_BALICEK_PLAN.md`). Dělá MacBook na simulátoru, ne M2.

## Co vyfotit

Větev `christmas-pack` (nebo `main` po merge). Datum simulátoru musí být v prosinci, jinak se banner neukáže. Banner je vidět 1. 12.–6. 1.

1. **Review screenshot pro IAP `pack.christmas`** (povinný pro App Review):
   - obrazovka balíčku: otevři `papanek://pack/christmas` nebo klepni na banner;
   - je vidět tlačítko nákupu s cenou a mřížka cukroví;
   - iPhone 6,9" (1320×2868).
2. **Vánoční screenshoty do storu a custom product page**:
   1. Recepty s vánočním bannerem nahoře;
   2. obrazovka balíčku s mřížkou cukroví;
   3. detail receptu Vanilkové rohlíčky s fotkou;
   4. krok postupu s fotkou a časovačem;
   5. obchod s balíčkem Vánoční cukroví.
   - Rozměry: iPhone 6,9" (1320×2868), iPad 13" (2064×2752) a Android telefon (1080×1920 nebo víc).
   - Jazyky: cs a en-US. Ostatní jazyky zatím zůstanou bez vánočních screenshotů.

## Kam uložit

- `app/fastlane/christmas_images/screens/<jazyk>/<zařízení>_<číslo>.png`
- review screenshot: `app/fastlane/christmas_images/iap_review.png`

Pushni na `christmas-pack` a dej vědět session Papánek.
