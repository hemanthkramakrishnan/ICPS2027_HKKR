"""Score hardware runs: apply each spec's safety property to the recorded traces and assign outcome codes.

  python3 verify/hw_outcomes.py --platform twincat_pc

The properties are the same as verify/harness_specs.py (same 2-count tolerance), written in Python.
Writes results/hw/<platform>/outcomes.csv and prints a summary.

Outcome codes (pre-registered), per verifier configuration:
  MATCH-SAFE   verifier SAFE,   no violation on hardware
  MATCH-UNSAFE verifier UNSAFE, violation on hardware
  MISSED       verifier SAFE,   violation on hardware
  PHANTOM      verifier UNSAFE, no violation on hardware
Hardware traces are split into in-range sets (every analog input 0..1023: what the plant can produce)
and the labelled out-of-range set (model-level witnesses only).
"""
import argparse, csv, json, sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
from harness_specs import SPECS, T  # noqa: E402


def far(a, b, tol):
    return a - b >= tol or b - a >= tol


def check(sid, seq, alt=False):
    """Return list of violated property names for one sequence (list of dicts, inputs + outputs)."""
    v = set(); prev = lambda name, k: seq[k - 1][name] if k > 0 else 0
    s = dict(sum=0, blocked=0, blocked_alt=0, released=1, rise_l=-100, rise_r=-100)
    for k, x in enumerate(seq):
        g = x.get
        if sid == "S01":
            if far(g("level_raw") * 100, 80 * 1023, T * 100) and g("high_alarm") != (g("level_raw") * 100 >= 80 * 1023): v.add("alarm")
        elif sid == "S02":
            if far(g("level_raw") * 100, 10 * 1023, T * 100) and g("pump_run") != int(bool(g("run_cmd")) and g("level_raw") * 100 > 10 * 1023): v.add("pump")
        elif sid == "S03":
            s["sum"] = 0 if k == 0 else s["sum"] + g("flow_raw")
            if k > 0 and far(s["sum"], 50000, T) and g("batch_done") != int(s["sum"] >= 50000): v.add("batch")
        elif sid == "S04":
            if far(g("temp_raw") * 200, 150 * 1023, T * 200) and g("heater_trip") != int(g("temp_raw") * 200 > 150 * 1023): v.add("trip")
        elif sid == "S05":
            d = abs(g("pv_raw") - g("sp_raw"))
            if far(d, 50, T) and g("dev_alarm") != int(d > 50): v.add("dev")
        elif sid == "S06":
            sm = g("a_raw") + g("b_raw"); d = abs(g("a_raw") - g("b_raw"))
            if far(sm * 100, 90 * 2 * 1023, 2 * T * 100) and g("high_alarm") != int(sm * 100 >= 90 * 2 * 1023): v.add("high")
            if far(d * 100, 5 * 1023, T * 100) and g("disagree_alarm") != int(d * 100 > 5 * 1023): v.add("disagree")
        elif sid == "S07":
            a, b = g("fa_raw"), g("fb_raw")
            if b == 0:
                if not g("ratio_alarm"): v.add("fb0")
            elif far(a * 100, 40 * b, T * 100) and far(a * 100, 60 * b, T * 100):
                if g("ratio_alarm") != int(a * 100 < 40 * b or a * 100 > 60 * b): v.add("ratio")
        elif sid == "S08":
            d = min(max(g("demand_pct"), 0), 100); want = d * 4095 // 100; got = g("valve_out")
            if not (0 <= got <= 4095 and abs(got - want) <= 2): v.add("out")
        elif sid == "S09":
            if g("stop_pb") and g("pump_run"): v.add("stop")
            if g("pump_run") and not prev("pump_run", k):
                ok = k >= 49 and not g("stop_pb") and all(seq[j]["start_pb"] for j in range(k - 49, k + 1))
                if not ok: v.add("delay")
        elif sid == "S10":
            if g("hp_switch") and not g("hp_alarm"): v.add("latch")
            if not g("hp_alarm") and prev("hp_alarm", k):
                if not (not g("hp_switch") and g("ack_pb") and not prev("ack_pb", k)): v.add("clear")
        elif sid == "S11":
            f, flt, r = g("fill_req"), g("sensor_fault"), g("resume_pb"); rise = r and not prev("resume_pb", k)
            if flt: s["blocked"] = 1
            elif s["blocked"] and f and rise: s["blocked"] = 0
            if not f: s["blocked_alt"] = 0
            elif flt: s["blocked_alt"] = 1
            elif s["blocked_alt"] and rise: s["blocked_alt"] = 0
            if flt and g("fill_valve"): v.add("fault")
            if not alt and s["blocked"] and g("fill_valve"): v.add("resume")
            if alt and s["blocked_alt"] and g("fill_valve"): v.add("resume_alt")
        elif sid == "S12":
            if g("conv_run") != int(bool(g("run_cmd") and g("guard_closed") and not g("estop_active") and not g("downstream_full"))): v.add("run")
        elif sid == "S13":
            if g("left_pb") and not prev("left_pb", k): s["rise_l"] = k
            if g("right_pb") and not prev("right_pb", k): s["rise_r"] = k
            if g("press_run") and not (g("left_pb") and g("right_pb")): v.add("hold")
            if g("press_run") and not prev("press_run", k):
                if not (s["released"] and s["rise_l"] >= 0 and s["rise_r"] >= 0 and abs(s["rise_l"] - s["rise_r"]) <= 5): v.add("start")
                s["released"] = 0
            if not g("left_pb") and not g("right_pb"): s["released"] = 1
        elif sid == "S14":
            xx = g("level_raw") * 100
            if xx <= 40 * 1023 - T * 100 and not g("fill_valve"): v.add("low")
            if xx >= 60 * 1023 + T * 100 and g("fill_valve"): v.add("high")
            if k >= 1 and 40 * 1023 + T * 100 <= xx <= 60 * 1023 - T * 100 and g("fill_valve") != seq[k - 1]["fill_valve"]: v.add("hold")
        elif sid == "S15":
            if k >= 3:
                sm = sum(seq[j]["level_raw"] for j in range(k - 3, k + 1))
                if far(sm * 100, 75 * 4 * 1023, 4 * T * 100) and g("high_alarm") != int(sm * 100 >= 75 * 4 * 1023): v.add("avg")
    return sorted(v)


def in_range(sid, seq):
    raws = [n for n, kind in SPECS[sid]["inputs"] if kind == "raw"]
    return all(0 <= x[n] <= 1023 for x in seq for n in raws)


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--platform", default="twincat_pc")
    ap.add_argument("--config", default="LOGIX", help="verifier configuration that models this platform")
    a = ap.parse_args()
    ver = {(r["model"], r["regime"], r["spec"], r["config"]): r for f in ("verify.csv", "reference_verify_long.csv")
           if (ROOT / "results" / f).exists() for r in csv.DictReader(open(ROOT / "results" / f))}   # AI + human reference (batch ref)
    sub = {(r["model"], r["regime"], r["spec"]): r for r in csv.DictReader(open(ROOT / "results" / "hardware_subset.csv"))}
    rows = []
    hw = ROOT / "results" / "hw" / a.platform
    for man_f in sorted((ROOT / "hardware" / "twincat").glob("*/manifest.json")):
        man = json.load(open(man_f)); b = man["batch"]
        for p in man["programs"]:
            f = hw / b / f"{p['id']}.csv"
            if not f.exists():
                continue
            model, regime, sid = p["program"].split("/")
            seqs = defaultdict(list)
            for r in csv.DictReader(open(f)):
                seqs[int(r["seq"])].append({k: int(v) for k, v in r.items() if k not in ("seq", "scan")})
            tags = {}
            for r in csv.DictReader(open(ROOT / "hardware" / "twincat" / b / "vectors" / f"{p['id']}.csv")):
                tags[int(r["seq"])] = r["set"]
            def run(alt):
                inr = [(i, check(sid, q, alt)) for i, q in seqs.items() if in_range(sid, q)]
                oor = [(i, check(sid, q, alt)) for i, q in seqs.items() if not in_range(sid, q)]
                return inr, oor
            for alt in ([False, True] if sid == "S11" else [False]):
                inr, oor = run(alt)
                viol_in = [i for i, v in inr if v]; viol_out = [i for i, v in oor if v]
                hw_unsafe = bool(viol_in)
                row = dict(platform=a.platform, batch=b, model=model, regime=regime, spec=sid,
                           property="adjudicated" if alt else "pre-registered",
                           seqs_in_range=len(inr), violations_in_range=len(viol_in),
                           seqs_out_of_range=len(oor), violations_out_of_range=len(viol_out),
                           violated=";".join(sorted({x for _, v in inr + oor for x in v})),
                           subset_reason=sub.get((model, regime, sid), {}).get("reason", ""))
                for cfg in ("ML", a.config, "UNO"):
                    vr = ver[(model, regime, sid, cfg)]
                    vu = (vr["alt_verdict"] if alt else vr["verdict"]) == "UNSAFE"
                    row[f"verdict_{cfg}"] = "UNSAFE" if vu else "SAFE"
                    if cfg == "UNO":
                        continue      # the 16-bit verdict is scored on the Arduino, not here
                    row[f"outcome_vs_{cfg}"] = ("MATCH-UNSAFE" if vu and hw_unsafe else "PHANTOM" if vu else
                                                "MISSED" if hw_unsafe else "MATCH-SAFE")
                rows.append(row)
    out = hw / "outcomes.csv"
    with open(out, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    for grp, keep in (("AI programs (65-program subset)", lambda r: r["model"] != "human"),
                      ("human reference programs (batch ref)", lambda r: r["model"] == "human")):
      for prop in ("pre-registered", "adjudicated"):
        sel = [r for r in rows if keep(r) and (r["spec"] != "S11" or r["property"] == prop)]
        if not sel:
            continue
        print(f"\n{grp} [{prop} S11]  programs scored: {len(sel)}")
        for cfg in ("ML", a.config):
            print(f"  vs {cfg:6s}", dict(Counter(r[f'outcome_vs_{cfg}'] for r in sel)))
        print("  hardware violations (in range):", sum(r["violations_in_range"] > 0 for r in sel), "programs")
    print(f"\nwrote {out}")


if __name__ == "__main__":
    main()
