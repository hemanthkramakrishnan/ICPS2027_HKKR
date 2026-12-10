"""Latent-overflow analysis (added 2026-11-25, after the main results; exploratory).

  python3 verify/latent_overflow.py [--set corpus|human|draws|all]  -> results/latent_overflow.csv, latent_overflow.md

Question: is DeepSeek's S08 16-bit wrap the only integer overflow in the generated code, or one visible case of a
larger class? For every compiling program, CBMC runs the target-aware harness (inputs as the spec allows: analog
0-1023, other inputs any value of their type) at 32-bit and 16-bit arithmetic with --signed-overflow-check and
--conversion-check, and records every check that FAILS inside the program's own code (POUS.c), whether or not the
safety property also fails. An overflow that the property does not catch (e.g. the wrapped value is clamped later) is
"latent": harmless here, but a hazard if the code is reused or the clamping changes.
"""
import argparse, csv, json, os, subprocess, sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
import verify_all as V  # noqa: E402

CFGS = ["LOGIX", "UNO"]
CHECKS = ["--signed-overflow-check", "--conversion-check"]


def run(job):
    model, regime, sid, cfg = job
    build = ROOT / "build" / model / regime / sid
    hdir = ROOT / "harness" / "gen_overflow" / model / regime
    hdir.mkdir(parents=True, exist_ok=True)
    h = hdir / f"{sid}_{cfg}.c"
    h.write_text(V.harness_c(sid, cfg))
    cmd = ["cbmc", str(h), "-I", str(V.MATIEC / "lib" / "C"), "-I", str(build), *V.CONFIGS[cfg]["flags"],
           "--unwind", str(V.SPECS[sid]["scans"] + 10), "--unwinding-assertions", *CHECKS,
           "--external-sat-solver", "cadical", "--json-ui"]
    row = dict(model=model, regime=regime, spec=sid, config=cfg, status="ERROR", property_fails=False,
               overflow_sites="", conversion_sites="", n_overflow=0, n_conversion=0)
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=900).stdout
        msgs = json.loads(out)
    except Exception as e:
        row["status"] = f"ERROR {type(e).__name__}"; return row
    res = [r for m in msgs if isinstance(m, dict) and "result" in m for r in m["result"]]
    if not res:
        return row
    row["status"] = "OK"
    fails = [r for r in res if r.get("status") == "FAILURE"]
    row["property_fails"] = any(r.get("description", "").startswith(sid) for r in fails)
    own = [r for r in fails if str(r.get("sourceLocation", {}).get("file", "")).endswith("POUS.c")]
    ov = sorted({r["description"] for r in own if ".overflow." in r["property"]})
    cv = sorted({r["description"] for r in own if ".conversion." in r["property"] or "conversion" in r.get("description", "")} - set(ov))
    row.update(overflow_sites=" | ".join(ov)[:600], conversion_sites=" | ".join(cv)[:600], n_overflow=len(ov), n_conversion=len(cv))
    return row


def programs(which):
    jobs = []
    if which in ("corpus", "all"):
        jobs += [(r["model"], r["regime"], r["spec"]) for r in csv.DictReader(open(ROOT / "results" / "compile.csv")) if r["compiles"] == "True"]
    if which in ("human", "all"):
        jobs += [("human", "ref", f"S{i:02d}") for i in range(1, 16) if (ROOT / "build" / "human" / "ref" / f"S{i:02d}" / "POUS.c").exists()]
    if which in ("draws", "all"):
        jobs += [(p.parts[-3], p.parts[-2], p.parts[-1]) for p in sorted((ROOT / "build").glob("*/*_d*/S*")) if (p / "POUS.c").exists()]
    return [(m, r, s, c) for m, r, s in jobs for c in CFGS]


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--set", default="all"); a = ap.parse_args()
    cache_f = ROOT / "results" / "latent_overflow_cache.jsonl"
    cache = {}
    if cache_f.exists():
        for line in cache_f.read_text().splitlines():
            v = json.loads(line); cache[(v["model"], v["regime"], v["spec"], v["config"])] = v
    jobs = programs(a.set)
    todo = [j for j in jobs if j not in cache or not cache[j]["status"].startswith("OK")]
    print(f"{len(jobs)} runs, {len(todo)} to do", flush=True)
    with ProcessPoolExecutor(os.cpu_count()) as ex, open(cache_f, "a") as fh:
        for v in ex.map(run, todo):
            cache[(v["model"], v["regime"], v["spec"], v["config"])] = v; fh.write(json.dumps(v) + "\n"); fh.flush()
    rows = [cache[k] for k in sorted(cache)]
    with open(ROOT / "results" / "latent_overflow.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)

    def group(r):
        return "human" if r["model"] == "human" else ("re-sampled draws" if "_d" in r["regime"] else "corpus (draw 1)")
    lines = ["# Latent-overflow analysis (exploratory, added after the main results)", "",
             "Target-aware inputs; CBMC --signed-overflow-check --conversion-check; failures inside the program's own code.", "",
             "| Set | Config | Programs | With overflow | With narrowing conversion | Overflow but property holds |", "|---|---|---|---|---|---|"]
    for g in ("corpus (draw 1)", "re-sampled draws", "human"):
        for c in CFGS:
            s = [r for r in rows if group(r) == g and r["config"] == c and r["status"] == "OK"]
            if not s:
                continue
            ov = [r for r in s if r["n_overflow"]]; cv = [r for r in s if r["n_conversion"]]
            lat = [r for r in s if (r["n_overflow"] or r["n_conversion"]) and not r["property_fails"]]
            lines.append(f"| {g} | {c} | {len(s)} | {len(ov)} | {len(cv)} | {len(lat)} |")
    errs = [r for r in rows if not r["status"].startswith("OK")]
    lines += ["", f"Runs that did not finish: {len(errs)}", "", "## Programs with any finding", ""]
    for r in rows:
        if r["n_overflow"] or r["n_conversion"]:
            lines.append(f"- {r['model']}/{r['regime']}/{r['spec']} {r['config']}: property {'FAILS' if r['property_fails'] else 'holds'}; "
                         f"{r['overflow_sites'] or ''} {('; ' + r['conversion_sites']) if r['conversion_sites'] else ''}")
    (ROOT / "results" / "latent_overflow.md").write_text("\n".join(lines) + "\n")
    print("\n".join(lines[:16]))


if __name__ == "__main__":
    main()
