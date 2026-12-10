"""Load API keys from a .env file. Standard library only.

Looks for, in order: plc-hw-gap/.env, then generation/.env. Also accepts '.env.txt', because Windows
Notepad often adds .txt without showing it. Variables already set in the environment win.
Format, one per line:   OPENAI_API_KEY=sk-...     (quotes optional, # starts a comment)
"""
import os, pathlib

def load_env():
    here = pathlib.Path(__file__).resolve().parent
    for folder in (here.parent, here):
        for name in (".env", ".env.txt"):
            f = folder / name
            if f.is_file():
                for line in f.read_text(encoding="utf-8-sig").splitlines():
                    line = line.strip()
                    if not line or line.startswith("#") or "=" not in line:
                        continue
                    k, v = line.split("=", 1)
                    k = k.strip().removeprefix("export ").strip()
                    v = v.strip().strip('"').strip("'")
                    if k and v:
                        os.environ.setdefault(k, v)
                return f
    return None
