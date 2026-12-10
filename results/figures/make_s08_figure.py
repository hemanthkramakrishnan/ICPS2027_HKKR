"""Figure: recorded valve command of DeepSeek one-shot S08 on TwinCAT 3 vs the Arduino Uno.

  python3 results/figures/make_s08_figure.py
Reads the recorded hardware traces; writes s08_twincat_vs_uno.png (report) and _ieee.png (one IEEE column).
"""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[2]
HW = ROOT / "results" / "hw"
BLUE, ORANGE, INK, MUTED, GRID = "#2a78d6", "#eb6834", "#222222", "#555555", "#e2e2e2"


def trace(f):
    d = {}
    for r in csv.DictReader(open(f)):
        x = int(r["demand_pct"])
        if 0 <= x <= 100:
            d[x] = int(r["valve_out"])
    return sorted(d.items())


tw = next(HW.glob("twincat_pc/*/S08_deepseek_one.csv"))
tw, uno = trace(tw), trace(HW / "arduino_uno" / "uall" / "S08_deepseek_one.csv")
assert dict(tw)[93] == 3808 and dict(uno)[93] == -123

plt.rcParams.update({"font.family": "Inter", "axes.edgecolor": MUTED, "xtick.color": MUTED, "ytick.color": MUTED})
for name, size, fs, ms in (("s08_twincat_vs_uno.png", (7, 3.4), 11, 5), ("s08_twincat_vs_uno_ieee.png", (3.5, 2.4), 7.5, 2.6)):
    fig, ax = plt.subplots(figsize=size, dpi=300)
    ax.plot([x for x, _ in tw], [y for _, y in tw], color=BLUE, lw=2, label="Beckhoff TwinCAT 3 (32-bit)", zorder=2)
    ax.plot([x for x, _ in uno], [y for _, y in uno], "o", color=ORANGE, ms=ms, mec="white", mew=0.4,
            label="Arduino Uno R3 (16-bit)", zorder=3)
    ax.axhline(0, color=MUTED, lw=0.8, zorder=1)
    ax.set_xlim(0, 100); ax.set_ylim(-4300, 4400)
    ax.set_xlabel("Valve demand (%)", fontsize=fs, color=INK); ax.set_ylabel("Valve command (counts)", fontsize=fs, color=INK)
    ax.tick_params(labelsize=fs - 1)
    ax.grid(axis="y", color=GRID, lw=0.6); ax.set_axisbelow(True)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    arrow = dict(arrowstyle="-", color=MUTED, lw=0.6)
    ax.annotate("93% demand: 3,808", (93, 3808), xytext=(62, 1300), fontsize=fs - 1, color=INK, ha="left", va="center", arrowprops=arrow)
    ax.annotate("93% demand: −123", (93, -123), xytext=(88, -2600), fontsize=fs - 1, color=INK, ha="right", va="center", arrowprops=arrow)
    ax.legend(loc="upper left", fontsize=fs - 1, frameon=False)
    fig.tight_layout()
    fig.savefig(Path(__file__).parent / name)
    plt.close(fig)
print("ok")
