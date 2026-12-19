#!/usr/bin/env python3
"""Exact Unicode audit of the selected Tanzil Navigator excerpts.

The source snapshot in docs/sources is transcribed from the linked official
Navigator pages and is intentionally not an application asset. Re-fetch and
re-verify it against Tanzil before updating the snapshot or shipping any change.
"""
from __future__ import annotations

import hashlib
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "lib/deen/quran_verses.dart"
SOURCE = ROOT / "docs/sources/TANZIL-NAVIGATOR-EXCERPTS.txt"
NOTICE = ROOT / "assets/quran/TANZIL-NOTICE.txt"

app_text = APP.read_text(encoding="utf-8")
app_entries = {
    reference: text
    for reference, text in re.findall(
        r"reference: 'Qur’an (\d+:\d+)',.*?arabic: '([^']*)',",
        app_text,
        re.DOTALL,
    )
}
source_snapshot = SOURCE.read_text(encoding="utf-8")
source_entries = {}
for line in source_snapshot.splitlines():
    if "|" in line and re.match(r"^\d+:\d+\|", line):
        reference, text = line.split("|", 1)
        source_entries[reference] = text

if len(source_entries) != 6 or set(source_entries) != set(app_entries):
    raise SystemExit(
        f"reference mismatch: source={sorted(source_entries)}, app={sorted(app_entries)}"
    )

errors = []
for reference, source_text in source_entries.items():
    app_value = app_entries[reference]
    if app_value != source_text:
        limit = min(len(app_value), len(source_text))
        first = next((i for i in range(limit) if app_value[i] != source_text[i]), limit)
        errors.append(
            f"{reference}: mismatch at Python character {first}; "
            f"app codepoints={len(app_value)}, source codepoints={len(source_text)}"
        )
        continue
    digest = hashlib.sha256(source_text.encode("utf-8")).hexdigest()
    print(f"{reference}: exact Unicode match; {len(source_text)} codepoints; SHA-256 {digest}")

if errors:
    raise SystemExit("\n".join(errors))

source_urls = re.findall(r"sourceUrl: '(https://[^']+)'", app_text)
expected_urls = {f"https://tanzil.net/#{reference}" for reference in source_entries}
if len(source_urls) != 6 or set(source_urls) != expected_urls:
    raise SystemExit(f"source URL mismatch: found {source_urls}")

ui_text = (ROOT / "lib/deen_app.dart").read_text(encoding="utf-8")
if "Tanzil Project" not in ui_text or "CC BY 3.0" not in ui_text:
    raise SystemExit("visible in-app Tanzil attribution/license label missing")
listing = (ROOT / "docs/STORE_LISTING.md").read_text(encoding="utf-8").lower()
for claim in ("six selected arabic quran verses", "cc by 3.0", "not a full quran edition"):
    if claim not in listing:
        raise SystemExit(f"store listing scope/license statement missing: {claim!r}")

notice = NOTICE.read_text(encoding="utf-8")
if not source_snapshot.startswith(notice):
    raise SystemExit("audit snapshot does not carry the complete bundled Tanzil notice verbatim")
for required in (
    "Copyright (C) 2007-2021 Tanzil Project",
    "License: Creative Commons Attribution 3.0",
    "CHANGING IT IS NOT ALLOWED",
    "source (Tanzil Project) is clearly indicated",
    "link is made to tanzil.net",
):
    if required not in notice:
        raise SystemExit(f"required Tanzil notice text missing: {required!r}")
print("Tanzil attribution, no-change condition, link and bundled notice checks passed")
