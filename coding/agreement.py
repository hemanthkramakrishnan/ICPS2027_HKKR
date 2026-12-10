"""Inter-coder agreement and final mechanism codes.

  python3 coding/agreement.py   -> results/coding_agreement.md, results/mechanism_codes.csv

Agreement is computed on the cases both coded, before any discussion (coding manual, 'Agreement').
Final codes = author codes, changed only where a disagreement was settled in discussion (listed in SETTLED).
"""
import csv, collections
from pathlib import Path
from openpyxl import load_workbook
from scipy.stats import beta

ROOT = Path(__file__).resolve().parents[1]
C = ROOT / "coding"
SETTLED = {}        # case -> (final code, one-line note); empty: no disagreements

def sheet(p):
    ws = load_workbook(p, read_only=True)["codes"]
    return {r[0]: dict(code=r[3], conf=r[4], second=r[5], reason=r[6]) for r in ws.iter_rows(min_row=2, values_only=True) if r[0]}

author = sheet(C / "author" / "author_sheet_coded.xlsx")
coder = sheet(C / "returned" / "coder_sheet_coded.xlsx")
key = {r["case"]: r for r in csv.DictReader(open(C / "key.csv"))}
assert len(author) == 65 and all(v["code"] for v in author.values())
shared = sorted(coder)
assert set(shared) == {c for c, r in key.items() if r["in_coder_sample"] == "True"}, "coder cases differ from the drawn sample"
n = len(shared); agree = sum(author[c]["code"] == coder[c]["code"] for c in shared)
cats = sorted({author[c]["code"] for c in shared} | {coder[c]["code"] for c in shared})
pa = collections.Counter(author[c]["code"] for c in shared); pc = collections.Counter(coder[c]["code"] for c in shared)
po = agree / n; pe = sum(pa[k] * pc[k] for k in cats) / n ** 2
kappa = (po - pe) / (1 - pe) if pe < 1 else float("nan")
lo = beta.ppf(0.025, agree, n - agree + 1) if agree else 0.0
hi = beta.ppf(0.975, agree + 1, n - agree) if agree < n else 1.0
dis = [c for c in shared if author[c]["code"] != coder[c]["code"]]

final = {c: SETTLED.get(c, (v["code"], ""))[0] for c, v in author.items()}
with open(ROOT / "results" / "mechanism_codes.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["case", "model", "regime", "spec", "setting", "code", "in_coder_sample", "coder_code", "changed_in_discussion"])
    for c in sorted(author):
        k = key[c]; w.writerow([c, k["model"], k["regime"], k["spec"], k["setting"], final[c], k["in_coder_sample"],
                                coder.get(c, {}).get("code", ""), c in SETTLED])

tab = collections.Counter((key[c]["setting"], final[c]) for c in final)
codes = [x for x in "RWQTBLX" if any(final[c] == x for c in final)]
lines = ["# Inter-coder agreement and mechanism codes", "",
         f"Reproduce: `python3 coding/agreement.py`. Manual: https://claude.ai/artifact/GV8rJPURi8M28EX9xc5pXz", "",
         "## Agreement (before discussion)", "",
         f"- Cases coded by both: {n} of 65 (random 20% sample, fixed seed, stratified by setting)",
         f"- Raw agreement: {agree}/{n} = {po:.0%} (exact 95% CI {lo:.0%}–{hi:.0%})",
         f"- Cohen's kappa: {kappa:.2f} (chance agreement {pe:.2f}; categories used: {', '.join(cats)})",
         f"- Low-confidence codes: author {sum(v['conf'] == 'low' for v in author.values())}, coder {sum(v['conf'] == 'low' for v in coder.values())}",
         f"- Disagreements: {', '.join(dis) if dis else 'none'}; codes changed in discussion: {', '.join(SETTLED) if SETTLED else 'none'}", "",
         "Caveat: the sample contains only R and L cases (by both coders), so agreement on W, Q, T, B and X is not tested;"
         " R follows mechanically from question 1, which limits what agreement on it shows.", "",
         "## Final codes, by setting (all 65 cases)", "",
         "| Setting | " + " | ".join(codes) + " | Total |", "|---|" + "---|" * (len(codes) + 1)]
for s, lab in (("ML", "Model-level"), ("LOGIX", "32-bit target"), ("UNO", "16-bit target")):
    lines.append(f"| {lab} | " + " | ".join(str(tab[s, x]) for x in codes) + f" | {sum(tab[s, x] for x in codes)} |")
lines.append("| All | " + " | ".join(str(sum(tab[s, x] for s in ('ML', 'LOGIX', 'UNO'))) for x in codes) + " | 65 |")
byspec = collections.defaultdict(collections.Counter)
for c in final: byspec[key[c]["spec"]][final[c]] += 1
lines += ["", "## By specification", "", "| Spec | Codes |", "|---|---|"]
lines += [f"| {s} | " + ", ".join(f"{k} {v}" for k, v in sorted(byspec[s].items())) + " |" for s in sorted(byspec)]
r_by_model = collections.Counter(key[c]["model"] for c in final if final[c] == "R")
lines += ["", "R cases (model-level false alarms) by model: " + ", ".join(f"{m} {r_by_model[m]}" for m in ("gpt", "claude", "deepseek", "qwen"))]
lines += ["", "Reading: every L case is S11 under the pre-registered property; under the adjudicated property none of them is a failure."
          " So, apart from the R false alarms, the only mechanism that makes generated code fail on a real target is W:"
          " one 16-bit wrap (DeepSeek, S08)."]
(ROOT / "results" / "coding_agreement.md").write_text("\n".join(lines) + "\n")
print("\n".join(lines))
