"""Year 2 – chart-type pictures (coupling alignment, IDMT relay settings)."""
import numpy as np
import matplotlib.pyplot as plt

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, diagram, grid, footer, canvas_ax, box, arrow, line, table,
                    graph)


def _half(ax, x0, x1, y, r, fc):
    ax.add_patch(plt.Rectangle((x0, y - r * 0.35), x1 - x0, r * 0.7, fc="#bdbdbd", ec="black", lw=1.5))


@diagram("Y2-D36", "Coupling alignment with straight edge and feeler gauge")
def d36(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.1)
    for k, (ttl, kind) in enumerate([("Parallel (offset) check – straight edge", "par"),
                                     ("Angular check – feeler gauge in the gap", "ang")]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 70, ttl)
        box(ax, 2, 22, 16, 26, "Motor", fc=LIGHT, fs=12, round_=False)
        box(ax, 52, 22, 16, 26, "Generator /\nload", fc="#e8f5e9", fs=11, round_=False)
        ax.add_patch(plt.Rectangle((18, 33), 10, 4, fc="#9e9e9e", ec="black"))
        ax.add_patch(plt.Rectangle((42, 33), 10, 4, fc="#9e9e9e", ec="black"))
        off = 1.2 if kind == "par" else 0
        ax.add_patch(plt.Rectangle((28, 25), 6, 20, fc="#78909c", ec="black", lw=1.5))
        ax.add_patch(plt.Polygon([(36, 25 + off), (42, 25 + off), (42, 45 + off), (36, 45 + off)] if kind == "par" else
                                 [(36.0, 25), (42, 25), (42, 45), (37.2, 45)], fc="#78909c", ec="black", lw=1.5))
        if kind == "par":
            ax.add_patch(plt.Rectangle((24, 45), 22, 1.4, fc=SAFFRON, ec="black", zorder=5))
            ax.annotate("", (37, 46.5 + off), (37, 45 + 0.05), arrowprops=dict(arrowstyle="<->", lw=1.2))
            ax.text(35, 52, "straight edge across both rims:\nlight gap = offset", ha="center", fontsize=11)
        else:
            ax.add_patch(plt.Polygon([(34, 43.5), (37.2, 43.5), (37.2, 46.5), (34, 46.5)], fc=SAFFRON, ec="black",
                                     zorder=5))
            ax.add_patch(plt.Polygon([(34, 23.5), (36.0, 23.5), (36.0, 26.5), (34, 26.5)], fc=SAFFRON, ec="black",
                                     zorder=5))
            ax.text(35, 52, "measure gap at top, bottom\nand both sides (90° apart)", ha="center", fontsize=11)
        ax.text(35, 16, "Check at 4 positions; correct with shims\nunder feet (vertical) and by moving the\n"
                "machine sideways (horizontal).", ha="center", va="top", fontsize=11)
    footer(fig, "Typical limit for flexible couplings: offset and gap difference ≤ 0.05 mm. Lock the machine and "
                "re-check after tightening the foundation bolts.")


@diagram("Y2-D75", "IDMT over-current relay – plug setting (PSM) and time setting (TSM)")
def d75(fig):
    g = grid(fig, 1, 3, width_ratios=[1, 1.2, 1], wspace=0.08, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 50, 80, "Relay front")
    box(ax, 4, 4, 42, 72, "", fc="#eceff1", ec="black", lw=2.5, round_=False)
    ax.text(25, 71, "Plug setting bridge", ha="center", fontsize=11, weight="bold")
    taps = ["50", "75", "100", "125", "150", "175", "200"]
    for k, t in enumerate(taps):
        x = 9 + (k % 4) * 10.5
        y = 62 - (k // 4) * 9
        ax.add_patch(plt.Circle((x, y), 2.2, fc="#212121" if t == "100" else "white", ec="black", lw=1.5, zorder=4))
        ax.text(x, y - 4, t + " %", ha="center", fontsize=9)
    ax.text(25, 44, "(plug in 100 % hole)", ha="center", fontsize=10, color="#616161")
    ax.add_patch(plt.Circle((25, 25), 11, fc="white", ec="black", lw=2))
    for k, v in enumerate(np.round(np.linspace(0.1, 1.0, 10), 1)):
        a = np.radians(225 - k * 30)
        ax.text(25 + 8.6 * np.cos(a), 25 + 8.6 * np.sin(a), f"{v:.1f}", ha="center", va="center", fontsize=8)
    a = np.radians(225 - 4 * 30)
    line(ax, [(25, 25), (25 + 6 * np.cos(a), 25 + 6 * np.sin(a))], lw=3, color="#c62828")
    ax.text(25, 10, "Time multiplier dial (TMS)", ha="center", fontsize=11, weight="bold")
    a2 = graph(fig.add_subplot(g[1]), "IDMT characteristic (3 s / 10 at TMS 1)", "PSM (multiples of setting)",
               "Operating time t (s)")
    psm = np.linspace(1.3, 20, 300)
    for tms, c in [(1.0, NAVY), (0.5, GREEN), (0.2, SAFFRON)]:
        a2.plot(psm, 0.14 * tms / (psm ** 0.02 - 1), lw=3, color=c, label=f"TMS {tms}")
    a2.set_xscale("log"); a2.set_yscale("log")
    from matplotlib.ticker import NullFormatter
    a2.xaxis.set_minor_formatter(NullFormatter()); a2.yaxis.set_minor_formatter(NullFormatter())
    a2.set_xticks([2, 5, 10, 20]); a2.set_xticklabels(["2", "5", "10", "20"])
    a2.set_yticks([0.3, 1, 3, 10]); a2.set_yticklabels(["0.3", "1", "3", "10"])
    a2.legend(fontsize=12)
    a2.text(0.04, 0.05, "t = 0.14 × TMS / (PSM$^{0.02}$ − 1)", fontsize=12, transform=a2.transAxes)
    a3 = canvas_ax(fig.add_subplot(g[2]), 50, 80, "Worked example")
    box(a3, 2, 6, 46, 68, "CT 400/5 A, plug 100 % (5 A),\nTMS 0.4\nFault current 4000 A\n\n"
        "Relay current = 4000 × 5/400\n= 50 A\n\nPSM = 50 / (5 × 1.0) = 10\n\n"
        "t (TMS 1) at PSM 10 ≈ 3 s\nt = 3 × 0.4 = 1.2 s", fc=PALE, fs=12)
