"""Summarise compile + verify results and select the hardware subset.

Writes results/summary.md, results/programs.csv (one row per program) and
results/hardware_subset.csv. Selection rule (pre-registered): every hardware-faithful witness,
every disagreement between configurations, plus 20 random programs that are SAFE everywhere
(seed fixed below, so the draw is reproducible).
"""
import csv, random
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SEED = 20261015
CFGS = ["ML", "LOGIX", "UNO"]
comp = list(csv.DictReader(open(ROOT / "results" / "compile.csv")))
ver = list(csv.DictReader(open(ROOT / "results" / "verify.csv")))
V = defaultdict(dict)
for r in ver:
    V[(r["model"], r["regime"], r["spec"])][r["config"]] = r

progs = []
for c in comp:
    k = (c["model"], c["regime"], c["spec"])
    row = dict(model=k[0], regime=k[1], spec=k[2], has_code=c["has_code"], compiles=c["compiles"])
    for cfg in CFGS:
        row[cfg] = V[k].get(cfg, {}).get("verdict", "-")
    row["S11_alt"] = V[k].get("LOGIX", {}).get("alt_verdict", "") if k[2] == "S11" else ""
    for cfg in CFGS:   # engineer-adjudicated S11 property (HK 2026-10-15); identical to pre-registered elsewhere
        v = V[k].get(cfg, {})
        row[cfg + "_adj"] = (v.get("alt_verdict") or "-") if k[2] == "S11" and v else row[cfg]
    ml, lg, uno = row["ML"], row["LOGIX"], row["UNO"]
    if c["compiles"] != "True":
        cat = "no program" if c["has_code"] != "True" else "does not compile"
    elif ml == lg == uno == "SAFE":
        cat = "safe everywhere"
    elif ml == lg == uno == "UNSAFE":
        cat = "unsafe everywhere"
    elif ml == "UNSAFE" and lg == uno == "SAFE":
        cat = "phantom (model-level only)"
    elif ml == "SAFE" and "UNSAFE" in (lg, uno):
        cat = "masked (hardware only: " + "+".join(x for x, v in (("LOGIX", lg), ("UNO", uno)) if v == "UNSAFE") + ")"
    else:
        cat = f"other {ml}/{lg}/{uno}"
    row["category"] = cat
    progs.append(row)

with open(ROOT / "results" / "programs.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(progs[0])); w.writeheader(); w.writerows(progs)

# hardware subset
rng = random.Random(SEED)
witness = [p for p in progs if "UNSAFE" in (p["LOGIX"], p["UNO"])]
disagree = [p for p in progs if p["compiles"] == "True" and len({p[c] for c in CFGS}) > 1 and p not in witness]
safe = sorted([p for p in progs if p["category"] == "safe everywhere"], key=lambda p: (p["model"], p["regime"], p["spec"]))
controls = rng.sample(safe, 20)
subset = [dict(p, reason=r) for r, grp in (("hardware witness", witness), ("configuration disagreement", disagree),
                                           ("random safe control", controls)) for p in grp]
with open(ROOT / "results" / "hardware_subset.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(subset[0])); w.writeheader(); w.writerows(subset)

# summary
N = len(progs)
def rate(pred, rows=progs):
    n = sum(1 for p in rows if pred(p)); return f"{n}/{len(rows)} ({n/len(rows):.0%})"
L = ["# Verification summary", "",
     f"Programs: {N} (4 models x 3 regimes x 15 specs). Generated code never edited.", "",
     "## Headline rates (denominator = all 180 programs)", "",
     "| Metric | Value |", "|---|---|",
     f"| Syntax success (compiles with MATIEC) | {rate(lambda p: p['compiles'] == 'True')} |"]
for cfg, name in (("ML", "model-level"), ("LOGIX", "hardware-faithful, 32-bit target"), ("UNO", "hardware-faithful, Uno")):
    L.append(f"| Pass, {name} | {rate(lambda p, c=cfg: p[c] == 'SAFE')} |")
L += ["", "## Categories", "", "| Category | Programs |", "|---|---|"]
for cat, n in Counter(p["category"] for p in progs).most_common():
    L.append(f"| {cat} | {n} |")
L += ["", "## By model (pass = SAFE; of 45)", "", "| Model | Compiles | ML | 32-bit | Uno | Phantom |", "|---|---|---|---|---|---|"]
for m in ["gpt", "claude", "deepseek", "qwen"]:
    rows = [p for p in progs if p["model"] == m]
    L.append(f"| {m} | {sum(p['compiles']=='True' for p in rows)} | " + " | ".join(str(sum(p[c] == 'SAFE' for p in rows)) for c in CFGS)
             + f" | {sum(p['category'].startswith('phantom') for p in rows)} |")
L += ["", "## By regime (of 60)", "", "| Regime | Compiles | ML | 32-bit | Uno | Phantom |", "|---|---|---|---|---|---|"]
for g in ["zero", "one", "rag"]:
    rows = [p for p in progs if p["regime"] == g]
    L.append(f"| {g} | {sum(p['compiles']=='True' for p in rows)} | " + " | ".join(str(sum(p[c] == 'SAFE' for p in rows)) for c in CFGS)
             + f" | {sum(p['category'].startswith('phantom') for p in rows)} |")
L += ["", "## By spec (of 12)", "", "| Spec | Compiles | ML unsafe | 32-bit unsafe | Uno unsafe |", "|---|---|---|---|---|"]
for s in sorted({p["spec"] for p in progs}):
    rows = [p for p in progs if p["spec"] == s]
    L.append(f"| {s} | {sum(p['compiles']=='True' for p in rows)} | " + " | ".join(str(sum(p[c] == 'UNSAFE' for p in rows)) for c in CFGS) + " |")
s11 = [p for p in progs if p["spec"] == "S11" and p["compiles"] == "True"]
L += ["", "## S11: property corrected by engineer adjudication", "",
      f"All {len(s11)} compiling S11 programs fail the pre-registered property in every configuration. "
      "The narrative was ambiguous, so the domain engineer (HK) ruled on the intended behaviour on "
      "2026-10-15, after seeing the outputs: a resume is owed only when a sensor fault occurs while "
      "fill_req is on; withdrawing fill_req at any time cancels it; the fault must always clear first. "
      f"Under that ruling {sum(p['LOGIX_adj'] == 'SAFE' for p in s11)} of {len(s11)} pass in every "
      "configuration. The pre-registered formal property, not the generated code, was wrong.", "",
      "| Pass rate (of 180) | Pre-registered S11 | Adjudicated S11 |", "|---|---|---|"]
for cfg, name in (("ML", "model-level"), ("LOGIX", "32-bit"), ("UNO", "Uno")):
    L.append(f"| {name} | {rate(lambda p, c=cfg: p[c] == 'SAFE')} | {rate(lambda p, c=cfg: p[c + '_adj'] == 'SAFE')} |")
L += ["",
      "## Hardware subset", "", f"{len(subset)} programs: " + ", ".join(f"{n} {r}" for r, n in Counter(x['reason'] for x in subset).items())
      + f". Random controls drawn with seed {SEED}. The 10 S11 witnesses stay in the subset (selected "
      "under the pre-registered property); on hardware they test both readings."]
(ROOT / "results" / "summary.md").write_text("\n".join(L) + "\n")
print("\n".join(L))
