"""Compare device output against the verifier's prediction and the spec's intent.

Usage:  python3 compare.py board_output.txt [label]
Input:  any text containing SELF,... and/or LIVE,... rows (Serial Monitor copy-paste is fine;
        colour codes and stray characters are stripped).
Output: a summary, plus results_<label>.csv with one coded row per reading.

Outcome codes (pre-registered):
  MATCH-SAFE    verifier predicted correct, device correct
  MATCH-UNSAFE  verifier predicted a miss, device missed  (prediction confirmed)
  MISSED        verifier predicted correct, device wrong  (verifier missed a real bug)
  PHANTOM       verifier predicted a miss, device correct (verifier cried wolf)
"""
import csv, re, sys, pathlib
from collections import Counter

def wrap16(x):
    x &= 0xFFFF
    return x - 0x10000 if x > 0x7FFF else x

def cdiv(a, b):
    q = abs(a) // abs(b)
    return q if (a >= 0) == (b > 0) else -q

def predicted_int_alarm(raw):        # what hardware-faithful verification predicts (16-bit INT)
    return int(cdiv(wrap16(raw * 100), 1023) >= 80)

def intended(raw):                   # the spec, exact arithmetic
    return int(raw * 100 >= 80 * 1023)

def main(path, label):
    text = pathlib.Path(path).read_text(errors="ignore")
    text = re.sub(r"\x1b\[[0-9;]*m", "", text)
    rows = [m.group(0).split(",") for m in re.finditer(r"(SELF|LIVE),-?\d+(,-?\d+){7}", text)]
    if not rows:
        sys.exit("No SELF/LIVE rows found. Paste the Serial Monitor output into the file.")
    out, tally = [], {"SELF": Counter(), "LIVE": Counter()}
    dint_wrong = Counter()
    for tag, raw, ip, ipct, ia, dp, dpct, da, _ in rows:
        raw, ia, da = int(raw), int(ia), int(da)
        want, pred = intended(raw), predicted_int_alarm(raw)
        pred_ok, dev_ok = pred == want, ia == want
        code = {(True, True): "MATCH-SAFE", (False, False): "MATCH-UNSAFE",
                (True, False): "MISSED", (False, True): "PHANTOM"}[(pred_ok, dev_ok)]
        if ia != pred: code += "*"          # device disagreed with the prediction itself
        tally[tag][code] += 1
        dint_wrong[tag] += da != want
        out.append(dict(tag=tag, adc=raw, intended=want, predicted_int=pred, device_int=ia,
                        device_int_prod=ip, device_dint=da, code=code,
                        mechanism="W" if code.startswith("MATCH-UNSAFE") else ""))
    dest = pathlib.Path(path).with_name(f"results_{label}.csv")
    with dest.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=out[0].keys()); w.writeheader(); w.writerows(out)

    print(f"=== {label}: {len(rows)} readings ===")
    for tag in ("SELF", "LIVE"):
        n = sum(tally[tag].values())
        if not n: continue
        print(f"\n{tag} ({'all 1024 values through the arithmetic' if tag == 'SELF' else 'real ADC readings'}): {n} rows")
        for code in ("MATCH-SAFE", "MATCH-UNSAFE", "MISSED", "PHANTOM"):
            k = tally[tag][code] + tally[tag][code + "*"]
            if k: print(f"  {code:13s} {k:5d}")
        star = sum(v for c, v in tally[tag].items() if c.endswith("*"))
        print(f"  device disagreed with verifier prediction: {star}")
        print(f"  DINT version wrong: {dint_wrong[tag]}")
    sel = [r for r in out if r["tag"] == "SELF"]
    if sel:
        miss = [r["adc"] for r in sel if r["intended"] and not r["device_int"]]
        if miss: print(f"\nINT alarm silent for every reading {min(miss)}-{max(miss)} ({len(miss)} values): tank >= 80%, no alarm.")
    print(f"\nwrote {dest}")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "board")
