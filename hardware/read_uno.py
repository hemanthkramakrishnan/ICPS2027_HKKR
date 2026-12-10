"""Run a batch on the Arduino Uno: stream each scan's inputs over USB, record the outputs (Windows PC).

  py -m pip install pyserial
  py read_uno.py --port COM5 --batch u1

Upload hardware/uno/<batch>/hwgap_<batch>/hwgap_<batch>.ino first (Arduino IDE, board: Arduino Uno),
and close the IDE's Serial Monitor. Saves results/hw/arduino_uno/<batch>/<id>.csv and prints, per
program, how many scans equal the simulator's 16-bit prediction.
"""
import argparse, csv, json, sys, time
from datetime import datetime, timezone
from pathlib import Path

try:
    import serial
except ImportError:
    sys.exit("pyserial is not installed: run  py -m pip install pyserial")

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def ask(port, line):
    port.write((line + "\n").encode())
    reply = port.readline().decode(errors="replace").strip()
    if not reply:
        raise RuntimeError(f"no reply to '{line}' (wrong sketch uploaded, or Serial Monitor open?)")
    return reply


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", required=True, help="e.g. COM5 (Arduino IDE: Tools > Port)")
    ap.add_argument("--batch", required=True)
    ap.add_argument("--only", help="run one program id only")
    a = ap.parse_args()
    pkg = HERE / "uno" / a.batch
    man = json.load(open(pkg / "manifest.json"))
    out = ROOT / "results" / "hw" / "arduino_uno" / a.batch
    out.mkdir(parents=True, exist_ok=True)
    port = serial.Serial(a.port, 115200, timeout=3)
    time.sleep(2.5)                       # the Uno resets when the port opens
    banner = port.readline().decode(errors="replace").strip()
    if f"READY {a.batch}" not in banner:
        sys.exit(f"expected 'READY {a.batch}' from the board, got '{banner}'. Is hwgap_{a.batch}.ino uploaded?")
    n = int(ask(port, "N"))
    if n != len(man["programs"]):
        sys.exit(f"board has {n} programs, manifest has {len(man['programs'])}")
    stamp = datetime.now(timezone.utc).isoformat(timespec="seconds")
    t0 = time.time(); total = same = 0
    for p in man["programs"]:
        if a.only and p["id"] != a.only:
            continue
        if ask(port, f"P {p['index']}") != "OK":
            sys.exit(f"board refused program {p['index']}")
        vec = list(csv.reader(open(pkg / "vectors" / f"{p['id']}.csv")))[1:]
        pred = list(csv.reader(open(pkg / "predicted16" / f"{p['id']}.csv")))[1:]
        nin, nout = len(p["inputs"]), len(p["outputs"])
        rows, match = [], 0
        for i, v in enumerate(vec):
            seq, k, ins = int(v[0]), int(v[2]), [int(x) for x in v[3:3 + nin]]
            if k == 0:
                ask(port, "R")
            o = [int(x) for x in ask(port, "S " + " ".join(map(str, [k] + ins))).split()][:nout]
            rows.append([seq, k] + ins + o)
            match += o == [int(x) for x in pred[i][2:2 + nout]]
        with open(out / f"{p['id']}.csv", "w", newline="") as fh:
            w = csv.writer(fh)
            w.writerow(["seq", "scan"] + [n for n, _ in p["inputs"]] + [n for n, _ in p["outputs"]])
            w.writerows(rows)
        total += len(vec); same += match
        print(f"  {p['id']:28s} scans {len(vec):5d}  outputs = 16-bit prediction: {match}/{len(vec)}")
    port.close()
    (out / "read_info.json").write_text(json.dumps(dict(read_utc=stamp, port=a.port, seconds=round(time.time() - t0)), indent=1))
    print(f"all programs: {same}/{total} scans equal to the prediction; saved to {out}")


if __name__ == "__main__":
    main()
