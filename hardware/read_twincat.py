"""Read results from a running TwinCAT PLC over ADS and save them as CSV (run on your Windows PC).

  py -m pip install pyads
  py read_twincat.py --bench                         # bench questions (local runtime)
  py read_twincat.py --batch pilot                   # results of hardware/twincat/pilot
  py read_twincat.py --batch pilot --ams 5.80.201.232.1.1 --platform twincat_cx7000   # on the CX7000
  py read_twincat.py --arm q3a                       # run divide-by-zero test Q3a (REAL), then read the bench
  py read_twincat.py --arm q3b                       # same for Q3b (integer)

Saves to results/hw/<platform>/<batch>/ and prints, per program, how many scans match the predicted
outputs. Nothing is changed in the PLC; it only reads.
"""
import argparse, csv, json, sys, time
from datetime import datetime, timezone
from pathlib import Path

try:
    import pyads
except ImportError:
    sys.exit("pyads is not installed: run  py -m pip install pyads")

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
T = {"BOOL": pyads.PLCTYPE_BOOL, "INT": pyads.PLCTYPE_INT, "DINT": pyads.PLCTYPE_DINT,
     "REAL": pyads.PLCTYPE_REAL, "UDINT": pyads.PLCTYPE_UDINT}
BENCH = [("q1_div_store", "INT"), ("q1_dint_store", "DINT"), ("q1_compare", "BOOL"), ("q2_inc", "INT"),
         ("q2_mul_store", "INT"), ("q2_conv", "INT"), ("size_int", "UDINT"),
         ("q3a_armed", "BOOL"), ("q3a_ran", "BOOL"), ("q3a_result", "REAL"), ("q3a_after", "BOOL"),
         ("q3b_armed", "BOOL"), ("q3b_ran", "BOOL"), ("q3b_result", "DINT"), ("q3b_after", "BOOL")]
EXPECT = {"q1_div_store": "100 = 32-bit math, -31 = 16-bit", "q1_dint_store": "100000 = 32-bit, -31072 = 16-bit",
          "q1_compare": "True = 32-bit", "q2_inc": "-32768 = wraps, 32767 = saturates",
          "q2_mul_store": "-31072 = wraps, 32767 = saturates", "q2_conv": "4464 = wraps", "size_int": "2 bytes",
          "q3a_after": "True = kept running after REAL divide by zero",
          "q3b_after": "True = kept running after integer divide by zero"}


def num(x):
    return int(x) if isinstance(x, bool) else x


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ams", default="127.0.0.1.1.1", help="AMS Net ID (default: this PC)")
    ap.add_argument("--port", type=int, default=851, help="PLC runtime port (851 = first PLC)")
    ap.add_argument("--platform", default="twincat_pc")
    ap.add_argument("--bench", action="store_true")
    ap.add_argument("--batch")
    ap.add_argument("--arm", choices=["q3a", "q3b"], help="set q3a_armed or q3b_armed TRUE, wait, then read the bench")
    a = ap.parse_args()
    plc = pyads.Connection(a.ams, a.port)
    plc.open()
    stamp = datetime.now(timezone.utc).isoformat(timespec="seconds")
    try:
        state = plc.read_state()
        names = {5: "RUN", 6: "STOP", 15: "CONFIG"}
        print(f"connected to {a.ams}:{a.port}, PLC state {names.get(state[0], state[0])} {state}")
        if a.arm:
            plc.write_by_name(f"P_Bench.{a.arm}_armed", True, pyads.PLCTYPE_BOOL)
            print(f"wrote P_Bench.{a.arm}_armed := TRUE; waiting 2 s")
            time.sleep(2)
            try:
                state = plc.read_state()
            except Exception as e:
                state = f"unreadable ({e})"
            names = {5: "RUN", 6: "STOP", 15: "CONFIG"}
            st = names.get(state[0], state[0]) if isinstance(state, tuple) else state
            print(f"PLC state after {a.arm}: {st} {state}")
            a.bench = True
        if a.bench:
            out = ROOT / "results" / "hw" / a.platform / "bench"
            out.mkdir(parents=True, exist_ok=True)
            rows = []
            for n, t in BENCH:
                v = plc.read_by_name(f"P_Bench.{n}", T[t])
                rows.append({"variable": n, "value": v, "meaning": EXPECT.get(n, "")})
                print(f"  {n:15s} = {v!s:12s} {EXPECT.get(n, '')}")
            f = out / f"bench_{stamp[:19].replace(':', '')}.csv"
            with open(f, "w", newline="") as fh:
                w = csv.DictWriter(fh, fieldnames=["variable", "value", "meaning"]); w.writeheader(); w.writerows(rows)
            print(f"saved {f}")
        if a.batch:
            pkg = HERE / "twincat" / a.batch
            man = json.load(open(pkg / "manifest.json"))
            done = plc.read_by_name(f"{man['main']}.bAllDone", pyads.PLCTYPE_BOOL)
            if not done:
                print(f"WARNING: {man['main']}.bAllDone is FALSE - the run has not finished; reading what is there.")
            out = ROOT / "results" / "hw" / a.platform / a.batch
            out.mkdir(parents=True, exist_ok=True)
            for p in man["programs"]:
                M, L = p["M"], p["L"]
                try:
                    plc.read_by_name(f"{p['prg']}.k", pyads.PLCTYPE_DINT)
                except Exception:
                    print(f"  {p['id']:28s} NOT IN THE PLC (excluded from the build?) - skipped")
                    continue
                ins = {n: plc.read_by_name(f"{p['prg']}.aIn_{n}", T[t] * M) for n, t in p["inputs"]}
                outs = {n: plc.read_by_name(f"{p['prg']}.aOut_{n}", T[t] * M) for n, t in p["outputs"]}
                k_done = plc.read_by_name(f"{p['prg']}.k", pyads.PLCTYPE_DINT)
                f = out / f"{p['id']}.csv"
                with open(f, "w", newline="") as fh:
                    w = csv.writer(fh)
                    w.writerow(["seq", "scan"] + [n for n, _ in p["inputs"]] + [n for n, _ in p["outputs"]])
                    for k in range(M):
                        w.writerow([k // L, k % L] + [num(ins[n][k]) for n, _ in p["inputs"]] + [num(outs[n][k]) for n, _ in p["outputs"]])
                # quick check against the predicted outputs shipped with the package
                pred = list(csv.reader(open(pkg / "predicted" / f"{p['id']}.csv")))[1:]
                vec = list(csv.reader(open(pkg / "vectors" / f"{p['id']}.csv")))[1:]
                bad_in = sum(1 for k in range(M) for j, (n, _) in enumerate(p["inputs"]) if int(vec[k][3 + j]) != num(ins[n][k]))
                diff = [k for k in range(min(M, k_done)) for j, (n, _) in enumerate(p["outputs"]) if int(pred[k][2 + j]) != num(outs[n][k])]
                print(f"  {p['id']:28s} scans run {k_done}/{M}  inputs as sent: {'yes' if bad_in == 0 else f'NO ({bad_in})'}"
                      f"  outputs = 32-bit prediction: {min(M, k_done) - len(set(diff))}/{min(M, k_done)}")
            (out / "read_info.json").write_text(json.dumps(dict(read_utc=stamp, ams=a.ams, port=a.port, all_done=bool(done),
                                                                ads_state=str(state)), indent=1))
            print(f"saved to {out}")
    finally:
        plc.close()


if __name__ == "__main__":
    main()
