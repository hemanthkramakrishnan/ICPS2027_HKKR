"""Ask each provider which models your key can use, newest first. Free: no tokens are generated.

  py list_models.py

Also a key check: it says plainly if a key is not visible to Python.
"""
import json, os, urllib.request, urllib.error
from datetime import datetime, timezone

from _env import load_env
_envf = load_env()
print(f"keys loaded from {_envf}" if _envf else "no .env file found; using environment variables only")

PROVIDERS = [
    ("OpenAI",     "OPENAI_API_KEY",    "https://api.openai.com/v1/models",                                  "bearer"),
    ("Anthropic",  "ANTHROPIC_API_KEY", "https://api.anthropic.com/v1/models?limit=100",                     "anthropic"),
    ("DeepSeek",   "DEEPSEEK_API_KEY",  "https://api.deepseek.com/models",                                   "bearer"),
    ("Qwen (DashScope)", "DASHSCOPE_API_KEY", "https://dashscope-intl.aliyuncs.com/compatible-mode/v1/models", "bearer"),
    # ("Gemini",     "GEMINI_API_KEY",    "https://generativelanguage.googleapis.com/v1beta/openai/models",    "bearer"),
]
try:
    _cfg = {m["key_env"]: m.get("base_url") for m in json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "models.json")))["models"].values()}
    PROVIDERS = [(n, e, (_cfg[e].rstrip("/") + "/models") if _cfg.get(e) and a == "bearer" and "openai.com" not in u else u, a)
                 for n, e, u, a in PROVIDERS]
except Exception:
    pass
SKIP = ("embed", "tts", "whisper", "dall-e", "image", "audio", "realtime", "moderation", "transcribe",
        "search", "vision", "babbage", "davinci", "speech", "rerank", "ocr")

for name, env, url, auth in PROVIDERS:
    key = os.environ.get(env)
    print(f"\n=== {name} ===")
    if not key:
        print(f"  key NOT visible ({env}). If you used 'set' in PowerShell, that does not work there:")
        print(f'  use  $env:{env} = "..."   (or run this from the same Command Prompt where you used set)')
        continue
    headers = {"Authorization": f"Bearer {key}"} if auth == "bearer" else {"x-api-key": key, "anthropic-version": "2023-06-01"}
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=30) as r:
            data = json.loads(r.read()).get("data", [])
    except urllib.error.HTTPError as e:
        print(f"  HTTP {e.code}: {e.read()[:200]!r}"); continue
    except Exception as e:
        print(f"  {type(e).__name__}: {e}"); continue
    rows = []
    for m in data:
        mid = m.get("id", "")
        if any(s in mid.lower() for s in SKIP):
            continue
        when = m.get("created") or m.get("created_at") or ""
        if isinstance(when, (int, float)):
            when = datetime.fromtimestamp(when, tz=timezone.utc).strftime("%Y-%m-%d")
        rows.append((str(when)[:10], mid, m.get("display_name", "")))
    rows.sort(reverse=True)
    print(f"  key OK, {len(rows)} chat models (newest first where dates are given):")
    for when, mid, disp in rows[:15]:
        print(f"    {when or '          '}  {mid}  {disp}")
