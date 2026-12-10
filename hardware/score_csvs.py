"""Compare saved hardware CSVs with the 32-bit predictions (for runs read by read_in_ide.py).

  py score_csvs.py --platform codesys_p2cds
"""
import argparse, csv, json
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--platform", default="codesys_p2cds")
    ap.add_argument("--batch", nargs="+", default=["pilot", "b1", "b2", "b3", "b4"], help="e.g. --batch ref")
    a = ap.parse_args()
    tot = same = 0
    for b in a.batch:
        pkg = HERE / "codesys" / b
        man = json.load(open(pkg / "manifest.json"))
        res = ROOT / "results" / "hw" / a.platform / b
        if not res.exists():
            print(f"{b}: no results yet"); continue
        for p in man["programs"]:
            f = res / f"{p['id']}.csv"
            if not f.exists():
                print(f"  {p['id']:28s} missing"); continue
            got = list(csv.reader(open(f)))[1:]
            pred = list(csv.reader(open(pkg / "predicted" / f"{p['id']}.csv")))[1:]
            ni, no = len(p["inputs"]), len(p["outputs"])
            ok = sum(1 for g, q in zip(got, pred) if [int(float(x)) for x in g[2 + ni:2 + ni + no]] == [int(x) for x in q[2:2 + no]])
            tot += len(got); same += ok
            print(f"  {p['id']:28s} outputs = 32-bit prediction: {ok}/{len(got)}")
    print(f"all programs: {same}/{tot} scans equal to the prediction")


if __name__ == "__main__":
    main()
