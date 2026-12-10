"""Build the CODESYS package (Raspberry Pi now; the AutomationDirect P2CDS-622 later, same package).

  python3 hardware/make_codesys.py

All 65 programs go into ONE CODESYS project, imported by a script you run inside CODESYS.
PLC_PRG.nBatch picks which batch runs (1 = pilot, 2..5 = b1..b4, 6 = ref), so the project is downloaded once.

Writes hardware/codesys/:
  hwgap_objects.json   every POU: name, kind, declaration text, implementation text
  import_hwgap.py      CODESYS script (Tools > Scripting > Execute Script File) that creates them
  <batch>/manifest.json, vectors/, predicted/   same inputs and 32-bit predictions as the TwinCAT run
  rename_log.txt       every rename applied to generated code (the only change made to it)

The runner programs are the same ST as the TwinCAT ones; the only additions are CODESYS
'symbol' pragmas so the variables can be read over OPC UA. Generated code is not changed.
"""
import csv, json, shutil
from pathlib import Path
import hwlib as H
from make_twincat import runner

TW = H.ROOT / "hardware" / "twincat"
OUT = H.ROOT / "hardware" / "codesys"
BATCHES = ["pilot", "b1", "b2", "b3", "b4", "ref"]   # nBatch = 1..6 (ref = the 16 human reference programs, RO4)
SYM_READ = "{attribute 'symbol' := 'read'}\n"
SYM_RW = "{attribute 'symbol' := 'readwrite'}\n"


def bench_pou():
    """P_Bench from the TwinCAT package, unchanged except for the symbol pragma."""
    x = (TW / "common" / "P_Bench.TcPOU").read_text(encoding="utf-8")
    decl = x.split("<Declaration><![CDATA[")[1].split("]]></Declaration>")[0]
    impl = x.split("<ST><![CDATA[")[1].split("]]></ST>")[0]
    return dict(name="P_Bench", kind="PROGRAM", decl=SYM_RW + decl, impl=impl)


def main():
    shutil.rmtree(OUT / "_objects_tmp", ignore_errors=True)
    for b in BATCHES:
        shutil.rmtree(OUT / b, ignore_errors=True)
    OUT.mkdir(exist_ok=True)
    objects, log, mains = [], [], []
    for nb, b in enumerate(BATCHES, start=1):
        tw = json.load(open(TW / b / "manifest.json"))
        d = OUT / b
        (d / "vectors").mkdir(parents=True); (d / "predicted").mkdir()
        man = dict(batch=b, nBatch=nb, cycle_ms=100, main=f"MAIN_{b}", programs=[])
        prgs = []
        for p in tw["programs"]:
            model, regime, sid = p["program"].split("/")
            pid = p["id"]; suffix = f"_{pid}"
            src = H.src_path(model, regime, sid).read_text(encoding="utf-8")
            pous = H.split_pous(src)
            names = [nm for _, nm, _, _ in pous]
            for kind, nm, decl, impl in pous:
                assert kind != "TYPE", "TYPE blocks not handled"
                objects.append(dict(name=nm + suffix, kind=kind, decl=H.rename(decl, names, suffix),
                                    impl=H.rename(impl, names, suffix)))
                log.append(f"{p['program']}: {kind} {nm} -> {nm + suffix}")
            seqs = H.vectors(model, regime, sid)
            vec = d / "vectors" / f"{pid}.csv"
            H.write_vectors_csv(vec, sid, seqs)
            if vec.read_text() != (TW / b / "vectors" / f"{pid}.csv").read_text():
                raise SystemExit(f"vectors for {pid} differ from the TwinCAT package")
            shutil.copy(TW / b / "predicted" / f"{pid}.csv", d / "predicted" / f"{pid}.csv")
            decl, impl, M = runner(p["prg"], p["fb"], sid, seqs)
            assert M == p["M"]
            objects.append(dict(name=p["prg"], kind="PROGRAM", decl=SYM_READ + decl, impl=impl))
            man["programs"].append({k: p[k] for k in ("program", "id", "prg", "fb", "spec", "M", "L", "inputs", "outputs", "minutes")})
            prgs.append(p["prg"])
        mn = f"MAIN_{b}"
        objects.append(dict(name=mn, kind="PROGRAM",
                            decl=SYM_READ + f"PROGRAM {mn}\nVAR\n  bBusy : BOOL;\n  bAllDone : BOOL;\nEND_VAR",
                            impl="\n".join(["(* Runs the tests one after another. To drop a program that does not compile,",
                                            "   delete its line here and its two POUs. *)", "bBusy := FALSE;"]
                                           + [f"IF NOT bBusy AND NOT {x}.bDone THEN {x}(); bBusy := TRUE; END_IF" for x in prgs]
                                           + ["bAllDone := NOT bBusy;"])))
        mains.append((nb, mn))
        man["total_minutes"] = round(sum(x["M"] for x in man["programs"]) * 0.1 / 60, 1)
        (d / "manifest.json").write_text(json.dumps(man, indent=1))
    objects.append(bench_pou())
    plc_decl = (SYM_RW + "PROGRAM PLC_PRG\nVAR\n  nBatch : INT := 0;   (* 0 = idle, 1 = pilot, 2 = b1, 3 = b2, 4 = b3, 5 = b4, 6 = ref *)\nEND_VAR")
    plc_impl = "\n".join(["P_Bench();   (* bench questions: cheap, every cycle *)", "CASE nBatch OF"]
                         + [f"  {nb}: {mn}();" for nb, mn in mains] + ["END_CASE"])
    objects.append(dict(name="PLC_PRG", kind="PROGRAM", decl=plc_decl, impl=plc_impl))
    (OUT / "hwgap_objects.json").write_text(json.dumps(objects, indent=1), encoding="utf-8")
    (OUT / "rename_log.txt").write_text("\n".join(log) + "\n")
    n_fb = sum(o["kind"] != "PROGRAM" for o in objects)
    print(f"{OUT}: {len(objects)} objects ({n_fb} generated blocks), batches "
          + ", ".join(f"{b}={json.load(open(OUT / b / 'manifest.json'))['total_minutes']} min" for b in BATCHES))



SCRIPT_HEAD = r'''# -*- coding: utf-8 -*-
# CODESYS script: creates/updates every POU of the plc-hw-gap test package in the open project.
# Run with the project open: Tools > Scripting > Execute Script File... > this file.
# Generated by hardware/make_codesys.py. Do not edit; re-run make_codesys.py instead.
from __future__ import print_function, unicode_literals

'''

SCRIPT_BODY = r'''
proj = projects.primary
if proj is None:
    raise Exception("Open (or create) the CODESYS project first, then run this script.")
app = proj.active_application
KINDS = {"PROGRAM": PouType.Program, "FUNCTION_BLOCK": PouType.FunctionBlock, "FUNCTION": PouType.Function}
made, updated = 0, 0
for o in OBJECTS:
    found = app.find(o["name"], True)
    if found:
        obj = found[0]; updated += 1
    else:
        if o["kind"] == "FUNCTION":
            obj = app.create_pou(o["name"], KINDS[o["kind"]], None, "INT")
        else:
            obj = app.create_pou(o["name"], KINDS[o["kind"]])
        made += 1
    obj.textual_declaration.replace(o["decl"])
    obj.textual_implementation.replace(o["impl"])
print("plc-hw-gap: %d POUs created, %d updated." % (made, updated))

# MainTask at 100 ms (the vectors assume one scan per 100 ms)
try:
    task = proj.find("MainTask", True)[0]
    task.interval = "100"
    task.interval_unit = "ms"
    print("MainTask interval set to 100 ms.")
except Exception as e:
    print("Could not set the task interval by script (%s). Set MainTask to Cyclic, t#100ms by hand." % e)

# Symbol configuration with OPC UA support (needed by read_codesys.py)
if app.find("Symbol Configuration", True):
    print("Symbol Configuration already present.")
else:
    try:
        app.create_symbol_config(False, True)
        print("Symbol Configuration added with OPC UA support.")
    except Exception as e:
        print("Could not add the Symbol Configuration by script (%s). Add it by hand (see RUN_SHEET.md step 6)." % e)
print("Done. Now: Build > Build (F11).")
'''


def write_script():
    objs = json.load(open(OUT / "hwgap_objects.json", encoding="utf-8"))
    lines = ["OBJECTS = ["]
    for o in objs:
        lines.append("    {" + ", ".join(f"{json.dumps(k)}: {json.dumps(o[k], ensure_ascii=True)}" for k in ("name", "kind", "decl", "impl")) + "},")
    lines.append("]")
    (OUT / "import_hwgap.py").write_text(SCRIPT_HEAD + "\n".join(lines) + "\n" + SCRIPT_BODY, encoding="utf-8")


if __name__ == "__main__":
    main()
    write_script()
