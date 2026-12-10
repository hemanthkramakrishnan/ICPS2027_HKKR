"""Score the Arduino Uno runs: scans vs the 16-bit prediction, safety property per sequence, outcome codes.

  python3 verify/score_uno.py            # batches uall, x1, x2 (those present)

Writes results/hw/arduino_uno/outcomes.csv (one row per program x property x config) and prints a summary.
A program is unsafe on hardware if any in-range sequence of the test suite violates its property.
"""
import csv, json, sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
from hw_outcomes import check, in_range  # noqa: E402

BATCHES = ["uall", "x1", "x2", "ref"]


def main():
    ver = {(r["model"], r["regime"], r["spec"], r["config"]): r for f in ("verify.csv", "reference_verify_long.csv")
           if (ROOT / "results" / f).exists() for r in csv.DictReader(open(ROOT / "results" / f))}   # AI + human reference (batch ref)
    rows, scans = [], Counter()
    for b in BATCHES:
        res = ROOT / "results" / "hw" / "arduino_uno" / b
        if not res.exists():
            continue
        man = json.load(open(ROOT / "hardware" / "uno" / b / "manifest.json"))
        for p in man["programs"]:
            model, regime, sid = p["program"].split("/")
            got = list(csv.DictReader(open(res / f"{p['id']}.csv")))
            pred = list(csv.reader(open(ROOT / "hardware" / "uno" / b / "predicted16" / f"{p['id']}.csv")))[1:]
            outs = [n for n, _ in p["outputs"]]
            scans[b, "total"] += len(got)
            scans[b, "same16"] += sum([int(g[n]) for n in outs] == [int(x) for x in q[2:2 + len(outs)]] for g, q in zip(got, pred))
            seqs = defaultdict(list)
            for r in got:
                seqs[int(r["seq"])].append({k: int(v) for k, v in r.items() if k not in ("seq", "scan")})
            for alt in ([False, True] if sid == "S11" else [False]):
                inr = [q for q in seqs.values() if in_range(sid, q)]
                viol = sum(bool(check(sid, q, alt)) for q in inr)
                for cfg in ("UNO", "ML"):
                    vr = ver[(model, regime, sid, cfg)]
                    vu = (vr["alt_verdict"] if alt else vr["verdict"]) == "UNSAFE"
                    hw = viol > 0
                    rows.append(dict(platform="arduino_uno", batch=b, model=model, regime=regime, spec=sid,
                                     property="adjudicated" if alt else "pre-registered", config=cfg,
                                     verdict="UNSAFE" if vu else "SAFE", violations_in_range=viol, seqs_in_range=len(inr),
                                     outcome="MATCH-UNSAFE" if vu and hw else "PHANTOM" if vu else "MISSED" if hw else "MATCH-SAFE"))
    out = ROOT / "results" / "hw" / "arduino_uno" / "outcomes.csv"
    with open(out, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    for b in BATCHES:
        if scans[b, "total"]:
            print(f"{b}: {scans[b, 'same16']}/{scans[b, 'total']} scans equal the 16-bit prediction")
    for grp, sel in (("65-program subset (uall)", lambda r: r["batch"] == "uall"),
                     ("100 extension programs (x1+x2)", lambda r: r["batch"] in ("x1", "x2")),
                     ("human reference programs (ref)", lambda r: r["batch"] == "ref")):
        for prop in ("pre-registered", "adjudicated"):
            for cfg in ("UNO", "ML"):
                s = [r for r in rows if sel(r) and r["config"] == cfg and (r["spec"] != "S11" or r["property"] == prop)]
                if s:
                    print(f"  {grp:32s} {prop:15s} vs {cfg:3s}: {dict(Counter(r['outcome'] for r in s))}")
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
