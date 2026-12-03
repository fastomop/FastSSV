"""Paper chart theme for matplotlib: a plain sans face, a print-safe two-hue palette, minimal chrome.

Drop-in replacement for poster_theme (same names): `from paper_theme import *`.
Fonts: Liberation Sans (metric-compatible with Helvetica/Arial), DejaVu Sans fallback; no bundled fonts.
"""

from pathlib import Path
import matplotlib as mpl

mpl.use("Agg")
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
OUT = HERE / "figures"

# --- palette: the poster hues, adjusted so the pair also separates in greyscale ---
SALMON = "#C9673F"      # deeper than the poster salmon; L* ~ 55
NAVY = "#1F3A5F"
TEAL = "#0E7C6B"        # darker teal; L* ~ 45, so it prints darker than the salmon
TEAL_LIGHT = "#7FC9B3"
ERR = "#A8231A"
WARN = "#D98B6E"
INK = "#222222"
MUTED = "#6B6B6B"
GRID = "#D9D9D9"
PAPER = "#FFFFFF"
LIGHT = "#BDBDBD"
BAND = "#EFEFEF"
TINT = "#F7E6DE"
SLATE = "#3F5F7F"     # neutral ramp hue for magnitude-only shading (no judgement)

mpl.rcParams.update(
    {
        "font.family": ["Liberation Sans", "DejaVu Sans"],
        "font.weight": "normal",
        "font.size": 13,
        "axes.titlesize": 15,
        "axes.titleweight": "bold",
        "axes.titlecolor": INK,
        "axes.titlepad": 12,
        "axes.labelsize": 13,
        "axes.labelcolor": MUTED,
        "xtick.labelsize": 13,
        "ytick.labelsize": 13,
        "xtick.color": INK,
        "ytick.color": INK,
        "xtick.major.size": 3,
        "ytick.major.size": 0,
        "xtick.major.pad": 5,
        "ytick.major.pad": 6,
        "axes.edgecolor": LIGHT,
        "axes.linewidth": 0.8,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.spines.left": False,
        "axes.grid": True,
        "axes.grid.axis": "y",
        "grid.color": GRID,
        "grid.linewidth": 0.6,
        "axes.axisbelow": True,
        "legend.frameon": False,
        "legend.fontsize": 13,
        "legend.handlelength": 1.0,
        "legend.handleheight": 1.0,
        "legend.borderaxespad": 0.0,
        "figure.facecolor": PAPER,
        "axes.facecolor": PAPER,
        "savefig.facecolor": PAPER,
        "savefig.dpi": 300,
        "savefig.bbox": "tight",
        "savefig.pad_inches": 0.06,
        "pdf.fonttype": 42,
        "text.color": INK,
        "font.monospace": ["DejaVu Sans Mono", "Liberation Mono"],
    }
)


def new_fig(w=10, h=5.6):
    return plt.subplots(figsize=(w, h))


def pct_axis(ax, top=100, step=20):
    ax.set_ylim(0, top * 1.12)
    ax.set_yticks(range(0, top + 1, step))
    ax.set_yticklabels([f"{v}%" for v in range(0, top + 1, step)])


def label_bars(ax, bars, fmt="{:.0f}%", size=13, color=INK, pad=3):
    for b in bars:
        h = b.get_height()
        ax.annotate(
            fmt.format(h),
            (b.get_x() + b.get_width() / 2, h),
            xytext=(0, pad),
            textcoords="offset points",
            ha="center",
            va="bottom",
            fontsize=size,
            color=color,
            fontweight="bold",
        )


def legend_below(ax, ncol=3, y=-0.16):
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, y), ncol=ncol, handletextpad=0.5, columnspacing=2.0)


def save(fig, name, outdir=OUT, transparent=False):
    outdir.mkdir(exist_ok=True)
    for ext in ("png", "pdf", "svg"):
        fig.savefig(outdir / f"{name}.{ext}", transparent=transparent, bbox_inches="tight", pad_inches=0.06)
    plt.close(fig)
    return outdir / f"{name}.png"
