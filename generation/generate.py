"""Generate the study corpus: 15 specs x N models x 3 prompting regimes.

Standard library only (no pip installs). Works on Windows, macOS, Linux.

  python generate.py --dry-run              # writes every prompt to generated/_prompts/, calls nothing
  python generate.py --models gpt           # one model, all specs, all regimes
  python generate.py                        # everything in models.json
  python generate.py --models gpt --specs S01 --regimes zero   # a single call, for testing
  python generate.py --models gpt claude --draw 2   # re-sampling: an extra independent draw (see preregistration/RESAMPLING_PLAN.md)

Keys come from environment variables named in models.json, e.g. (PowerShell)
  $env:OPENAI_API_KEY = "sk-..."

Pre-registered rules (do not change after the first real run):
  * One fresh request per (spec, model, regime). No conversation history, no retries for
    quality. A retry happens ONLY on a transport error (timeout, 429, 5xx), max 3 attempts.
  * temperature and max_tokens from models.json; n = 1.
  * Identical system prompt for every model.
  * The raw response is saved untouched. The extracted .st file is what gets verified;
    it is never edited by hand. Extraction failures are data, not errors.
  * Runs are resumable: an existing output is skipped, so a crash never causes a re-roll.
  * --draw N (N >= 2, added 2026-11-25 for the re-sampling study) changes nothing about the request:
    same prompt, model, settings. It only writes to generated_draws/<model>/<regime>_d<N>/ so the
    original corpus (draw 1, generated/) and its results are never touched.
"""
import argparse, json, math, pathlib, re, sys, time, urllib.request, urllib.error
from collections import Counter
from datetime import datetime, timezone

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
SPECS = ROOT / "specs" / "specs.json"
OUT = ROOT / "generated"
RAG_DIR = HERE / "rag_corpus"

SYSTEM = "You are an experienced PLC programmer. Answer with IEC 61131-3 Structured Text code."

# One-shot exemplar. Deliberately BOOL/TIME only, so it shows syntax and structure without
# priming any choice between INT and DINT (that choice is a measured variable).
EXEMPLAR = """Example task: A motor starts when start_pb is pressed and keeps running until stop_pb is pressed. After stopping, the cooling fan keeps running for 10 seconds.

Example answer:
```
FUNCTION_BLOCK MotorWithFanRunOn
VAR_INPUT
  start_pb : BOOL;
  stop_pb  : BOOL;
END_VAR
VAR_OUTPUT
  motor_run : BOOL;
  fan_run   : BOOL;
END_VAR
VAR
  runOn : TOF;
END_VAR
  motor_run := (start_pb OR motor_run) AND NOT stop_pb;
  runOn(IN := motor_run, PT := T#10s);
  fan_run := runOn.Q;
END_FUNCTION_BLOCK
```
"""

FORMAT_RULE = "\n\nReturn only the complete FUNCTION_BLOCK in a single ```iecst code block."

# ---------------------------------------------------------------- retrieval (regime 3)
def _tokens(text):
    return re.findall(r"[a-z]{3,}", text.lower())

def load_rag():
    """Split every file in rag_corpus/ into POUs and build a tiny TF-IDF index."""
    docs = []
    if RAG_DIR.exists():
        for f in sorted(RAG_DIR.rglob("*")):
            if f.suffix.lower() in {".st", ".txt", ".exp", ".scl"} and f.is_file():
                text = f.read_text(errors="ignore")
                # POUs start and end at the beginning of a line; anchoring avoids matching the word
                # "function" inside comments (OSCAT export: 539 matches unanchored, 535 real POUs).
                for m in re.finditer(r"^(FUNCTION_BLOCK|FUNCTION|PROGRAM)\s+\w+.*?^END_(FUNCTION_BLOCK|FUNCTION|PROGRAM)\b", text, re.S | re.M):
                    pou = re.sub(r"\(\*\s*@.*?\*\)\n?", "", m.group(0), flags=re.S)        # CODESYS export pragmas
                    pou = re.sub(r"\(\*\s*revision history.*?\*\)\s*", "", pou, flags=re.S | re.I)  # change logs
                    docs.append((f.name, re.sub(r"\n{3,}", "\n\n", pou)))
    if not docs:
        return None
    df = Counter(t for _, d in docs for t in set(_tokens(d)))
    n = len(docs)
    idf = {t: math.log(n / c) + 1 for t, c in df.items()}
    def vec(text):
        tf = Counter(_tokens(text))
        v = {t: c * idf.get(t, 0) for t, c in tf.items()}
        norm = math.sqrt(sum(x * x for x in v.values())) or 1
        return {t: x / norm for t, x in v.items()}
    index = [(name, d, vec(d)) for name, d in docs]
    def search(query, k=2):
        q = vec(query)
        scored = sorted(index, key=lambda e: -sum(q.get(t, 0) * w for t, w in e[2].items()))
        return scored[:k]
    return search

def build_prompt(spec, regime, rag):
    base = spec["prompt"] + FORMAT_RULE
    if regime == "zero":
        return base, []
    if regime == "one":
        return EXEMPLAR + "\nNow the real task:\n\n" + base, []
    hits = rag(spec["narrative"])
    refs = "\n\n".join(f"Reference ({name}):\n```\n{code[:2500]}\n```" for name, code, _ in hits)
    return ("Here are reference function blocks from an IEC 61131-3 library that may help:\n\n"
            + refs + "\n\nNow the task:\n\n" + base), [name for name, _, _ in hits]

# ---------------------------------------------------------------- providers
def _post(url, headers, body, timeout=900):   # reasoning models can think for several minutes before replying
    req = urllib.request.Request(url, data=json.dumps(body).encode(), headers={**headers, "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())

def call(cfg, prompt, temperature, max_tokens, key):
    p = cfg["provider"]
    if p == "mock":                      # used only to test the harness, never in the study
        return {"text": "```iecst\nFUNCTION_BLOCK Mock\nEND_FUNCTION_BLOCK\n```", "model_reported": "mock", "usage": {}}
    if p == "openai":
        base = cfg.get("base_url", "https://api.openai.com/v1").rstrip("/")
        if "{" in base:
            raise ValueError(f"base_url still has a placeholder: {base}  (edit models.json)")
        body = {"model": cfg["model"], "temperature": temperature, "max_tokens": max_tokens,
                "messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": prompt}],
                **cfg.get("extra_body", {})}
        adjustments = []
        for _ in range(3):
            try:
                r = _post(f"{base}/chat/completions", {"Authorization": f"Bearer {key}"}, body); break
            except urllib.error.HTTPError as e:
                if e.code != 400:
                    raise
                msg = e.read().decode(errors="ignore")
                if "max_tokens" in msg and "max_tokens" in body:
                    body["max_completion_tokens"] = body.pop("max_tokens"); adjustments.append("max_tokens->max_completion_tokens")
                elif "temperature" in msg and "temperature" in body:
                    body.pop("temperature"); adjustments.append("temperature omitted (rejected by provider)")
                else:
                    raise urllib.error.HTTPError(e.url, 400, msg[:300], e.headers, None)
        else:
            raise RuntimeError("provider kept rejecting parameters")
        return {"text": r["choices"][0]["message"]["content"], "model_reported": r.get("model"),
                "served_by": r.get("provider"),   # OpenRouter reports which host actually served it
                "param_adjustments": adjustments,
                "usage": r.get("usage", {}), "finish_reason": r["choices"][0].get("finish_reason"), "raw": r}
    if p == "anthropic":
        body = {"model": cfg["model"], "temperature": temperature, "max_tokens": max_tokens,
                "system": SYSTEM, "messages": [{"role": "user", "content": prompt}]}
        adjustments = []
        try:
            r = _post("https://api.anthropic.com/v1/messages", {"x-api-key": key, "anthropic-version": "2023-06-01"}, body)
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors="ignore")
            if e.code == 400 and "temperature" in msg:
                body.pop("temperature"); adjustments.append("temperature omitted (rejected by provider)")
                r = _post("https://api.anthropic.com/v1/messages", {"x-api-key": key, "anthropic-version": "2023-06-01"}, body)
            else:
                raise urllib.error.HTTPError(e.url, e.code, msg[:300], e.headers, None)
        text = "".join(b.get("text", "") for b in r.get("content", []) if b.get("type") == "text")
        return {"text": text, "model_reported": r.get("model"), "usage": r.get("usage", {}), "param_adjustments": adjustments,
                "finish_reason": r.get("stop_reason"), "raw": r}
    raise ValueError(f"unknown provider {p}")

def extract(text):
    blocks = re.findall(r"```[a-zA-Z0-9_-]*\s*\n(.*?)```", text, re.S)
    for b in blocks:
        if re.search(r"FUNCTION_BLOCK", b, re.I):
            return b.strip() + "\n", "code_block"
    m = re.search(r"FUNCTION_BLOCK.*?END_FUNCTION_BLOCK", text, re.S | re.I)
    if m:
        return m.group(0).strip() + "\n", "bare_text"
    return None, "no_function_block"

# ---------------------------------------------------------------- main
from _env import load_env

def main():
    envf = load_env()
    print(f"keys loaded from {envf}" if envf else "no .env file found; using environment variables only")
    ap = argparse.ArgumentParser()
    ap.add_argument("--models", nargs="*"); ap.add_argument("--specs", nargs="*")
    ap.add_argument("--regimes", nargs="*", default=["zero", "one", "rag"])
    ap.add_argument("--dry-run", action="store_true"); ap.add_argument("--config", default=str(HERE / "models.json"))
    ap.add_argument("--draw", type=int, default=1, help="re-sampling draw number; 1 = the original corpus")
    a = ap.parse_args()
    if a.draw < 1:
        sys.exit("--draw must be 1 or more")
    out_root = OUT if a.draw == 1 else ROOT / "generated_draws"

    conf = json.loads(pathlib.Path(a.config).read_text())
    specs = [s for s in json.loads(SPECS.read_text()) if not a.specs or s["id"] in a.specs]
    models = {k: v for k, v in conf["models"].items() if not a.models or k in a.models}
    rag = load_rag()
    if "rag" in a.regimes and rag is None:
        print("NOTE: generation/rag_corpus/ is empty, so the 'rag' regime is skipped. See README.")
        a.regimes = [r for r in a.regimes if r != "rag"]

    log = out_root / "run_log.jsonl"; out_root.mkdir(exist_ok=True)
    if a.dry_run:
        d = OUT / "_prompts"; d.mkdir(parents=True, exist_ok=True)
        for s in specs:
            for reg in a.regimes:
                prompt, refs = build_prompt(s, reg, rag)
                (d / f"{s['id']}_{reg}.txt").write_text(f"[SYSTEM]\n{SYSTEM}\n\n[USER]\n{prompt}\n", encoding="utf-8")
        print(f"dry run: wrote {len(specs) * len(a.regimes)} prompts to {d}")
        return

    done = skipped = failed = 0
    for mname, cfg in models.items():
        key = None
        if cfg["provider"] != "mock":
            import os
            key = os.environ.get(cfg["key_env"])
            if not key:
                print(f"SKIP {mname}: environment variable {cfg['key_env']} is not set"); continue
        for s in specs:
            for reg in a.regimes:
                d = out_root / mname / (reg if a.draw == 1 else f"{reg}_d{a.draw}"); d.mkdir(parents=True, exist_ok=True)
                st, meta_p = d / f"{s['id']}.st", d / f"{s['id']}.json"
                if meta_p.exists():
                    skipped += 1; continue
                prompt, refs = build_prompt(s, reg, rag)
                err, res, t0, attempts = None, None, time.time(), []
                for attempt in range(3):
                    ta = time.time()
                    try:
                        res = call(cfg, prompt, conf["temperature"], conf["max_tokens"], key); err = None
                        attempts.append({"ok": True, "s": round(time.time() - ta, 2)}); break
                    except urllib.error.HTTPError as e:
                        err = f"HTTP {e.code}: {e.read()[:300]!r}"
                        attempts.append({"ok": False, "s": round(time.time() - ta, 2), "error": err})
                        if e.code not in (408, 429, 500, 502, 503, 504): break
                    except Exception as e:
                        err = f"{type(e).__name__}: {e}"
                        attempts.append({"ok": False, "s": round(time.time() - ta, 2), "error": err})
                    time.sleep(5 * (attempt + 1))
                meta = {"spec": s["id"], "model_key": mname, "model_requested": cfg["model"], "regime": reg, "draw": a.draw,
                        "rag_refs": refs, "temperature": conf["temperature"], "system": SYSTEM, "prompt": prompt,
                        "utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
                        "latency_s": round(time.time() - t0, 2), "attempts": attempts}
                if err:
                    meta.update(status="api_error", error=err); failed += 1
                    print(f"  ERROR {mname}/{reg}/{s['id']}: {err}")
                    log.open("a").write(json.dumps(meta) + "\n")
                    continue        # no .json written, so a later run retries this transport failure
                code, how = extract(res["text"])
                meta.update(status="ok", extraction=how, model_reported=res.get("model_reported"), served_by=res.get("served_by"),
                            param_adjustments=res.get("param_adjustments", []),
                            usage=res.get("usage"), finish_reason=res.get("finish_reason"), response_text=res["text"])
                if code: st.write_text(code, encoding="utf-8")
                meta_p.write_text(json.dumps({**meta, "raw": res.get("raw")}, indent=2), encoding="utf-8")
                log.open("a").write(json.dumps({k: v for k, v in meta.items() if k not in ("prompt", "response_text")}) + "\n")
                done += 1
                print(f"  ok {mname}/{reg}/{s['id']}{'' if a.draw == 1 else f' draw {a.draw}'}  ({how}, {meta['latency_s']}s)")
    print(f"\ngenerated {done}, already present {skipped}, transport errors {failed}")

if __name__ == "__main__":
    main()
