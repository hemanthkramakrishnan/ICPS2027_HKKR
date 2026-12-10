"""Shared pieces for the hardware runs: test vectors, predicted outputs, POU splitting and renaming.

Everything a platform runs is produced from here, so all platforms get identical programs and inputs.
"""
import csv, json, random, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
from harness_specs import SPECS  # noqa: E402

SPEC_META = {s["id"]: s for s in json.load(open(ROOT / "specs" / "specs.json"))}
MATIEC_C = Path("/root/matiec/lib/C")
SEED = 20261016


def io_types(sid):
    """(inputs, outputs) as lists of (name, IEC type) from the fixed spec interface."""
    sp = SPECS[sid]
    ins = [(n, "BOOL" if k == "bool" else "INT") for n, k in sp["inputs"]]
    outs = [(n, SPEC_META[sid]["outputs"][i][1].split(",")[0].strip()) for i, n in enumerate(sp["outputs"])]
    return ins, outs


def prog_id(model, regime, sid):
    return f"{sid}_{model}_{regime}"


def src_path(model, regime, sid):
    """Structured Text source of a program: generated/<model>/<regime>/<SID>.st, or for the human
    reference programs (RO4) reference/<SID>.st (regime 'ref', the current file) or
    reference/versions/<SID>_<regime>.st (an earlier version, e.g. regime 'v1' = first declared)."""
    if model == "human":
        return ROOT / "reference" / (f"{sid}.st" if regime == "ref" else f"versions/{sid}_{regime}.st")
    return ROOT / "generated" / model / regime / f"{sid}.st"


# ------------------------------------------------------------------ test vectors
def _witness_seqs(model, regime, sid):
    """Counterexamples from results/verify.csv as full-length sequences, tagged by config."""
    sp = SPECS[sid]; L = sp["scans"]
    out = []
    rows = csv.DictReader(open(ROOT / "results" / "verify.csv"))
    if model == "human":   # reference programs: counterexamples straight from the verifier (not truncated)
        import verify_all as V
        rows = []
        for cfg in V.CONFIGS:
            r = V.run_one((model, regime, sid, cfg))
            rows.append(dict(model=model, regime=regime, spec=sid, config=cfg, verdict=r["verdict"], witness=r.get("witness", "")))
    for r in rows:
        if (r["model"], r["regime"], r["spec"]) != (model, regime, sid) or r["verdict"] != "UNSAFE":
            continue
        vals = {}
        for m in re.finditer(r"(\w+)\[(\d+)\]=(-?\d+)", r["witness"]):
            vals[(m.group(1), int(m.group(2)))] = int(m.group(3))
        seq = [{n: vals.get((n, k), 0) for n, _ in sp["inputs"]} for k in range(L)]
        if sid == "S03":
            for k in range(L): seq[k]["reset"] = int(k == 0)
        oor = any(not 0 <= seq[k][n] <= 1023 for k in range(L) for n, kind in sp["inputs"] if kind == "raw")
        out.append((f"witness_{r['config']}" + ("_out_of_range" if oor else ""), seq))
    return out


def _designed_seqs(sid, rng):
    """Sweeps for one-scan specs, seeded random sequences for multi-scan specs."""
    sp = SPECS[sid]; L = sp["scans"]; names = [n for n, _ in sp["inputs"]]
    one = lambda **kw: [kw]
    seqs = []
    if sid in ("S01", "S04"):
        seqs = [one(**{names[0]: v}) for v in range(1024)]
    elif sid == "S02":
        seqs = [one(run_cmd=c, level_raw=v) for c in (0, 1) for v in range(1024)]
    elif sid in ("S05", "S06", "S07"):
        grid = list(range(0, 1024, 31)) + [1023]
        pairs = {(a, b) for a in grid for b in grid}
        while len(pairs) < len(grid) ** 2 + 400:
            pairs.add((rng.randrange(1024), rng.randrange(1024)))
        seqs = [one(**{names[0]: a, names[1]: b}) for a, b in sorted(pairs)]
    elif sid == "S08":
        vals = set(range(-20, 121)) | {-32768, -32767, -1000, -101, 101, 1000, 32766, 32767}
        while len(vals) < 141 + 8 + 100:
            vals.add(rng.randrange(-32768, 32768))
        seqs = [one(demand_pct=v) for v in sorted(vals)]
    elif sid == "S12":
        seqs = [one(run_cmd=a, guard_closed=b, estop_active=c, downstream_full=d)
                for a in (0, 1) for b in (0, 1) for c in (0, 1) for d in (0, 1)]
    else:  # multi-scan: 20 seeded sequences of the harness length
        for s in range(20):
            seq = []
            if sid == "S03":
                lo = 950 if s < 10 else 0          # half the sequences can cross 50,000 within 50 scans
                seq = [dict(flow_raw=rng.randint(lo, 1023), reset=int(k == 0)) for k in range(L)]
            elif sid == "S09":                     # held buttons: runs of 1-60 scans
                k, start = 0, []
                while len(start) < L:
                    start += [rng.random() < 0.6] * rng.randint(1, 60)
                seq = [dict(start_pb=int(start[k]), stop_pb=int(rng.random() < 0.05)) for k in range(L)]
            elif sid in ("S14", "S15"):
                seq = [dict(level_raw=rng.choice([rng.randrange(1024), rng.randint(380, 640), rng.randint(740, 800)]))
                       for _ in range(L)]
            else:                                  # S10, S11, S13: random BOOLs
                seq = [{n: int(rng.random() < 0.5) for n in names} for _ in range(L)]
            seqs.append(seq)
    tag = "sweep" if L == 1 else "random"
    return [(tag, q) for q in seqs]


def vectors(model, regime, sid):
    """List of (set_tag, sequence); each sequence has exactly SPECS[sid]['scans'] scans."""
    rng = random.Random(f"{SEED}-{sid}")          # same designed vectors for every program of a spec
    return _witness_seqs(model, regime, sid) + _designed_seqs(sid, rng)


def write_vectors_csv(path, sid, seqs):
    names = [n for n, _ in SPECS[sid]["inputs"]]
    with open(path, "w", newline="") as f:
        w = csv.writer(f); w.writerow(["seq", "set", "scan", *names])
        for i, (tag, seq) in enumerate(seqs):
            for k, sc in enumerate(seq):
                w.writerow([i, tag, k, *[sc[n] for n in names]])


# ------------------------------------------------------------------ predicted outputs (MATIEC C on the host: 32-bit int)
DRIVER = r'''#include "iec_std_lib.h"
double iec_lib_fmod(double x, double y) { return x - (double)(long long)(x / y) * y; }  /* runtime-provided in Beremiz */
#define _____time_add __time_add
#define _____time_sub __time_sub
#define _____time_mul __time_mul
#define _____time_div __time_div
IEC_TIME __CURRENT_TIME;
IEC_BOOL __DEBUG;
#include "accessor.h"
#include "POUS.h"
#include "POUS.c"
#include <stdio.h>
#include <string.h>
int main(void) {
  static FB_data__ fb; long seq, k, prev = -1; char tag[64]; long v[8];
  char line[512]; fgets(line, sizeof line, stdin);
  while (fgets(line, sizeof line, stdin)) {
    int n = sscanf(line, "%ld,%63[^,],%ld" SCANF_FMT, &seq, tag, &k SCANARGS);
    if (n < 3) continue;
    if (seq != prev) { memset(&fb, 0, sizeof fb); FB_init__(&fb, 0); prev = seq; }
    __CURRENT_TIME.tv_sec = (k * 100) / 1000; __CURRENT_TIME.tv_nsec = ((k * 100) % 1000) * 1000000L;
SET_INPUTS
    FB_body__(&fb);
    printf("%ld,%ld" PRINT_FMT "\n", seq, k PRINT_ARGS);
  }
  return 0;
}
'''


def predict(model, regime, sid, vec_csv, out_csv, workdir):
    """Run the verifier's C model of the program over the vectors (gcc, 32-bit int)."""
    ins, outs = io_types(sid); fb = SPEC_META[sid]["fb"].upper()
    src = (DRIVER.replace("FB_data__", f"{fb}_data__").replace("FB_init__", f"{fb}_init__")
           .replace("FB_body__", f"{fb}_body__")
           .replace("SCANF_FMT", '"' + ",%ld" * len(ins) + '"')
           .replace("SCANARGS", "".join(f", &v[{i}]" for i in range(len(ins))))
           .replace("SET_INPUTS", "\n".join(f"    fb.{n.upper()}.value = v[{i}];" for i, (n, _) in enumerate(ins)))
           .replace("PRINT_FMT", '"' + ",%ld" * len(outs) + '"')
           .replace("PRINT_ARGS", "".join(f", (long)fb.{n.upper()}.value" for n, _ in outs)))
    workdir.mkdir(parents=True, exist_ok=True)
    (workdir / "driver.c").write_text(src)
    build = ROOT / "build" / model / regime / sid
    exe = workdir / "driver"
    subprocess.run(["gcc", "-O0", "-w", "-o", str(exe), str(workdir / "driver.c"), "-I", str(MATIEC_C), "-I", str(build), "-lm"],
                   check=True)
    with open(vec_csv) as fi:
        res = subprocess.run([str(exe)], stdin=fi, capture_output=True, text=True, check=True).stdout
    with open(out_csv, "w") as fo:
        fo.write("seq,scan," + ",".join(n for n, _ in outs) + "\n" + res)


# ------------------------------------------------------------------ splitting ST into POUs, renaming
def _strip_comments_mask(text):
    """Same-length copy with comments and strings blanked, so keyword searches ignore them."""
    out, i, n = list(text), 0, len(text)
    while i < n:
        if text.startswith("(*", i):
            j = text.find("*)", i + 2); j = n if j < 0 else j + 2
        elif text.startswith("//", i):
            j = text.find("\n", i); j = n if j < 0 else j
        elif text[i] in "'\"":
            j = text.find(text[i], i + 1); j = n if j < 0 else j + 1
        else:
            i += 1; continue
        for p in range(i, j):
            if out[p] != "\n": out[p] = " "
        i = j
    return "".join(out)


def split_pous(src):
    """[(kind, name, declaration, implementation)] for each POU; TYPE blocks returned with kind 'TYPE'."""
    mask = _strip_comments_mask(src)
    pous = []
    for m in re.finditer(r"^[ \t]*(FUNCTION_BLOCK|FUNCTION|PROGRAM|TYPE)\b\s+(\w+)", mask, re.M | re.I):
        kind, name = m.group(1).upper(), m.group(2)
        end = re.compile(rf"\bEND_{kind}\b", re.I).search(mask, m.end())
        if not end:
            raise ValueError(f"no END_{kind} for {name}")
        if kind == "TYPE":
            pous.append((kind, name, src[m.start():end.end()].strip(), "")); continue
        # declaration = header + VAR blocks (and comments between them)
        pos = mask.find("\n", m.start()); pos = len(mask) if pos < 0 else pos
        while True:
            nxt = re.compile(r"\S").search(mask, pos, end.start())
            if not nxt or not re.match(r"VAR", mask[nxt.start():], re.I):
                break
            ev = re.compile(r"\bEND_VAR\b", re.I).search(mask, nxt.start())
            pos = ev.end()
        decl = src[m.start():pos].strip("\n")
        impl = src[pos:end.start()].strip("\n")
        pous.append((kind, name, decl, impl))
    return pous


def rename(text, names, suffix):
    """Whole-word, case-insensitive rename of each defined POU name (ST identifiers ignore case)."""
    for nm in sorted(names, key=len, reverse=True):
        text = re.sub(rf"(?<![\w]){re.escape(nm)}(?![\w])", nm + suffix, text, flags=re.I)
    return text
