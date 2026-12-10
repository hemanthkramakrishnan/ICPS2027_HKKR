# -*- coding: utf-8 -*-
# CODESYS script: loads your reference programs (reference/S01.st ... S15.st) into the open project
# as function blocks, so you can Build (F11) and see compiler messages before pushing.
# Run with a project open: Tools > Scripting > Execute Script File... > plc-hw-gap/reference/import_reference.py
# Use a separate scratch project (File > New Project > Standard project); nothing needs downloading.
# Files still holding the "(* your logic *)" placeholder are skipped. Running it again updates the POUs.
from __future__ import print_function, unicode_literals
import io, os

DEFAULT = "C:/ICPS2027_HKKR/reference"
try:
    HERE = os.path.dirname(os.path.abspath(__file__))
except NameError:
    HERE = DEFAULT
if not os.path.exists(os.path.join(HERE, "S01.st")):
    HERE = DEFAULT

proj = projects.primary
if proj is None:
    raise Exception("Open (or create) a CODESYS project first, then run this script.")
app = proj.active_application


def split(src):
    """Return (name, declaration, implementation) of the FUNCTION_BLOCK in src."""
    up = src.upper()
    start = up.find("FUNCTION_BLOCK")
    end = up.find("END_FUNCTION_BLOCK")
    if start < 0 or end < 0:
        raise Exception("no FUNCTION_BLOCK ... END_FUNCTION_BLOCK found")
    body = src[start:end]
    last_var = body.upper().rfind("END_VAR")
    if last_var < 0:
        raise Exception("no END_VAR found")
    cut = last_var + len("END_VAR")
    name = body.split()[1]
    return name, body[:cut].strip(), body[cut:].strip()


done = 0
for i in range(1, 16):
    path = os.path.join(HERE, "S%02d.st" % i)
    if not os.path.exists(path):
        continue
    src = io.open(path, encoding="utf-8").read()
    if "(* your logic *)" in src:
        continue
    try:
        name, decl, impl = split(src)
    except Exception as e:
        print("S%02d: skipped (%s)" % (i, e))
        continue
    found = app.find(name, True)
    pou = found[0] if found else app.create_pou(name, PouType.FunctionBlock)
    pou.textual_declaration.replace(decl)
    pou.textual_implementation.replace(impl)
    print("S%02d: %s loaded" % (i, name))
    done += 1
print("%d reference program(s) loaded. Now Build > Build (F11) and read the Messages window." % done)
