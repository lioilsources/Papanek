#!/usr/bin/env python3
"""Check store text limits in app/fastlane/christmas.yaml; names come from the ARB files."""
import json, pathlib, sys
import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
LIMITS = {"name": 30, "iap": 45, "short": 50, "long": 120, "promo": 170, "notes": 4000}
texts = yaml.safe_load((ROOT / "app/fastlane/christmas.yaml").read_text())
bad = 0
for loc, t in texts.items():
    arb = json.loads((ROOT / f"app/lib/l10n/app_{loc}.arb").read_text())
    t["name"] = arb["christmasBannerTitle"]
    for k, lim in LIMITS.items():
        if k not in t:
            print(f"{loc}: missing {k}"); bad += 1
        elif len(t[k]) > lim:
            print(f"{loc}.{k}: {len(t[k])} > {lim}: {t[k]}"); bad += 1
print(f"{len(texts)} locales, {bad} problems")
sys.exit(1 if bad else 0)
