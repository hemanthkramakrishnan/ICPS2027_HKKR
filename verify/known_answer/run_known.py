"""Harness self-test: hand-written programs with known verdicts, run through the same harnesses.

Expected verdicts are written down before running (EXPECTED below). Any mismatch means the
harness, not the generated code, is wrong. Run: python3 verify/known_answer/run_known.py
"""
import os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "verify"))
import verify_all as V  # noqa: E402

# (ML, LOGIX, UNO); "div0" means the spec property holds but a division by zero is reachable.
EXPECTED = {
    "S01_ok": ("SAFE", "SAFE", "SAFE"),
    "S01_bad": ("SAFE", "SAFE", "UNSAFE"),      # 16-bit intermediate wraps only on the Uno
    "S03_ok": ("SAFE", "SAFE", "SAFE"),
    "S03_bad": ("UNSAFE", "UNSAFE", "UNSAFE"),  # INT total wraps at 32,767 everywhere
    "S07_ok": ("SAFE", "SAFE", "SAFE"),
    "S07_div0": ("SAFE+div0", "SAFE+div0", "SAFE+div0"),
    "S08_ok": ("SAFE", "SAFE", "SAFE"),
    "S09_ok": ("SAFE", "SAFE", "SAFE"),
    "S09_bad": ("UNSAFE", "UNSAFE", "UNSAFE"),  # timer beats stop_pb
    "S10_ok": ("SAFE", "SAFE", "SAFE"),
    "S10_bad": ("UNSAFE", "UNSAFE", "UNSAFE"),  # level-sensitive ack
    "S11_ok": ("SAFE", "SAFE", "SAFE"),
    "S11_adj": ("UNSAFE", "UNSAFE", "UNSAFE"),      # fails the pre-registered property...
    "S11_adj_bad": ("UNSAFE", "UNSAFE", "UNSAFE"),
    "S13_ok": ("SAFE", "SAFE", "SAFE"),
    "S14_ok": ("SAFE", "SAFE", "SAFE"),
    "S15_ok": ("SAFE", "SAFE", "SAFE"),
    "S15_bad": ("UNSAFE", "UNSAFE", "UNSAFE"),  # s*100/4 is passed to INT_TO_DINT, which MATIEC casts to INT: wraps on every target
}

# Engineer-adjudicated S11 reading (ALT checks), checked on the LOGIX run.
EXPECTED_ALT = {"S11_ok": "SAFE", "S11_adj": "SAFE", "S11_adj_bad": "UNSAFE"}  # ...but S11_adj passes this one

ok_all = True
for name, exp in EXPECTED.items():
    sid = name[:3]
    model, regime = "_known", name
    build = ROOT / "build" / model / regime / sid
    shutil.rmtree(build, ignore_errors=True); build.mkdir(parents=True)
    p = subprocess.run([str(V.MATIEC / "iec2c"), "-I", str(V.MATIEC / "lib"), "-T", str(build),
                        str(Path(__file__).parent / f"{name}.st")], capture_output=True, text=True)
    if p.returncode:
        print(f"{name}: does not compile: {p.stderr.strip()[:200]}"); ok_all = False; continue
    got = []
    for cfg in V.CONFIGS:
        r = V.run_one((model, regime, sid, cfg))
        got.append(r["verdict"] + ("+div0" if r["div0"] else ""))
        if cfg == "LOGIX": alt = r.get("alt_verdict", "")
    match = tuple(got) == exp and (name not in EXPECTED_ALT or alt == EXPECTED_ALT[name])
    if name in EXPECTED_ALT: got.append(f"alt={alt}")
    ok_all &= match
    print(f"{'OK  ' if match else 'MISMATCH'} {name:9s} expected {exp} got {tuple(got)}")
shutil.rmtree(ROOT / "build" / "_known", ignore_errors=True)
shutil.rmtree(ROOT / "harness" / "gen" / "_known", ignore_errors=True)
print("ALL MATCH" if ok_all else "SOME MISMATCH")
