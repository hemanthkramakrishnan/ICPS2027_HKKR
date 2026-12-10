"""Verdicts for the hardware batch 'ref' (human reference programs) in the same long format as results/verify.csv,
so the hardware scorers (hw_outcomes.py, score_uno.py) treat them exactly like the AI programs.

  python3 verify/reference_verify_long.py      -> results/reference_verify_long.csv
"""
import csv, json, os, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
import verify_all as V  # noqa: E402

if __name__ == "__main__":
    man = json.load(open(ROOT / "hardware" / "twincat" / "ref" / "manifest.json"))
    jobs = [tuple(p["program"].split("/")) + (c,) for p in man["programs"] for c in V.CONFIGS]
    with ProcessPoolExecutor(os.cpu_count()) as ex:
        rows = list(ex.map(V.run_one, jobs))
    out = ROOT / "results" / "reference_verify_long.csv"
    with open(out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    for r in rows:
        print(r["model"], r["regime"], r["spec"], r["config"], r["verdict"], r["alt_verdict"], r["note"])
    print(f"wrote {out}")
