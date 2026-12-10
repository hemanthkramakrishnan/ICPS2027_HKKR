"""Compile and verify the human-written reference programs (RO4) exactly like the generated ones.

  python3 verify/run_reference.py

Takes every reference/S??.st whose placeholder logic has been replaced, compiles it with MATIEC into
build/human/ref/<SID>/, and model-checks it in the three configurations (ML, LOGIX = 32-bit target,
UNO = 16-bit target), with the adjudicated S11 check as well. Writes results/reference_verify.csv.
"""
import csv, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
import verify_all as V  # noqa: E402

rows = []
for st in sorted((ROOT / "reference").glob("S??.st")):
    sid = st.stem
    src = st.read_text(encoding="utf-8")
    if "(* your logic *)" in src:
        continue
    m = re.search(r"Written on:\s*(\S+)\s+Time taken:\s*([^\n*]+)", src)
    written, minutes = (m.group(1), m.group(2).strip()) if m else ("", "")
    build = ROOT / "build" / "human" / "ref" / sid
    build.mkdir(parents=True, exist_ok=True)
    p = subprocess.run([str(V.MATIEC / "iec2c"), "-I", str(V.MATIEC / "lib"), "-T", str(build), str(st)],
                       capture_output=True, text=True)
    row = dict(spec=sid, written=written, time_taken=minutes, compiles=p.returncode == 0 and (build / "POUS.c").exists(),
               ML="", LOGIX="", UNO="", S11_alt="", witness_ML="", witness_LOGIX="", witness_UNO="", error="")
    if not row["compiles"]:
        row["error"] = " | ".join((p.stderr or p.stdout).strip().replace(str(st), "<file>").splitlines()[:3])[:300]
    else:
        for cfg in V.CONFIGS:
            r = V.run_one(("human", "ref", sid, cfg))
            row[cfg] = r["verdict"] + (" (div0 reachable)" if r.get("div0") else "")
            row[f"witness_{cfg}"] = r.get("witness", "")[:200]
            if cfg == "LOGIX" and sid == "S11":
                row["S11_alt"] = r.get("alt_verdict", "")
    rows.append(row)
    print(f"{sid}: compiles={row['compiles']}  ML={row['ML']}  32-bit={row['LOGIX']}  16-bit={row['UNO']}"
          + (f"  S11 adjudicated={row['S11_alt']}" if row["S11_alt"] else "") + (f"  ERROR {row['error']}" if row["error"] else ""))
    for cfg in V.CONFIGS:
        if row[f"witness_{cfg}"]:
            print(f"    {cfg} counterexample: {row[f'witness_{cfg}']}")
out = ROOT / "results" / "reference_verify.csv"
if rows:
    with open(out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
print(f"{len(rows)} reference program(s) checked; wrote {out}")
