#!/bin/bash
# Download the CMS 2024 Medicare Physician & Other Practitioners files (released May 2026).
# The provider file is several GB. Both URLs point at one fixed release, not "latest".
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p data/raw
BASE=https://data.cms.gov/sites/default/files/2026-05
curl -fL --retry 3 -A "Mozilla/5.0" -o data/raw/prov_svc_2024.csv \
  "$BASE/b5ebab5a-f490-418a-9bce-4b9f31419356/PHY_R26_P05_V10_D24_Prov_Svc.csv"
curl -fL --retry 3 -A "Mozilla/5.0" -o data/raw/geo_2024.csv \
  "$BASE/e534c74b-79b8-4892-8a95-5a17e2dfec9f/MUP_PHY_R26_P05_V10_D24_Geo.csv"
for f in data/raw/*.csv; do
  head -c 20 "$f" | grep -q '^Rndrng_' || { echo "$f is not the expected CSV" >&2; exit 1; }
done
