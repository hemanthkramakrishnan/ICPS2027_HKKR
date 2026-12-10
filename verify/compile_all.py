"""Compile every generated .st with MATIEC (iec2c). Writes results/compile.csv.

Each program compiles in its own folder under build/<model>/<regime>/<SID>/.
Pass = iec2c exit code 0 and POUS.c produced. The generated code is never edited.
"""
import csv, json, os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
MATIEC = Path(os.environ.get("MATIEC", "/root/matiec"))
GEN, BUILD = ROOT / "generated", ROOT / "build"
specs = {s["id"]: s for s in json.load(open(ROOT / "specs" / "specs.json"))}
rows = []
for meta in sorted(GEN.glob("*/*/S*.json")):
    model, regime, sid = meta.parts[-3], meta.parts[-2], meta.stem
    st = meta.with_suffix(".st")
    out = BUILD / model / regime / sid
    out.mkdir(parents=True, exist_ok=True)
    row = dict(model=model, regime=regime, spec=sid, has_code=st.exists(), compiles=False,
               fb_name_ok="", error="")
    if not st.exists():
        j = json.load(open(meta)); row["error"] = f"no code ({j.get('finish_reason')})"
    else:
        src = st.read_text(encoding="utf-8", errors="replace")
        row["fb_name_ok"] = specs[sid]["fb"].upper() in src.upper()
        p = subprocess.run([str(MATIEC / "iec2c"), "-I", str(MATIEC / "lib"), "-T", str(out), str(st)],
                           capture_output=True, text=True, timeout=120)
        row["compiles"] = p.returncode == 0 and (out / "POUS.c").exists()
        if not row["compiles"]:
            msg = (p.stderr or p.stdout).strip().replace(str(st), "<file>")
            row["error"] = " | ".join(msg.splitlines()[:3])[:300]
    rows.append(row)
(ROOT / "results").mkdir(exist_ok=True)
with open(ROOT / "results" / "compile.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
n = len(rows); ok = sum(r["compiles"] for r in rows)
print(f"{ok}/{n} compile ({ok/n:.0%})")
