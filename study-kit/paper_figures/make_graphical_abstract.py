"""Graphical abstract for the JBI submission (landscape, about 13 x 5 in; Elsevier asks for at least 1328 x 531 px).

Three panels: the problem, what FastSSV does, what the two studies found. Numbers are those in the abstract.

Run next to paper_theme.py:  uv run --no-project --with matplotlib python make_graphical_abstract.py [outdir]
"""

import sys
from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

from paper_theme import INK, MUTED, PAPER

mpl.rcParams["font.family"] = ["Arial", "Liberation Sans", "DejaVu Sans"]

BLUE, ORANGE = "#2A6FBB", "#C9673F"
PANEL, RULE, CODE_BG = "#F5F6F8", "#D9D9D9", "#FFFFFF"
MONO = ["Menlo", "DejaVu Sans Mono"]


def panel(ax, x, w, title, accent):
    ax.add_patch(FancyBboxPatch((x, 0.07), w, 0.80, boxstyle="round,pad=0,rounding_size=0.012", fc=PANEL, ec="none"))
    ax.add_patch(FancyBboxPatch((x, 0.855), w, 0.015, boxstyle="square,pad=0", fc=accent, ec="none"))
    ax.text(x + 0.018, 0.795, title, fontsize=15, fontweight="bold", color=INK, va="center")


def box(ax, x, y, w, h, fc=CODE_BG, ec=RULE):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0,rounding_size=0.008", fc=fc, ec=ec, lw=1.0))


def arrow(ax, x0, x1, y):
    ax.add_patch(FancyArrowPatch((x0, y), (x1, y), arrowstyle="-|>", mutation_scale=16, lw=1.6, color=MUTED))


def main(outdir: Path) -> None:
    fig = plt.figure(figsize=(13.28, 5.31))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")
    ax.grid(False)

    ax.text(0.02, 0.945, "FastSSV: checking AI-written OMOP SQL against the data model's conventions, without a database",
            fontsize=15.5, fontweight="bold", color=INK, va="center")

    # --- 1. the problem
    x, w = 0.02, 0.295
    panel(ax, x, w, "The problem", MUTED)
    ax.text(x + 0.018, 0.715, "AI agents write the SQL behind real-world\nevidence. A query can run and still return\nthe wrong cohort.",
            fontsize=11.5, color=INK, va="top", linespacing=1.35)
    box(ax, x + 0.018, 0.275, w - 0.036, 0.235)
    ax.text(x + 0.030, 0.485, "SELECT COUNT(DISTINCT person_id)\nFROM condition_occurrence\nWHERE condition_concept_id = 201826",
            fontsize=9.6, family=MONO, color=INK, va="top", linespacing=1.5)
    ax.text(x + 0.030, 0.305, "type 2 diabetes, without its descendant concepts", fontsize=9.2, color=MUTED, va="center", style="italic")
    ax.text(x + 0.018, 0.205, "The database:", fontsize=11, color=MUTED, va="center")
    ax.text(x + 0.105, 0.205, "runs, no error", fontsize=11, fontweight="bold", color=INK, va="center")
    ax.text(x + 0.018, 0.135, "The cohort:", fontsize=11, color=MUTED, va="center")
    ax.text(x + 0.105, 0.135, "patients missing", fontsize=11, fontweight="bold", color=INK, va="center")

    # --- 2. what FastSSV does
    x, w = 0.335, 0.315
    panel(ax, x, w, "FastSSV", BLUE)
    ax.text(x + 0.018, 0.715, "Rules derived from the OMOP CDM and OHDSI\nconventions, checked on the query's syntax tree.\nDeterministic, and no patient data is touched.",
            fontsize=11.5, color=INK, va="top", linespacing=1.35)
    bw, bh, by = 0.072, 0.115, 0.395
    xs = [x + 0.018, x + 0.1215, x + 0.225]
    for bx, top, bottom in zip(xs, ("SQL", "rules", "report"), ("from the agent", "157, then 85", "rule, reason, fix")):
        box(ax, bx, by, bw, bh)
        ax.text(bx + bw / 2, by + bh * 0.64, top, fontsize=12, fontweight="bold", color=INK, ha="center", va="center")
        ax.text(bx + bw / 2, by + bh * 0.27, bottom, fontsize=8.6, color=MUTED, ha="center", va="center")
    arrow(ax, xs[0] + bw + 0.004, xs[1] - 0.004, by + bh / 2)
    arrow(ax, xs[1] + bw + 0.004, xs[2] - 0.004, by + bh / 2)
    box(ax, x + 0.018, 0.125, w - 0.036, 0.215)
    ax.text(x + 0.030, 0.298, "[warning] concept_literal_without_hierarchy", fontsize=9.0, family=MONO, color=INK, va="center")
    ax.text(x + 0.030, 0.232, "Records coded at descendant concepts\nmay be missed.", fontsize=9.8, color=INK, va="center", linespacing=1.3)
    ax.text(x + 0.030, 0.160, "Fix: expand through concept_ancestor.", fontsize=9.8, color=INK, va="center")

    # --- 3. what the studies found
    x, w = 0.67, 0.31
    panel(ax, x, w, "Two studies", ORANGE)
    rows = [
        ("95.1%", "of error findings on agent SQL confirmed\nby two raters (155 of 163)"),
        ("+6.1 → +10.5", "points of correct answers for the smallest\nmodel when FastSSV joins database feedback\n(Synthea; 157 rules, then 85)"),
        ("89.9% → 28.9%", "of agent queries flagged, after every rule\nwas audited against its source"),
    ]
    y = 0.705
    for big, small in rows:
        ax.text(x + 0.018, y, big, fontsize=19, fontweight="bold", color=INK, va="top")
        ax.text(x + 0.018, y - 0.072, small, fontsize=9.8, color=MUTED, va="top", linespacing=1.3)
        y -= 0.205
    ax.plot([x + 0.018, x + w - 0.018], [0.135, 0.135], color=RULE, lw=1.0)
    ax.text(x + 0.018, 0.105, "Rules, labelled data and annotation tool are open.", fontsize=10, color=INK, va="center")

    outdir.mkdir(parents=True, exist_ok=True)
    fig.savefig(outdir / "graphical_abstract.pdf", facecolor=PAPER)
    fig.savefig(outdir / "graphical_abstract.png", dpi=200, facecolor=PAPER)
    fig.savefig(outdir / "graphical_abstract.tiff", dpi=200, facecolor=PAPER, pil_kwargs={"compression": "tiff_lzw"})
    plt.close(fig)


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "figures")
