"""Pull the two imaging procedures from CMS's 2024 Physician/Supplier Procedure Summary (fixed 2024 dataset id)."""
import csv, json, pathlib, subprocess
BASE = "https://data.cms.gov/data-api/v1/dataset/647c8fa8-5dd6-460d-a2ec-18faf15b3fb2/data"
OUT = pathlib.Path(__file__).resolve().parent.parent / "data/raw/psps_2024_imaging.csv"
def get(url):
    return json.loads(subprocess.check_output(["curl", "-sf", "-g", "-A", "Mozilla/5.0", "--retry", "3", "--max-time", "120", url]))
rows = []
for code in ("93306", "71046"):
    expected, got = get(f"{BASE}/stats?filter[HCPCS_CD]={code}")["found_rows"], 0
    while got < expected:
        page = get(f"{BASE}?filter[HCPCS_CD]={code}&size=5000&offset={got}")
        if not page: raise SystemExit(f"{code}: stopped at {got} of {expected} rows")
        rows += page; got += len(page)
    print(code, got, "rows")
OUT.parent.mkdir(parents=True, exist_ok=True)
with open(OUT, "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
