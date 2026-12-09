"""Shared drawing helpers for the Electrician demo-plan pictures.

Every picture is 1500 x 1000 px (3:2 landscape) with a title strip that
carries the picture code, so a printed copy can always be matched to its
demo plan. Circuits use IEC symbols (schemdraw STYLE_IEC).
"""
from contextlib import contextmanager

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.gridspec import GridSpec  # noqa: E402
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch, Rectangle  # noqa: E402
import schemdraw  # noqa: E402
import schemdraw.elements as elm  # noqa: E402

elm.style(elm.STYLE_IEC)
schemdraw.config(fontsize=17, lw=2)
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 14,
                     "axes.titlesize": 16, "axes.titleweight": "bold"})

NAVY = "#14284b"
SAFFRON = "#f28c28"
LIGHT = "#eef3fb"
PALE = "#fff4e6"
GREEN = "#2e7d32"
# Indian wiring colours: phase red, neutral black, earth green; 3-phase R Y B.
PH, NE, EA = "#c62828", "#222222", "#2e7d32"
R_, Y_, B_ = "#c62828", "#d4a000", "#1565c0"

REG = {}


def diagram(code, title):
    """Register a drawing function under its picture code."""
    def deco(fn):
        REG[code] = (title, fn)
        return fn
    return deco


def new_fig(code, title):
    fig = plt.figure(figsize=(15, 10), dpi=100)
    fig.patches.append(Rectangle((0, 0.93), 1, 0.07, transform=fig.transFigure,
                                 color=NAVY, zorder=-1))
    fig.patches.append(Rectangle((0, 0.925), 1, 0.006, transform=fig.transFigure,
                                 color=SAFFRON, zorder=-1))
    fig.text(0.015, 0.965, code, color=SAFFRON, fontsize=24, weight="bold", va="center")
    fig.text(0.115, 0.965, title, color="white", fontsize=21, va="center")
    return fig


def grid(fig, rows, cols, top=0.87, bottom=0.04, left=0.03, right=0.97, **kw):
    return GridSpec(rows, cols, figure=fig, top=top, bottom=bottom, left=left,
                    right=right, **kw)


def panel_title(ax, text):
    ax.set_title(text, color=NAVY, pad=10)


def footer(fig, text):
    fig.text(0.5, 0.018, text, ha="center", va="center", fontsize=14,
             color=NAVY, style="italic")


@contextmanager
def circuit(ax, title=None, unit=3, pad=0.6, fontsize=17):
    """Draw a schemdraw circuit inside a matplotlib axes, scaled to fit."""
    d = schemdraw.Drawing(canvas=ax, show=False)
    d.config(unit=unit, fontsize=fontsize)
    yield d
    d.draw(show=False)
    bb = d.get_bbox()
    ax.set_xlim(bb.xmin - pad, bb.xmax + pad)
    ax.set_ylim(bb.ymin - pad, bb.ymax + pad)
    ax.set_aspect("equal")
    ax.axis("off")
    if title:
        panel_title(ax, title)


def canvas_ax(ax, w=100, h=60, title=None):
    """A plain axes in drawing units (0..w, 0..h) for blocks and sketches."""
    ax.set_xlim(0, w)
    ax.set_ylim(0, h)
    ax.set_aspect("equal")
    ax.axis("off")
    if title:
        panel_title(ax, title)
    return ax


def box(ax, x, y, w, h, text="", fc=LIGHT, ec=NAVY, fs=14, lw=2, round_=True,
        color="black", weight="normal", z=2):
    style = "round,pad=0.02,rounding_size=1.2" if round_ else "square,pad=0"
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle=style, fc=fc, ec=ec, lw=lw, zorder=z))
    if text:
        ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=fs,
                color=color, weight=weight, zorder=z + 1, linespacing=1.25)
    return (x, y, w, h)


def arrow(ax, p, q, text=None, color=NAVY, lw=2.2, both=False, fs=12, off=(0, 1.2),
          style="-|>", ls="-"):
    a = FancyArrowPatch(p, q, arrowstyle=("<|-|>" if both else style), mutation_scale=18,
                        color=color, lw=lw, linestyle=ls, zorder=4,
                        shrinkA=0, shrinkB=0)
    ax.add_patch(a)
    if text:
        mx, my = (p[0] + q[0]) / 2 + off[0], (p[1] + q[1]) / 2 + off[1]
        ax.text(mx, my, text, ha="center", va="bottom", fontsize=fs, color=color, zorder=5)


def line(ax, pts, color="black", lw=2.2, ls="-", z=3):
    xs, ys = zip(*pts)
    ax.plot(xs, ys, color=color, lw=lw, ls=ls, zorder=z, solid_capstyle="round")


def dot(ax, x, y, color="black", r=0.45, z=5):
    ax.add_patch(plt.Circle((x, y), r, color=color, zorder=z))


def label(ax, x, y, text, fs=13, color="black", ha="center", va="center", **kw):
    ax.text(x, y, text, fontsize=fs, color=color, ha=ha, va=va, zorder=6, **kw)


def flow(ax, items, y=30, x0=4, x1=96, h=12, fs=13, fc=LIGHT, labels=None):
    """A left-to-right chain of blocks joined by arrows."""
    n = len(items)
    gap = 4
    w = (x1 - x0 - gap * (n - 1)) / n
    centers = []
    for i, t in enumerate(items):
        x = x0 + i * (w + gap)
        box(ax, x, y - h / 2, w, h, t, fs=fs, fc=fc if isinstance(fc, str) else fc[i])
        centers.append((x, x + w))
    for i in range(n - 1):
        arrow(ax, (centers[i][1], y), (centers[i + 1][0], y),
              text=(labels[i] if labels else None), fs=11)
    return [(a + (b - a) / 2) for a, b in centers], w


def graph(ax, title=None, xlabel="", ylabel=""):
    ax.spines[["top", "right"]].set_visible(False)
    ax.grid(True, alpha=0.3)
    ax.set_xlabel(xlabel)
    ax.set_ylabel(ylabel)
    if title:
        panel_title(ax, title)
    return ax


def table(ax, rows, col_w, header_fc=NAVY, fs=13, title=None, row_h=None):
    """Simple ruled table drawn in axes coords 0..1."""
    ax.axis("off")
    n = len(rows)
    rh = row_h or 1.0 / n
    xs = [0]
    for w in col_w:
        xs.append(xs[-1] + w)
    for i, row in enumerate(rows):
        y = 1 - (i + 1) * rh
        for j, cell in enumerate(row):
            fc = header_fc if i == 0 else ("white" if i % 2 else LIGHT)
            ax.add_patch(Rectangle((xs[j], y), col_w[j], rh, fc=fc, ec="#8899aa",
                                   lw=1, transform=ax.transAxes))
            ax.text(xs[j] + 0.012, y + rh / 2, cell, transform=ax.transAxes,
                    va="center", fontsize=fs, color=("white" if i == 0 else "black"),
                    weight=("bold" if i == 0 else "normal"))
    if title:
        panel_title(ax, title)


def save(fig, path):
    fig.savefig(path, dpi=100, facecolor="white", pil_kwargs={"quality": 92})
    plt.close(fig)


# ---- small hand-drawn symbols for canvas_ax drawings -------------------------
import numpy as np  # noqa: E402


def lamp(ax, x, y, r=2.2, on=True, z=5):
    """IEC lamp: circle with a cross. Glow when on."""
    if on:
        ax.add_patch(plt.Circle((x, y), r * 1.6, color="#ffe082", alpha=0.6, zorder=z - 1))
    ax.add_patch(plt.Circle((x, y), r, fc="white", ec="black", lw=2, zorder=z))
    k = r * 0.707
    ax.plot([x - k, x + k], [y - k, y + k], color="black", lw=2, zorder=z + 1)
    ax.plot([x - k, x + k], [y + k, y - k], color="black", lw=2, zorder=z + 1)


def meter(ax, x, y, letter, r=2.4, fc="white", z=5, fs=14):
    ax.add_patch(plt.Circle((x, y), r, fc=fc, ec="black", lw=2, zorder=z))
    ax.text(x, y, letter, ha="center", va="center", fontsize=fs, weight="bold", zorder=z + 1)


def coil(ax, p, q, turns=5, amp=1.2, color="black", lw=2, z=4):
    """Loops drawn along the segment p->q (for inductors and windings)."""
    p, q = np.array(p, float), np.array(q, float)
    v = q - p
    L = np.hypot(*v)
    u, n = v / L, np.array([-v[1], v[0]]) / L
    t = np.linspace(0, 1, 400)
    s = t * L
    bumps = np.abs(np.sin(np.pi * turns * t)) * amp
    pts = p + np.outer(s, u) + np.outer(bumps, n)
    ax.plot(pts[:, 0], pts[:, 1], color=color, lw=lw, zorder=z)


def resistor(ax, p, q, w=1.4, frac=0.5, fc="white", z=4, text=None, fs=12, toff=2.2):
    """IEC resistor box centred on p->q, with lead wires."""
    p, q = np.array(p, float), np.array(q, float)
    v = q - p
    L = np.hypot(*v)
    u, n = v / L, np.array([-v[1], v[0]]) / L
    a, b = p + u * L * (1 - frac) / 2, q - u * L * (1 - frac) / 2
    line(ax, [p, a])
    line(ax, [b, q])
    c = [a + n * w / 2, b + n * w / 2, b - n * w / 2, a - n * w / 2, a + n * w / 2]
    ax.add_patch(plt.Polygon(c[:4], closed=True, fc=fc, ec="black", lw=2, zorder=z))
    if text:
        m = (p + q) / 2 + n * toff
        ax.text(m[0], m[1], text, ha="center", va="center", fontsize=fs, zorder=6)


def capacitor(ax, p, q, gap=0.8, plate=2.4, z=4, text=None, fs=12, toff=2.4):
    p, q = np.array(p, float), np.array(q, float)
    v = q - p
    L = np.hypot(*v)
    u, n = v / L, np.array([-v[1], v[0]]) / L
    m = (p + q) / 2
    a, b = m - u * gap / 2, m + u * gap / 2
    line(ax, [p, a])
    line(ax, [b, q])
    for c in (a, b):
        line(ax, [c + n * plate / 2, c - n * plate / 2], lw=3)
    if text:
        t = m + n * toff
        ax.text(t[0], t[1], text, ha="center", va="center", fontsize=fs, zorder=6)


def switch(ax, p, q, closed=False, z=4):
    p, q = np.array(p, float), np.array(q, float)
    v = q - p
    L = np.hypot(*v)
    u, n = v / L, np.array([-v[1], v[0]]) / L
    a, b = p + u * L * 0.25, q - u * L * 0.25
    line(ax, [p, a])
    line(ax, [b, q])
    end = b if closed else b + n * (L * 0.25)
    line(ax, [a, end])
    for c in (a, b):
        ax.add_patch(plt.Circle(c, 0.35, fc="white", ec="black", lw=1.5, zorder=z + 1))


def cross(ax, x, y, s=1.6, color="#c62828", lw=4):
    ax.plot([x - s, x + s], [y - s, y + s], color=color, lw=lw, zorder=8)
    ax.plot([x - s, x + s], [y + s, y - s], color=color, lw=lw, zorder=8)
