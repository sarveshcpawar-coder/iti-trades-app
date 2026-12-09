"""Control-circuit and 3-phase power-circuit symbols (IEC style, drawn on canvas axes).

Control circuits are drawn as horizontal rungs between a phase rail (left) and a
neutral rail (right). Power circuits are drawn as three vertical lines L1 L2 L3.
"""
import numpy as np
import matplotlib.pyplot as plt

from common import NAVY, PH, NE, R_, Y_, B_, LIGHT, line, dot, box

W = 9  # width of one control element


def _term(ax, x, y, r=0.35):
    ax.add_patch(plt.Circle((x, y), r, fc="white", ec="black", lw=1.4, zorder=6))


def no(ax, x, y, text="", w=W, pb=False, timer=None, closed=False):
    """Normally-open contact from x to x+w at height y."""
    a, b = x + w * 0.3, x + w * 0.7
    line(ax, [(x, y), (a, y)])
    line(ax, [(b, y), (x + w, y)])
    end = (b, y) if closed else (b - 0.2, y + 2.0)
    line(ax, [(a, y), end], lw=2.4)
    _extras(ax, a, b, y, pb, timer, 2.0)
    if text:
        ax.text(x + w / 2, y - 1.6, text, ha="center", va="top", fontsize=10)
    return x + w


def nc(ax, x, y, text="", w=W, pb=False, timer=None):
    """Normally-closed contact."""
    a, b = x + w * 0.3, x + w * 0.7
    line(ax, [(x, y), (a, y)])
    line(ax, [(b, y), (x + w, y)])
    line(ax, [(b, y), (b, y - 1.4)], lw=2)
    line(ax, [(a, y), (b + 0.4, y - 1.4)], lw=2.4)
    _extras(ax, a, b, y, pb, timer, 1.2)
    if text:
        ax.text(x + w / 2, y - 2.2, text, ha="center", va="top", fontsize=10)
    return x + w


def _extras(ax, a, b, y, pb, timer, h):
    m = (a + b) / 2
    if pb:
        line(ax, [(m, y + h * 0.5), (m, y + h + 1.6)], lw=1.4, ls="--")
        line(ax, [(m - 1.2, y + h + 1.6), (m + 1.2, y + h + 1.6)], lw=2)
    if timer:
        from matplotlib.patches import Arc
        line(ax, [(m, y + h * 0.5), (m, y + h + 1.4)], lw=1.4, ls="--")
        ax.add_patch(Arc((m, y + h + 2.2), 2.4, 1.6, theta1=0 if timer == "on" else 180,
                         theta2=180 if timer == "on" else 360, lw=1.6))


def wire(ax, x, y, x1, color="black"):
    line(ax, [(x, y), (x1, y)], color=color)
    return x1


def coil(ax, x, y, text, w=W, kind=""):
    """Coil: IEC rectangle. kind='T' marks a timer coil."""
    line(ax, [(x, y), (x + w * 0.2, y)])
    box(ax, x + w * 0.2, y - 1.8, w * 0.6, 3.6, text, fc="#fff8e1" if kind == "T" else "white",
        fs=11, round_=False, weight="bold", z=6)
    line(ax, [(x + w * 0.8, y), (x + w, y)])
    return x + w


def olr(ax, x, y, text="OLR", w=W):
    return nc(ax, x, y, text, w)


def rails(ax, x_l, x_r, ytop, ybot, ltext="L", rtext="N"):
    line(ax, [(x_l, ytop), (x_l, ybot)], color=PH, lw=3)
    line(ax, [(x_r, ytop), (x_r, ybot)], color=NE, lw=3)
    ax.text(x_l, ytop + 1.5, ltext, ha="center", fontsize=14, weight="bold", color=PH)
    ax.text(x_r, ytop + 1.5, rtext, ha="center", fontsize=14, weight="bold")


def rung(ax, xl, xr, y, items):
    """items: list of (kind, text, kw) drawn left→right; coil is pushed to the right rail.
    kind in no, nc, pbno, pbnc, tno, tnc, coil, tcoil, wire.
    Returns list of x positions of element boundaries."""
    x = xl
    xs = [x]
    for it in items:
        kind, text = it[0], it[1]
        if kind in ("coil", "tcoil"):
            x = wire(ax, x, y, xr - W - 1)
            x = coil(ax, x, y, text, kind=("T" if kind == "tcoil" else ""))
            x = wire(ax, x, y, xr)
        elif kind == "wire":
            x = wire(ax, x, y, x + text)
        else:
            f = {"no": no, "nc": nc}[kind[-2:]]
            kw = {}
            if kind.startswith("pb"):
                kw["pb"] = True
            if kind.startswith("t"):
                kw["timer"] = "on"
            x = f(ax, x, y, text, **kw)
        xs.append(x)
    dot(ax, xl, y, r=0.45)
    return xs


def hold(ax, x0, x1, y, dy, text):
    """Parallel (hold-on) NO contact below an element spanning x0..x1."""
    line(ax, [(x0, y), (x0, y - dy)])
    line(ax, [(x1, y), (x1, y - dy)])
    no(ax, x0, y - dy, text, w=x1 - x0)
    dot(ax, x0, y, r=0.45)
    dot(ax, x1, y, r=0.45)


# --------------------------------------------------------------------------- power
LC = [R_, Y_, B_]


def lines3(ax, x0, s, y0, y1, labels=("L1", "L2", "L3")):
    for i in range(3):
        line(ax, [(x0 + i * s, y0), (x0 + i * s, y1)], color=LC[i], lw=2.4)
        if labels:
            ax.text(x0 + i * s, y0 + 1.2, labels[i], ha="center", fontsize=12, weight="bold", color=LC[i])


def contacts3(ax, x0, s, y, text, h=5, closed=False):
    """Three NO main contacts on vertical lines, top at y, bottom at y-h."""
    for i in range(3):
        x = x0 + i * s
        line(ax, [(x, y), (x, y - h * 0.3)], color=LC[i], lw=2.4)
        line(ax, [(x, y - h * 0.7), (x, y - h)], color=LC[i], lw=2.4)
        end = (x, y - h * 0.7) if closed else (x - 1.6, y - h * 0.68)
        line(ax, [(x, y - h * 0.3), end], lw=2.4)
    line(ax, [(x0 - 0.8, y - h * 0.5), (x0 + 2 * s - 0.4, y - h * 0.5)], lw=1.2, ls="--", color="#777")
    ax.text(x0 + 2 * s + 1.5, y - h / 2, text, fontsize=12, va="center", weight="bold")


def olr3(ax, x0, s, y, text="OLR", h=4):
    for i in range(3):
        x = x0 + i * s
        line(ax, [(x, y), (x, y - h * 0.25)], color=LC[i], lw=2.4)
        box(ax, x - 1, y - h * 0.75, 2, h * 0.5, "", fc="#ffccbc", round_=False, lw=1.5, z=6)
        line(ax, [(x, y - h * 0.75), (x, y - h)], color=LC[i], lw=2.4)
    ax.text(x0 + 2 * s + 1.5, y - h / 2, text, fontsize=12, va="center", weight="bold")


def fuses3(ax, x0, s, y, text="F1", h=4):
    for i in range(3):
        x = x0 + i * s
        box(ax, x - 0.8, y - h, 1.6, h, "", fc="white", round_=False, lw=1.5, z=6)
        line(ax, [(x, y), (x, y - h)], color=LC[i], lw=1.2, z=7)
    ax.text(x0 + 2 * s + 1.5, y - h / 2, text, fontsize=12, va="center", weight="bold")


def motor3(ax, cx, cy, r=5, text="M\n3~"):
    ax.add_patch(plt.Circle((cx, cy), r, fc=LIGHT, ec="black", lw=2.2, zorder=6))
    ax.text(cx, cy, text, ha="center", va="center", fontsize=13, weight="bold", zorder=7)
