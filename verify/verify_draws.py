"""Re-sampling study (preregistration/RESAMPLING_PLAN.md): compile and verify draws 2-4, compare with draw 1.

  python3 verify/verify_draws.py      -> results/resampling_verify.csv, results/resampling_summary.md

Draw 1 = the corpus (results/compile.csv + results/verify.csv). Draws 2-4 = generated_draws/<model>/<regime>_d<N>/.
Same MATIEC build and the same CBMC runs (verify_all.run_one) as the corpus.
"""
import csv, json, os, re, subprocess, sys
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
import verify_all as V  # noqa: E402

DRAWS = ROOT / "generated_draws"
CFGS = list(V.CONFIGS)


def compile_one(meta):
    model, rdir, sid = meta.parts[-3], meta.parts[-2], meta.stem
    st = meta.with_suffix(".st")
    out = ROOT / "build" / model / rdir / sid
    out.mkdir(parents=True, exist_ok=True)
    regime, draw = re.fullmatch(r"(\w+?)_d(\d+)", rdir).groups()
    row = dict(model=model, regime=regime, draw=int(draw), spec=sid, rdir=rdir, has_code=st.exists(), compiles=False)
    if st.exists():
        p = subprocess.run([str(V.MATIEC / "iec2c"), "-I", str(V.MATIEC / "lib"), "-T", str(out), str(st)],
                           capture_output=True, text=True, timeout=120)
        row["compiles"] = p.returncode == 0 and (out / "POUS.c").exists()
    return row


def main():
    metas = sorted(DRAWS.glob("*/*_d*/S*.json"))
    if not metas:
        sys.exit("no re-sampled programs yet: generated_draws/ is empty")
    comp = [compile_one(m) for m in metas]
    jobs = [(r["model"], r["rdir"], r["spec"], c) for r in comp if r["compiles"] for c in CFGS]
    cache_f = ROOT / "results" / "resampling_cache.jsonl"      # resumable: finished CBMC runs are kept
    cache = {}
    if cache_f.exists():
        for line in cache_f.read_text().splitlines():
            v = json.loads(line); cache[(v["model"], v["regime"], v["spec"], v["config"])] = v
    todo = [j for j in jobs if j not in cache]
    print(f"{len(jobs)} CBMC runs, {len(jobs) - len(todo)} cached, {len(todo)} to run", flush=True)
    with ProcessPoolExecutor(os.cpu_count()) as ex, open(cache_f, "a") as fh:
        for v in ex.map(V.run_one, todo):
            cache[(v["model"], v["regime"], v["spec"], v["config"])] = v
            fh.write(json.dumps(v) + "\n"); fh.flush()
    ver = [cache[j] for j in jobs]
    vmap = {(v["model"], v["regime"], v["spec"], v["config"]): v for v in ver}
    rows = []
    for r in comp:
        for c in CFGS:
            v = vmap.get((r["model"], r["rdir"], r["spec"], c))
            rows.append(dict(model=r["model"], regime=r["regime"], draw=r["draw"], spec=r["spec"], config=c,
                             compiles=r["compiles"], verdict=v["verdict"] if v else "NO-CODE",
                             alt_verdict=v.get("alt_verdict", "") if v else "", witness=v.get("witness", "") if v else ""))
    # draw 1 from the corpus results
    c1 = {(r["model"], r["regime"], r["spec"]): r for r in csv.DictReader(open(ROOT / "results" / "compile.csv"))}
    v1 = {(r["model"], r["regime"], r["spec"], r["config"]): r for r in csv.DictReader(open(ROOT / "results" / "verify.csv"))}
    for (m, reg, sid), r in c1.items():
        if m not in {x["model"] for x in comp}:
            continue
        for c in CFGS:
            v = v1.get((m, reg, sid, c))
            rows.append(dict(model=m, regime=reg, draw=1, spec=sid, config=c, compiles=r["compiles"] == "True",
                             verdict=v["verdict"] if v else "NO-CODE", alt_verdict=v.get("alt_verdict", "") if v else "",
                             witness=v.get("witness", "") if v else ""))
    rows.sort(key=lambda r: (r["model"], r["spec"], r["regime"], r["config"], r["draw"]))
    with open(ROOT / "results" / "resampling_verify.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)

    # outcomes 1-3 of the plan
    cells = defaultdict(dict)
    for r in rows:
        cells[(r["model"], r["spec"], r["regime"], r["config"])][r["draw"]] = r["verdict"]
    draws_seen = sorted({r["draw"] for r in rows})
    out = ["# Re-sampling study: GPT and Claude (plan: preregistration/RESAMPLING_PLAN.md)", "",
           f"Draws present: {draws_seen}. Verdict NO-CODE = no compiling code in that draw.", "",
           "## 1. Verdict stability (cells with the same verdict in every draw present)", "",
           "| Model | " + " | ".join(CFGS) + " |", "|---|" + "---|" * len(CFGS)]
    for m in sorted({k[0] for k in cells}):
        line = []
        for c in CFGS:
            ks = [k for k in cells if k[0] == m and k[3] == c and len(cells[k]) == len(draws_seen)]
            st = sum(len(set(cells[k].values())) == 1 for k in ks)
            line.append(f"{st}/{len(ks)}")
        out.append(f"| {m} | " + " | ".join(line) + " |")
    out += ["", "## 2. Pass counts per draw (SAFE of 45)", "", "| Model | Config | " + " | ".join(f"d{d}" for d in draws_seen) + " | range |",
            "|---|---|" + "---|" * (len(draws_seen) + 1)]
    for m in sorted({k[0] for k in cells}):
        for c in CFGS:
            n = [sum(1 for r in rows if r["model"] == m and r["config"] == c and r["draw"] == d and r["verdict"] == "SAFE") for d in draws_seen]
            out.append(f"| {m} | {c} | " + " | ".join(map(str, n)) + f" | {min(n)}–{max(n)} |")
    tgt = sorted({(r["model"], r["spec"], r["regime"], r["draw"]) for r in rows if r["draw"] > 1})
    td = []
    for (m, sid, reg, d) in tgt:
        lv = cells[(m, sid, reg, "LOGIX")].get(d); uv = cells[(m, sid, reg, "UNO")].get(d)
        if {lv, uv} == {"SAFE", "UNSAFE"}:
            td.append(f"- {m} {sid} {reg} draw {d}: 32-bit {lv}, 16-bit {uv}")
    out += ["", "## 3. New target-dependent failures (to run on hardware)", ""] + (td or ["- none"])
    unstable = [f"- {k[0]} {k[1]} {k[2]} {k[3]}: " + ", ".join(f"d{d} {v}" for d, v in sorted(vs.items()))
                for k, vs in sorted(cells.items()) if len(set(vs.values())) > 1]
    out += ["", "## Cells whose verdict changed", ""] + (unstable or ["- none"])
    (ROOT / "results" / "resampling_summary.md").write_text("\n".join(out) + "\n")
    print("\n".join(out[:40]))


if __name__ == "__main__":
    main()
