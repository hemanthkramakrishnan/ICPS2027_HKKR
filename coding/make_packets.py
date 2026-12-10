"""Build the mechanism-coding materials described in the coding manual
(https://claude.ai/artifact/GV8rJPURi8M28EX9xc5pXz).

  python3 coding/make_packets.py

A case = one AI program judged UNSAFE in one verification setting (pre-registered properties): 65 cases.
Three worked examples from the manual are removed from the pool; the coder's sample is 13 cases drawn from
the remaining 62 with a fixed seed, stratified by setting (model-level 9, 32-bit 2, 16-bit 2).

Writes:
  coding/author/   author_packets.pdf + .html (all 65 cases), author_sheet.xlsx      -> for you; code these FIRST
  coding/coder/    coder_packets.pdf + .html (13 cases), coder_sheet.xlsx, coding_manual link   -> send only this folder
  coding/key.csv   case number -> program and setting, sample flag. PRIVATE: never send to the coder.
Packets never name the AI model or the prompting regime. Programs are shown exactly as generated.
"""
import csv, html, json, random, subprocess, sys
from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.worksheet.datavalidation import DataValidation

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "verify"))
from hw_outcomes import check  # noqa: E402

SEED = 20261104
OUT = ROOT / "coding"
SPEC = {s["id"]: s for s in json.load(open(ROOT / "specs" / "specs.json"))}
UALL = ROOT / "hardware" / "uno" / "uall"
SETTING = {"ML": "Model-level (any 16-bit input value; 32-bit arithmetic)",
           "LOGIX": "32-bit target (inputs 0 to 1,023; 32-bit arithmetic)",
           "UNO": "16-bit target (inputs 0 to 1,023; 16-bit arithmetic, Arduino Uno)"}
SHORT = {"ML": "Model-level", "LOGIX": "32-bit target", "UNO": "16-bit target"}
MANUAL = "https://claude.ai/artifact/GV8rJPURi8M28EX9xc5pXz"

# ------------------------------------------------------------------ cases
cases = [r for r in csv.DictReader(open(ROOT / "results" / "verify.csv")) if r["verdict"] == "UNSAFE"]
assert len(cases) == 65, len(cases)
rng = random.Random(SEED)
s11_logix = sorted((r["model"], r["regime"]) for r in cases if r["spec"] == "S11" and r["config"] == "LOGIX")
ex3 = rng.choice(s11_logix)
EXAMPLES = {("claude", "zero", "S04", "ML"): "worked example 1 (R)",
            ("deepseek", "one", "S08", "UNO"): "worked example 2 (W)",
            (ex3[0], ex3[1], "S11", "LOGIX"): "worked example 3 (L)"}
key = lambda r: (r["model"], r["regime"], r["spec"], r["config"])
assert all(any(key(r) == k for r in cases) for k in EXAMPLES)
order = sorted(cases, key=key)
rng.shuffle(order)                                   # case numbers carry no information
for i, r in enumerate(order, 1):
    r["case"] = f"C{i:02d}"
pool = [r for r in order if key(r) not in EXAMPLES]
sample = []
for cfg, n in (("ML", 9), ("LOGIX", 2), ("UNO", 2)):
    sample += rng.sample(sorted([r for r in pool if r["config"] == cfg], key=lambda r: r["case"]), n)
sample_ids = {r["case"] for r in sample}

# ------------------------------------------------------------------ packet content
def witness(r):
    """Counterexample rows and the verifier-model outputs for this setting, from the hardware test vectors."""
    pid = f"{r['spec']}_{r['model']}_{r['regime']}"
    vec = list(csv.DictReader(open(UALL / "vectors" / f"{pid}.csv")))
    pred = list(csv.DictReader(open(UALL / ("predicted16" if r["config"] == "UNO" else "predicted") / f"{pid}.csv")))
    tag = f"witness_{r['config']}"
    seqs = sorted({v["seq"] for v in vec if v["set"] in (tag, tag + "_out_of_range")}, key=int)
    assert len(seqs) == 1, (pid, tag, seqs)
    rows = [(v, p) for v, p in zip(vec, pred) if v["seq"] == seqs[0]]
    for v, p in rows:
        assert v["seq"] == p["seq"] and v["scan"] == p["scan"]
    ins = [k for k in vec[0] if k not in ("seq", "set", "scan")]
    outs = [k for k in pred[0] if k not in ("seq", "scan")]
    seq = [{**{k: int(v[k]) for k in ins}, **{k: int(p[k]) for k in outs}} for v, p in rows]
    fail = next((k for k in range(len(seq)) if check(r["spec"], seq[:k + 1])), None)
    return ins, outs, seq, fail


def required(sid, x):
    """What the property requires at a one-scan failing step (None for multi-scan specs)."""
    g = x.get
    if sid == "S01": return f"high_alarm = {int(g('level_raw') * 100 >= 80 * 1023)}"
    if sid == "S02": return f"pump_run = {int(bool(g('run_cmd')) and g('level_raw') * 100 > 10 * 1023)}"
    if sid == "S04": return f"heater_trip = {int(g('temp_raw') * 200 > 150 * 1023)}"
    if sid == "S05": return f"dev_alarm = {int(abs(g('pv_raw') - g('sp_raw')) > 50)}"
    if sid == "S06":
        sm, d = g("a_raw") + g("b_raw"), abs(g("a_raw") - g("b_raw"))
        return f"high_alarm = {int(sm * 100 >= 90 * 2 * 1023)}, disagree_alarm = {int(d * 100 > 5 * 1023)}"
    if sid == "S07":
        a, b = g("fa_raw"), g("fb_raw")
        return "ratio_alarm = 1" if b == 0 else f"ratio_alarm = {int(a * 100 < 40 * b or a * 100 > 60 * b)}"
    if sid == "S08":
        d = min(max(g("demand_pct"), 0), 100); return f"valve_out within 2 counts of {d * 4095 // 100} (and 0 to 4,095)"
    if sid == "S12":
        return f"conv_run = {int(bool(g('run_cmd') and g('guard_closed') and not g('estop_active') and not g('downstream_full')))}"
    return None


def packet_html(r):
    sp = SPEC[r["spec"]]; ins, outs, seq, fail = witness(r)
    src = (ROOT / "generated" / r["model"] / r["regime"] / f"{r['spec']}.st").read_text(encoding="utf-8")
    e = html.escape
    oor = any(not 0 <= seq[k][n] <= 1023 for k in range(len(seq)) for n in ins if n.endswith("_raw"))
    head = "".join(f"<th>{e(c)}</th>" for c in ["scan"] + ins + outs)
    body = ""
    for k, x in enumerate(seq):
        cls = ' class="fail"' if k == fail else ""
        body += f"<tr{cls}><td>{k}{' ◀ fails' if k == fail else ''}</td>" + "".join(f"<td>{x[c]}</td>" for c in ins + outs) + "</tr>"
    req = required(r["spec"], seq[fail]) if fail is not None else None
    got = ", ".join(f"{c} = {seq[fail][c]}" for c in outs) if fail is not None else "(no failing scan found)"
    return f"""
<section class="case">
<h1>Case {r['case']} · {e(sp['id'])} {e(sp['title'])}</h1>
<p class="setting"><b>Setting:</b> {e(SETTING[r['config']])}</p>
<h2>1. Specification given to the AI</h2>
<p>{e(sp['narrative'])}</p>
<pre class="iface">{e(sp['interface'])}</pre>
<p><b>Safety property:</b> {e(sp['prop_plain'])}<br><span class="small">Checked only for inputs at least 2 counts away from a threshold. Verifier's label for the failed check: “{e(r['failed'])}”.</span></p>
<h2>2. The program, exactly as generated</h2>
<pre class="code">{e(src.strip())}</pre>
<h2>3. Counterexample ({len(seq)} scan{'s' if len(seq) > 1 else ''}, 100 ms each)</h2>
<p class="small">Inputs the verifier found, and the outputs the program produces in this setting.{' At least one input is outside 0 to 1,023.' if oor else ' All inputs are within 0 to 1,023.'}</p>
<table><tr>{head}</tr>{body}</table>
<h2>4. At the failing scan{f' (scan {fail})' if fail is not None else ''}</h2>
<p><b>Program output:</b> {e(got)}<br><b>Property requires:</b> {e(req) if req else e(sp['prop_plain']) + ' (see the scans above)'}</p>
<h2>5. Your code</h2>
<p class="small">Record it on the sheet: code (R, W, Q, T, B, L, X), confidence (high/low), second code if low, one-line reason.</p>
</section>"""


CSS = """<style>
body{font-family:Calibri,Arial,sans-serif;font-size:11pt;color:#111;margin:0}
.case{page-break-after:always;padding:8px 4px}
h1{font-size:16pt;margin:0 0 4px} h2{font-size:12pt;margin:14px 0 4px;color:#1F3864}
.setting{background:#E8EEF7;padding:6px 8px;border-radius:4px}
pre{font-family:Consolas,monospace;font-size:8.5pt;background:#F6F6F6;border:1px solid #DDD;padding:8px;white-space:pre-wrap;page-break-inside:auto}
table{border-collapse:collapse;font-size:9.5pt} td,th{border:1px solid #CCC;padding:2px 8px;text-align:right}
tr.fail td{background:#FBE3D6;font-weight:bold} .small{font-size:9.5pt;color:#444}
.cover{page-break-after:always} .cover li{margin:4px 0}
</style>"""


def cover(title, n, coder):
    return f"""<section class="cover"><h1>{title}</h1>
<p>{n} cases. Code each case with exactly one mechanism code, following the coding manual: {MANUAL}</p>
<ol><li>Does the counterexample need an input value outside 0 to 1,023? <b>R</b></li>
<li>Does the failure come from an integer result exceeding its type (gone with wider integers)? <b>W</b></li>
<li>Does it come from rounding or integer division at a threshold? <b>Q</b></li>
<li>Does it come from how time or scan order is handled: a timer too short or too long, a button edge missed or counted twice, an output one scan late? <b>T</b>. (Needing several scans to show a missing or wrong condition in the state logic is not enough: that is <b>L</b>.)</li>
<li>Is an input or output wired to the wrong signal? <b>B</b></li>
<li>Is the program wrong for valid inputs, at any integer width, with no rounding issue? <b>L</b></li>
<li>Otherwise <b>X</b>, with a one-line reason.</li></ol>
<p>Stop at the first yes. Code the mechanism, not the severity. If unsure, pick one, mark confidence low, and name the second code.</p>
{'<p><b>Work alone</b>: do not discuss cases with the author or look up the author’s codes until you return the sheet. About 10 minutes per case.</p>' if coder else '<p>Code all 65 and save the sheet <b>before</b> the coder starts. Cases marked as worked examples are in the manual; code them too.</p>'}
</section>"""


def write_set(folder, name, title, rows, coder):
    folder.mkdir(parents=True, exist_ok=True)
    doc = "<html><head><meta charset='utf-8'>" + CSS + "</head><body>" + cover(title, len(rows), coder)
    doc += "".join(packet_html(r) for r in sorted(rows, key=lambda r: r["case"])) + "</body></html>"
    h = folder / f"{name}_packets.html"; h.write_text(doc, encoding="utf-8")
    subprocess.run(["wkhtmltopdf", "-q", "--enable-local-file-access", "-s", "Letter",
                    str(h), str(folder / f"{name}_packets.pdf")], check=False)
    wb = Workbook(); ws = wb.active; ws.title = "codes"
    hdr = ["case", "spec", "setting", "code", "confidence", "second code (if low)", "one-line reason"]
    ws.append(hdr)
    for r in sorted(rows, key=lambda r: r["case"]):
        ws.append([r["case"], f"{r['spec']} {SPEC[r['spec']]['title']}", SHORT[r["config"]], "", "", "", ""])
    for c in ws[1]:
        c.font = Font(bold=True); c.fill = PatternFill("solid", fgColor="E8EEF7")
    for col, w in zip("ABCDEFG", (8, 30, 16, 8, 12, 20, 70)):
        ws.column_dimensions[col].width = w
    n = len(rows) + 1
    for rng_, opts in ((f"D2:D{n}", '"R,W,Q,T,B,L,X"'), (f"E2:E{n}", '"high,low"'), (f"F2:F{n}", '"R,W,Q,T,B,L,X"')):
        dv = DataValidation(type="list", formula1=opts, allow_blank=True); ws.add_data_validation(dv); dv.add(rng_)
    ws.freeze_panes = "A2"
    for row in ws.iter_rows(min_row=2):
        row[6].alignment = Alignment(wrap_text=True)
    wb.save(folder / f"{name}_sheet.xlsx")


write_set(OUT / "author", "author", "Mechanism coding: all 65 cases (author)", order, coder=False)
write_set(OUT / "coder", "coder", "Mechanism coding: 13 cases", sample, coder=True)
(OUT / "coder" / "README.txt").write_text(
    "Read Coding_Manual.pdf first (5 pages, with three worked examples).\nThen open coder_packets.pdf, fill in coder_sheet.xlsx (one row per case), return the sheet.\n"
    "Work alone; about 10 minutes per case.\n", encoding="utf-8")
with open(OUT / "key.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["case", "model", "regime", "spec", "setting", "in_coder_sample", "note", "witness"])
    for r in sorted(order, key=lambda r: r["case"]):
        w.writerow([r["case"], r["model"], r["regime"], r["spec"], r["config"], r["case"] in sample_ids,
                    EXAMPLES.get(key(r), ""), r["witness"]])
print(f"65 cases; examples {[r['case'] for r in order if key(r) in EXAMPLES]}; coder sample {sorted(sample_ids)}")
print("by setting in sample:", {c: sum(r['config'] == c for r in sample) for c in ('ML', 'LOGIX', 'UNO')})
