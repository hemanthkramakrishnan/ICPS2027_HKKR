"""Build a TwinCAT 3 import package for a batch of programs.

  python3 hardware/make_twincat.py --batch pilot --programs gpt/zero/S01 deepseek/one/S08

Writes hardware/twincat/<batch>/:
  POUs/*.TcPOU        renamed generated blocks (+ helpers), one runner PROGRAM per test, MAIN_<batch>
  vectors/*.csv       inputs per scan (seq, set, scan, inputs...)
  predicted/*.csv     outputs the verifier's C model gives on a 32-bit target
  manifest.json       what read_twincat.py reads back
  rename_log.txt      every rename applied to generated code (the only change made to it)
Each generated block is renamed with the suffix _<SID>_<model>_<regime>; nothing else changes.
"""
import argparse, json, shutil, uuid
from pathlib import Path
import hwlib as H

OUT = H.ROOT / "hardware" / "twincat"
PRODUCT = "3.1.4024.0"


def tcpou(name, decl, impl, kind="POU"):
    gid = uuid.uuid5(uuid.NAMESPACE_URL, f"plc-hw-gap/{name}")
    if kind == "DUT":
        return (f'<?xml version="1.0" encoding="utf-8"?>\n<TcPlcObject Version="1.1.0.1" ProductVersion="{PRODUCT}">\n'
                f'  <DUT Name="{name}" Id="{{{gid}}}">\n    <Declaration><![CDATA[{decl}]]></Declaration>\n  </DUT>\n</TcPlcObject>\n')
    return (f'<?xml version="1.0" encoding="utf-8"?>\n<TcPlcObject Version="1.1.0.1" ProductVersion="{PRODUCT}">\n'
            f'  <POU Name="{name}" Id="{{{gid}}}" SpecialFunc="None">\n'
            f'    <Declaration><![CDATA[{decl}]]></Declaration>\n'
            f'    <Implementation>\n      <ST><![CDATA[{impl}]]></ST>\n    </Implementation>\n  </POU>\n</TcPlcObject>\n')


def st_lit(v, typ):
    return ("TRUE" if v else "FALSE") if typ == "BOOL" else str(int(v))


def runner(prg, fbtype, sid, seqs):
    """One PROGRAM per test: a fresh block instance per sequence, one scan per PLC cycle."""
    ins, outs = H.io_types(sid)
    L = H.SPECS[sid]["scans"]; S = len(seqs); M = S * L
    flat = [sc for _, q in seqs for sc in q]
    decl = [f"PROGRAM {prg}", "VAR CONSTANT", f"  L : DINT := {L};   (* scans per sequence *)",
            f"  M : DINT := {M};   (* scans in total = {S} sequences x {L} *)", "END_VAR", "VAR",
            f"  fb : ARRAY[0..{S - 1}] OF {fbtype};   (* fresh instance per sequence *)",
            "  k : DINT := 0;", "  i : DINT;", "  bDone : BOOL;"]
    for n, t in ins:
        decl.append(f"  aIn_{n} : ARRAY[0..{M - 1}] OF {t} := [" + ", ".join(st_lit(sc[n], t) for sc in flat) + "];")
    for n, t in outs:
        decl.append(f"  aOut_{n} : ARRAY[0..{M - 1}] OF {t};")
    decl.append("END_VAR")
    call = ", ".join(f"{n} := aIn_{n}[k]" for n, _ in ins)
    impl = ["IF NOT bDone THEN", "  i := k / L;", f"  fb[i]({call});"]
    impl += [f"  aOut_{n}[k] := fb[i].{n};" for n, _ in outs]
    impl += ["  k := k + 1;", "  bDone := k >= M;", "END_IF"]
    return "\n".join(decl), "\n".join(impl), M


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--batch", required=True)
    ap.add_argument("--programs", nargs="+", required=True, help="model/regime/SID")
    ap.add_argument("--bench", action="store_true", help="include P_Bench (the three bench questions)")
    a = ap.parse_args()
    d = OUT / a.batch
    shutil.rmtree(d, ignore_errors=True)
    for sub in ("POUs", "vectors", "predicted"):
        (d / sub).mkdir(parents=True)
    manifest, log, prgs = dict(batch=a.batch, cycle_ms=100, programs=[]), [], []
    for p in a.programs:
        model, regime, sid = p.split("/")
        pid = H.prog_id(model, regime, sid); suffix = f"_{pid}"
        src = H.src_path(model, regime, sid).read_text(encoding="utf-8")
        pous = H.split_pous(src)
        names = [nm for _, nm, _, _ in pous]
        for kind, nm, decl, impl in pous:
            new = nm + suffix
            dk = H.rename(decl, names, suffix); ik = H.rename(impl, names, suffix)
            (d / "POUs" / f"{new}.{'TcDUT' if kind == 'TYPE' else 'TcPOU'}").write_text(
                tcpou(new, dk, ik, "DUT" if kind == "TYPE" else "POU"), encoding="utf-8")
            log.append(f"{p}: {kind} {nm} -> {new}")
        fbtype = H.SPEC_META[sid]["fb"] + suffix
        seqs = H.vectors(model, regime, sid)
        vec = d / "vectors" / f"{pid}.csv"; H.write_vectors_csv(vec, sid, seqs)
        H.predict(model, regime, sid, vec, d / "predicted" / f"{pid}.csv", H.ROOT / "build" / "_drivers" / pid)
        prg = f"P_{pid}"
        decl, impl, M = runner(prg, fbtype, sid, seqs)
        (d / "POUs" / f"{prg}.TcPOU").write_text(tcpou(prg, decl, impl), encoding="utf-8")
        ins, outs = H.io_types(sid)
        manifest["programs"].append(dict(program=p, id=pid, prg=prg, fb=fbtype, spec=sid, M=M, L=H.SPECS[sid]["scans"],
                                         inputs=ins, outputs=outs, minutes=round(M * 0.1 / 60, 1)))
        prgs.append(prg)
    # MAIN_<batch>: runs the tests one after another
    main_name = f"MAIN_{a.batch}"
    decl = "\n".join([f"PROGRAM {main_name}", "VAR", "  bBusy : BOOL;", "  bAllDone : BOOL;", "END_VAR"])
    body = ["P_Bench();   (* bench questions: cheap, runs every cycle *)", ""] if a.bench else []
    body += ["(* Runs the tests one after another. Each line stands alone: to drop a program that does not",
             "   compile, delete its line here and exclude its two POUs from the build. *)", "bBusy := FALSE;"]
    body += [f"IF NOT bBusy AND NOT {prg}.bDone THEN {prg}(); bBusy := TRUE; END_IF" for prg in prgs]
    body += ["bAllDone := NOT bBusy;"]
    (d / "POUs" / f"{main_name}.TcPOU").write_text(tcpou(main_name, decl, "\n".join(body)), encoding="utf-8")
    manifest["main"] = main_name
    manifest["bench"] = a.bench
    if a.bench:
        shutil.copy(OUT / "common" / "P_Bench.TcPOU", d / "POUs" / "P_Bench.TcPOU")
    manifest["total_minutes"] = round(sum(x["M"] for x in manifest["programs"]) * 0.1 / 60, 1)
    (d / "manifest.json").write_text(json.dumps(manifest, indent=1))
    (d / "rename_log.txt").write_text("\n".join(log) + "\n")
    print(f"{d}: {len(prgs)} programs, about {manifest['total_minutes']} min at 100 ms per scan")


if __name__ == "__main__":
    main()
