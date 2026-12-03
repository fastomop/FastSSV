"""Shared matplotlib settings for the paper's figures: a plain sans face and minimal chrome.

Fonts: Liberation Sans (metric-compatible with Helvetica/Arial), DejaVu Sans fallback; no bundled fonts.
"""

import matplotlib as mpl

mpl.use("Agg")

INK = "#222222"
MUTED = "#6B6B6B"
GRID = "#D9D9D9"
PAPER = "#FFFFFF"
LIGHT = "#BDBDBD"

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
