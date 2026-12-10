"""Human reference programs (RO4) against the 180 AI programs, per specification and overall.

  python3 verify/compare_reference.py   -> results/reference_comparison.csv (and a printed summary)

Primary human set = the latest version of each file in git (author's decision, Nov 4). For S01 that is e20523f, which was
revised after a verifier finding and is reported as such; the first-declared S01 (8f3dbc5, regime v1) is kept as history.
For S02, S03 and S05 the primary version is 6bc958c: the author states (Nov 10) that the earlier commit 7855289 was
uploaded before those programs were finished and checked, so it is not a declared-done version (reference/VERSIONS.md).
Hardware: outcome of the human program on each platform (results/hw/<platform>/outcomes.csv, batch ref).
"""
import csv, re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SPECS = [f"S{i:02d}" for i in range(1, 16)]

ai = defaultdict(Counter)
for r in csv.DictReader(open(ROOT / "results" / "programs.csv")):
    c = ai[r["spec"]]; c["n"] += 1; c["compiles"] += r["compiles"] == "True"
    for k in ("ML", "LOGIX", "UNO"):
        c[k] += r[k] == "SAFE"; c[k + "_adj"] += r[k + "_adj"] == "SAFE"

hv = {}
for r in csv.DictReader(open(ROOT / "results" / "reference_verify_long.csv")):
    hv[(r["regime"], r["spec"], r["config"])] = r
def human(sid, cfg, adj):
    r = hv[("ref", sid, cfg)]
    v = r["alt_verdict"] if adj and sid == "S11" else r["verdict"]
    return v == "SAFE"

hw = {}
for pl in ("twincat_pc", "codesys_pi", "codesys_p2cds"):
    for r in csv.DictReader(open(ROOT / "results" / "hw" / pl / "outcomes.csv")):
        if r["model"] == "human" and r["regime"] == "ref":
            hw[(pl, r["spec"], r["property"])] = (r["outcome_vs_ML"], r["outcome_vs_LOGIX"])
for r in csv.DictReader(open(ROOT / "results" / "hw" / "arduino_uno" / "outcomes.csv")):
    if r["model"] == "human" and r["regime"] == "ref" and r["config"] == "UNO":
        hw[("arduino_uno", r["spec"], r["property"])] = r["outcome"]

minutes = {}
for sid in SPECS:
    src = (ROOT / "reference" / f"{sid}.st").read_text(encoding="utf-8")
    m = re.search(r"Time taken:\s*(\d+)", src); minutes[sid] = int(m.group(1)) if m else None

rows = []
for sid in SPECS:
    a = ai[sid]
    row = dict(spec=sid, human_minutes=minutes[sid],
               ai_programs=a["n"], ai_compiles=a["compiles"])
    for cfg in ("ML", "LOGIX", "UNO"):
        row[f"human_{cfg}"] = "SAFE" if human(sid, cfg, False) else "UNSAFE"
        row[f"ai_{cfg}_safe"] = a[cfg]
    row["human_S11_adjudicated"] = ("SAFE" if human(sid, "LOGIX", True) else "UNSAFE") if sid == "S11" else ""
    row["ai_S11_adjudicated_safe"] = a["LOGIX_adj"] if sid == "S11" else ""
    for pl in ("twincat_pc", "codesys_pi", "codesys_p2cds"):
        row[f"hw_{pl}_vs_32bit"] = hw[(pl, sid, "pre-registered")][1]
    row["hw_arduino_uno_vs_16bit"] = hw[("arduino_uno", sid, "pre-registered")]
    rows.append(row)
out = ROOT / "results" / "reference_comparison.csv"
with open(out, "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)

def rate(cfg, adj):
    return sum(human(s, cfg, adj) for s in SPECS)
print("                        human (15)   AI (of 180)")
print(f"compiles                {15:>5}/15     {sum(a['compiles'] for a in ai.values())}/180")
for cfg, lab in (("ML", "model-level"), ("LOGIX", "32-bit"), ("UNO", "16-bit")):
    for adj in (False, True):
        k = cfg + ("_adj" if adj else "")
        print(f"{lab:12s} {'adj ' if adj else 'pre '}SAFE  {rate(cfg, adj):>5}/15     {sum(a[k] for a in ai.values())}/180")
print("hardware outcomes (human, pre-registered S11):",
      {pl: dict(Counter(hw[(pl, s, 'pre-registered')][1] if pl != 'arduino_uno' else hw[(pl, s, 'pre-registered')] for s in SPECS))
       for pl in ("twincat_pc", "codesys_pi", "codesys_p2cds", "arduino_uno")})
t = [m for m in minutes.values() if m is not None]
print(f"writing time: {sum(t)} min for {len(t)} programs, median {sorted(t)[len(t)//2]} min, range {min(t)}-{max(t)}")
print(f"wrote {out}")
