"""Study 2 forest plot with both rule-set versions (JBI Fig. 2).

Per model and endpoint: A3 - A1 and A2 - A1 for the 157-rule version and the 85-rule revision. Values are percentage points with 95% cluster-bootstrap CIs, copied from
studies/study2/RESULTS.md (157 rules) and studies/study2/results_r4/ANALYSIS.md (85 rules).

Run next to paper_theme.py:  uv run --no-project --with matplotlib python make_forest_two_versions.py [outdir]
"""

import sys
from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

from paper_theme import INK, MUTED, PAPER

mpl.rcParams["font.family"] = ["Arial", "Liberation Sans", "DejaVu Sans"]

# Checked with the dataviz palette validator (light surface): lightness, chroma, CVD and contrast all pass.
STUDIED, REVISED = "#2A6FBB", "#C9673F"

RUNS = [
    "Qwen3.5 9B · MIMIC-IV",
    "gpt-oss 20B · MIMIC-IV",
    "Qwen3.8 27B · MIMIC-IV",
    "Qwen3.5 9B · Synthea",
    "gpt-oss 20B · Synthea",
    "Qwen3.8 27B · Synthea",
    "GPT-4.1 · Synthea",
]

# (estimate, low, high) per run, in RUNS order.
BLOCKS = [
    (
        "FastSSV added to database feedback (A3 − A1)",
        [(5.6, 1.7, 9.8), (0.4, 0.0, 1.2), (0.0, 0.0, 0.0), (6.1, 0.4, 12.3), (-0.6, -1.6, 0.4), (0.7, -0.9, 3.0), (4.2, -1.0, 11.5)],
        [(25.3, 12.8, 36.9), (2.8, -0.5, 7.3), (1.8, 0.0, 5.9), (10.5, 1.8, 21.3), (2.2, 0.4, 4.4), (2.2, -0.2, 4.9), (3.3, -0.9, 10.2)],
    ),
    (
        "FastSSV in place of database feedback (A2 − A1)",
        [(2.5, -2.0, 6.5), (-1.8, -4.6, 0.3), (-1.4, -3.6, 0.0), (0.4, -4.1, 4.4), (-3.7, -5.9, -1.6), (-0.2, -1.5, 1.8), (1.3, -4.5, 9.0)],
        [(24.2, 11.5, 36.7), (1.1, -2.1, 4.8), (1.1, -0.9, 4.2), (9.9, 0.6, 20.1), (-4.0, -8.4, -0.2), (1.3, -0.3, 3.3), (0.4, -5.0, 7.8)],
    ),
]

OFFSET = 0.19  # the two versions of a run sit just above and below its row centre


def draw(ax, y, est, lo, hi, colour, marker):
    excludes_zero = lo > 0 or hi < 0
    ax.plot([lo, hi], [y, y], color=colour, lw=2.0, solid_capstyle="round", zorder=2)
    ax.scatter(
        est,
        y,
        s=62 if marker == "o" else 58,
        marker=marker,
        facecolor=colour if excludes_zero else PAPER,
        edgecolor=colour,
        lw=1.6,
        zorder=3,
    )


def signed(v):
    return "0.0" if v == 0 else f"{v:+.1f}".replace("-", "−")


def cell(est, lo, hi):
    return f"{signed(est)} [{signed(lo)}, {signed(hi)}]"


def main(outdir: Path) -> None:
    fig, ax = plt.subplots(figsize=(7.4, 6.6))
    fig.subplots_adjust(left=0.235, right=0.60, top=0.90, bottom=0.13)
    row_h = 1.0
    y = 0.0
    col_studied, col_revised = 1.04, 1.56  # axes-fraction x of the two numeric columns
    trans = ax.get_yaxis_transform()
    header_y = None
    for title, studied, revised in BLOCKS:
        y -= row_h
        if header_y is None:
            header_y = y
        ax.text(-0.02, y, title, transform=trans, ha="right", va="center", fontsize=10.5, fontweight="bold", color=INK)
        for run, s, r in zip(RUNS, studied, revised):
            y -= row_h
            ax.text(-0.02, y, run, transform=trans, ha="right", va="center", fontsize=10.5, color=INK)
            draw(ax, y + OFFSET, *s, STUDIED, "o")
            draw(ax, y - OFFSET, *r, REVISED, "D")
            for x, vals in ((col_studied, s), (col_revised, r)):
                bold = vals[1] > 0 or vals[2] < 0
                ax.text(x, y, cell(*vals), transform=trans, ha="left", va="center", fontsize=9.6,
                        fontweight="bold" if bold else "normal", color=INK)
        y -= 0.6
    for x, name in ((col_studied, "157 rules"), (col_revised, "85 rules")):
        ax.text(x, header_y, name, transform=trans, ha="left", va="center", fontsize=10.5, fontweight="bold", color=INK)
    ax.axvline(0, color=INK, lw=1.2, zorder=1)
    ax.set_xlim(-10, 40)
    ax.set_ylim(y + 0.2, -0.3)
    ax.set_yticks([])
    ax.set_xticks([-10, 0, 10, 20, 30, 40])
    ax.set_xticklabels(["−10", "0", "+10", "+20", "+30", "+40"], fontsize=10.5)
    ax.grid(axis="y", visible=False)
    ax.grid(axis="x", visible=True)
    ax.spines["bottom"].set_visible(False)
    ax.set_xlabel("risk difference, percentage points (95% cluster-bootstrap CI)", fontsize=10, color=MUTED, labelpad=8)
    handles = [
        Line2D([], [], color=STUDIED, marker="o", markersize=7, markerfacecolor=STUDIED, lw=2, label="157 rules"),
        Line2D([], [], color=REVISED, marker="D", markersize=6.5, markerfacecolor=REVISED, lw=2, label="85 rules (after the rule audit)"),
        Line2D([], [], color=MUTED, marker="o", markersize=7, markerfacecolor=PAPER, lw=0, label="hollow marker: CI includes zero"),
    ]
    fig.legend(handles=handles, loc="upper center", bbox_to_anchor=(0.5, 0.985), ncol=3, frameon=False, fontsize=9.6,
               handlelength=1.8, columnspacing=1.6)
    outdir.mkdir(parents=True, exist_ok=True)
    for ext in ("pdf", "png"):
        fig.savefig(outdir / f"fig_study2_forest.{ext}", bbox_inches="tight", pad_inches=0.06, dpi=200)
    plt.close(fig)


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "figures")
