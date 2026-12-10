"""Build Arduino Uno firmware for a batch of programs, plus 16-bit predicted outputs from the AVR simulator.

  python3 hardware/make_uno.py --batch u1 --programs gpt/zero/S01 deepseek/one/S08 ...

The Uno runs the same MATIEC C the verifier checked, compiled by avr-gcc with the Arduino IDE's flags.
Inputs are not stored on the board: read_uno.py streams them from the PC one scan at a time, the
firmware answers with the outputs. So one firmware holds many programs (flash, not vectors, is the limit).

Writes hardware/uno/<batch>/:
  hwgap_<batch>/hwgap_<batch>.ino + src/   the sketch to open in the Arduino IDE
  vectors/*.csv        identical generator and seed as the TwinCAT packages
  predicted16/*.csv    outputs of the same firmware code in simavr (ATmega328P)
  predicted/*.csv      outputs of the verifier's 32-bit model (for reference)
  manifest.json, rename_log.txt
Generated ST is never edited: each POU gets the suffix _<SID>_<model>_<regime>, MATIEC compiles that.
MATIEC's C output is included unchanged; only its file names get the program id.
"""
import argparse, json, re, shutil, subprocess
from pathlib import Path
import hwlib as H

OUT = H.ROOT / "hardware" / "uno"
MATIEC = Path("/root/matiec")
FB_MEM = 512
CFLAGS = ["-mmcu=atmega328p", "-DF_CPU=16000000UL", "-Os", "-std=gnu11", "-ffunction-sections", "-fdata-sections", "-w"]

PROG_C = """/* {pid}: generated block, renamed; MATIEC's POUS.h and POUS.c included unchanged (renamed files). */
#include "iec_std_lib.h"
#define _____time_add __time_add
#define _____time_sub __time_sub
#define _____time_mul __time_mul
#define _____time_div __time_div
#include "accessor.h"
#include "P_{pid}_POUS.h"
#include "P_{pid}_POUS_c.h"
#include <string.h>
extern unsigned char hw_fb_mem[];
_Static_assert(sizeof({FB}_data__) <= {FB_MEM}, "block larger than hw_fb_mem");
void p_{pid}_reset(void) {{ {FB}_data__ *fb = ({FB}_data__ *)hw_fb_mem; memset(fb, 0, sizeof *fb); {FB}_init__(fb, 0); }}
void p_{pid}_scan(const long *in, long *out) {{
  {FB}_data__ *fb = ({FB}_data__ *)hw_fb_mem;
{SET}
  {FB}_body__(fb);
{GET}
}}
"""

INO = r"""// hwgap_{batch}: runs {n} generated PLC programs on an Arduino Uno. Do not edit; regenerate instead.
// Protocol (115200 baud, one command per line): P <i> select program, R reset block,
// S <k> <inputs...> run one scan at time k*100 ms -> "<out0> <out1>", N number of programs.
#include "src/runner.h"
char line[72];
byte n = 0;
int cur = -1;

void handle() {{
  char *p = line;
  char cmd = *p++;
  long v[6] = {{0, 0, 0, 0, 0, 0}};
  int nv = 0;
  while (*p && nv < 6) {{
    while (*p == ' ') p++;
    if (!*p) break;
    v[nv++] = strtol(p, &p, 10);
  }}
  if (cmd == 'P') {{ cur = (int)v[0]; Serial.println(cur >= 0 && cur < hw_n_progs() ? F("OK") : F("ERR")); }}
  else if (cmd == 'R') {{ hw_reset(cur); Serial.println(F("OK")); }}
  else if (cmd == 'S') {{
    long out[2] = {{0, 0}};
    hw_set_time(v[0]);
    hw_scan(cur, v + 1, out);
    Serial.print(out[0]); Serial.print(' '); Serial.println(out[1]);
  }}
  else if (cmd == 'N') {{ Serial.println(hw_n_progs()); }}
  else Serial.println(F("ERR"));
}}

void setup() {{
  Serial.begin(115200);
  Serial.println(F("READY {batch}"));
}}

void loop() {{
  while (Serial.available()) {{
    char c = Serial.read();
    if (c == '\n') {{ line[n] = 0; handle(); n = 0; }}
    else if (c != '\r' && n < sizeof(line) - 1) line[n++] = c;
  }}
}}
"""

RUNNER_H = """#ifndef HW_RUNNER_H
#define HW_RUNNER_H
#ifdef __cplusplus
extern "C" {
#endif
int hw_n_progs(void);
void hw_set_time(long k);
void hw_reset(int i);
void hw_scan(int i, const long *in, long *out);
#ifdef __cplusplus
}
#endif
#endif
"""

SIM_MAIN = r"""/* simavr build: same program code, vectors in flash, outputs printed on the UART. */
#include <avr/io.h>
#include <avr/pgmspace.h>
#include <avr/sleep.h>
#include <avr/interrupt.h>
#include <stdio.h>
#include "runner.h"
#include "sim_vectors.h"
static int uart_putc(char c, FILE *f) { (void)f; while (!(UCSR0A & (1 << UDRE0))); UDR0 = c; return 0; }
static FILE out = FDEV_SETUP_STREAM(uart_putc, NULL, _FDEV_SETUP_WRITE);
int main(void) {
  UCSR0B = (1 << TXEN0); stdout = &out;
  long in[6], o[2];
  for (unsigned r = 0; r < VEC_ROWS; r++) {
    long seq = (long)pgm_read_word(&VEC_SEQ[r]), k = (long)pgm_read_word(&VEC_SCAN[r]);
    for (int j = 0; j < VEC_NIN; j++) in[j] = (int16_t)pgm_read_word(&VEC_IN[r * VEC_NIN + j]);
    if (k == 0) hw_reset(PROG);
    o[0] = o[1] = 0;
    hw_set_time(k);
    hw_scan(PROG, in, o);
    printf("%ld,%ld,%ld,%ld\n", seq, k, o[0], o[1]);
  }
  printf("# done\n");
  cli(); sleep_cpu();
}
"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--batch", required=True)
    ap.add_argument("--programs", nargs="+", required=True)
    a = ap.parse_args()
    d = OUT / a.batch; shutil.rmtree(d, ignore_errors=True)
    sk = d / f"hwgap_{a.batch}"; src = sk / "src"
    for sub in (src, d / "vectors", d / "predicted", d / "predicted16"):
        sub.mkdir(parents=True)
    for h in (MATIEC / "lib" / "C").glob("*.h"):
        shutil.copy(h, src / h.name)
    man, log, entries = dict(batch=a.batch, programs=[]), [], []
    work = H.ROOT / "build" / "_uno" / a.batch
    shutil.rmtree(work, ignore_errors=True)
    for idx, p in enumerate(a.programs):
        model, regime, sid = p.split("/")
        pid = H.prog_id(model, regime, sid); suffix = f"_{pid}"
        st = H.src_path(model, regime, sid).read_text(encoding="utf-8")
        names = [nm for _, nm, _, _ in H.split_pous(st)]
        for nm in names:
            log.append(f"{p}: {nm} -> {nm}{suffix}")
        wd = work / pid; wd.mkdir(parents=True)
        (wd / "prog.st").write_text(H.rename(st, names, suffix), encoding="utf-8")
        r = subprocess.run([str(MATIEC / "iec2c"), "-I", str(MATIEC / "lib"), "-T", str(wd), str(wd / "prog.st")],
                           capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f"{p}: MATIEC failed after rename: {r.stderr[:300]}")
        pous_c = (wd / "POUS.c").read_text()
        assert '#include "POUS.h"' not in pous_c
        (src / f"P_{pid}_POUS_c.h").write_text(pous_c)
        shutil.copy(wd / "POUS.h", src / f"P_{pid}_POUS.h")
        fb = (H.SPEC_META[sid]["fb"] + suffix).upper()
        ins, outs = H.io_types(sid)
        setv = "\n".join(f"  fb->{n.upper()}.value = in[{i}];" for i, (n, _) in enumerate(ins))
        getv = "\n".join(f"  out[{i}] = (long)fb->{n.upper()}.value;" for i, (n, _) in enumerate(outs))
        (src / f"prog_{pid}.c").write_text(PROG_C.format(pid=pid, FB=fb, FB_MEM=FB_MEM, SET=setv, GET=getv))
        entries.append(pid)
        seqs = H.vectors(model, regime, sid)
        vec = d / "vectors" / f"{pid}.csv"; H.write_vectors_csv(vec, sid, seqs)
        H.predict(model, regime, sid, vec, d / "predicted" / f"{pid}.csv", H.ROOT / "build" / "_drivers" / pid)
        man["programs"].append(dict(index=idx, program=p, id=pid, spec=sid, inputs=ins, outputs=outs,
                                    scans=sum(len(q) for _, q in seqs), L=H.SPECS[sid]["scans"]))
    decl = "\n".join(f"void p_{e}_reset(void); void p_{e}_scan(const long *in, long *out);" for e in entries)
    rs = "\n".join(f"    case {i}: p_{e}_reset(); break;" for i, e in enumerate(entries))
    sc = "\n".join(f"    case {i}: p_{e}_scan(in, out); break;" for i, e in enumerate(entries))
    (src / "runner.h").write_text(RUNNER_H)
    (src / "runner.c").write_text(f"""#include "iec_types_all.h"
#include "runner.h"
unsigned char hw_fb_mem[{FB_MEM}];
IEC_TIME __CURRENT_TIME;
IEC_BOOL __DEBUG;
double iec_lib_fmod(double x, double y) {{ return x - (double)(long long)(x / y) * y; }}  /* runtime-provided in Beremiz */
{decl}
int hw_n_progs(void) {{ return {len(entries)}; }}
void hw_set_time(long k) {{ __CURRENT_TIME.tv_sec = (k * 100L) / 1000L; __CURRENT_TIME.tv_nsec = ((k * 100L) % 1000L) * 1000000L; }}
void hw_reset(int i) {{
  switch (i) {{
{rs}
  }}
}}
void hw_scan(int i, const long *in, long *out) {{
  switch (i) {{
{sc}
  }}
}}
""")
    (sk / f"hwgap_{a.batch}.ino").write_text(INO.format(batch=a.batch, n=len(entries)))
    # one ELF with every program, Arduino-like flags, to check flash and RAM before you upload
    objs = []
    bdir = work / "_size"; bdir.mkdir()
    for c in sorted(src.glob("*.c")):
        o = bdir / (c.stem + ".o")
        subprocess.run(["avr-gcc", *CFLAGS, "-flto", "-c", str(c), "-o", str(o)], check=True)
        objs.append(str(o))
    stub = bdir / "stub.c"
    stub.write_text("#include \"runner.h\"\nint main(void){long i[6]={0},o[2]; for(int p=0;p<hw_n_progs();p++){hw_reset(p);hw_set_time(1);hw_scan(p,i,o);} return (int)o[0];}\n")
    subprocess.run(["avr-gcc", *CFLAGS, "-flto", "-I", str(src), "-c", str(stub), "-o", str(bdir / "stub.o")], check=True)
    elf = bdir / "all.elf"
    subprocess.run(["avr-gcc", "-mmcu=atmega328p", "-Os", "-flto", "-Wl,--gc-sections", *objs, str(bdir / "stub.o"), "-o", str(elf), "-lm"], check=True)
    size = subprocess.run(["avr-size", str(elf)], capture_output=True, text=True).stdout.split("\n")[1].split()
    text, data, bss = int(size[0]), int(size[1]), int(size[2])
    man["flash_bytes_programs"] = text + data; man["ram_bytes_programs"] = data + bss
    # 16-bit predictions: each program alone in simavr with its vectors in flash
    for e, pm in zip(entries, man["programs"]):
        rows = [r.split(",") for r in (d / "vectors" / f"{e}.csv").read_text().splitlines()[1:]]
        nin = len(pm["inputs"])
        flat = [int(v) for r in rows for v in r[3:3 + nin]]
        sd = work / f"_sim_{e}"; sd.mkdir()
        (sd / "sim_vectors.h").write_text(
            f"#define PROG 0\n#define VEC_ROWS {len(rows)}\n#define VEC_NIN {nin}\n"
            f"static const uint16_t VEC_SEQ[] PROGMEM = {{{','.join(r[0] for r in rows)}}};\n"
            f"static const uint16_t VEC_SCAN[] PROGMEM = {{{','.join(r[2] for r in rows)}}};\n"
            f"static const int16_t VEC_IN[] PROGMEM = {{{','.join(map(str, flat))}}};\n")
        (sd / "main.c").write_text(SIM_MAIN)
        (sd / "runner.c").write_text((src / "runner.c").read_text().replace(f"int hw_n_progs(void) {{ return {len(entries)}; }}", "int hw_n_progs(void) { return 1; }")
                                     .split("void hw_reset")[0] + f"void hw_reset(int i) {{ p_{e}_reset(); }}\nvoid hw_scan(int i, const long *in, long *out) {{ p_{e}_scan(in, out); }}\n")
        selftest_elf = sd / "sim.elf"
        subprocess.run(["avr-gcc", *CFLAGS, "-I", str(src), "-I", str(sd), str(sd / "main.c"), str(sd / "runner.c"),
                        str(src / f"prog_{e}.c"), "-Wl,--gc-sections", "-o", str(selftest_elf), "-lm"], check=True)
        r = subprocess.run(["simavr", "-m", "atmega328p", "-f", "16000000", str(selftest_elf)],
                           capture_output=True, text=True, timeout=1800)
        lines = [re.sub(r"\x1b\[[0-9;]*m", "", l).rstrip(".").strip() for l in (r.stdout + r.stderr).splitlines()]
        res = [l for l in lines if re.match(r"^-?\d+,-?\d+,-?\d+,-?\d+$", l)]
        if len(res) != len(rows):
            raise SystemExit(f"{e}: simavr returned {len(res)} rows, expected {len(rows)}")
        nout = len(pm["outputs"])
        with open(d / "predicted16" / f"{e}.csv", "w") as fh:
            fh.write("seq,scan," + ",".join(n for n, _ in pm["outputs"]) + "\n")
            for l in res:
                v = l.split(","); fh.write(",".join(v[:2] + v[2:2 + nout]) + "\n")
    (d / "manifest.json").write_text(json.dumps(man, indent=1))
    (d / "rename_log.txt").write_text("\n".join(log) + "\n")
    print(f"{d}: {len(entries)} programs; program code {man['flash_bytes_programs']} bytes flash, "
          f"{man['ram_bytes_programs']} bytes RAM (Uno: 32,256 flash incl. ~2 KB Arduino core, 2,048 RAM)")


if __name__ == "__main__":
    main()
