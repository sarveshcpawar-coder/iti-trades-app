"""Year 1 – chart-type pictures (safety signs, extinguishers, effects of current, clamp meter)."""
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import RegularPolygon, FancyBboxPatch, Wedge

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, diagram, grid, footer, canvas_ax, box, arrow,
                    line, dot, table, graph, meter, coil, lamp)


def bolt(ax, x, y, s=1.0, color="black", z=8):
    pts = np.array([(0.2, 1), (-0.35, -0.05), (0.05, -0.05), (-0.25, -1), (0.4, 0.2), (0.0, 0.2), (0.3, 1)])
    ax.add_patch(plt.Polygon(pts * s + (x, y), fc=color, ec=color, zorder=z))


@diagram("Y1-D01", "Safety signs – prohibition, mandatory, warning and safe-condition")
def d01(fig):
    g = grid(fig, 1, 4, wspace=0.04, bottom=0.08)
    groups = [("PROHIBITION\n(must NOT do)", "red circle, diagonal bar",
               ["No smoking", "Do not switch ON\n(men at work)", "No entry"]),
              ("MANDATORY\n(MUST do)", "blue circle, white symbol", ["Wear hand gloves", "Wear safety helmet",
                                                                      "Wear safety shoes"]),
              ("WARNING\n(danger / caution)", "yellow triangle, black border",
               ["Danger – electric\nshock 440 V", "Fire / flammable", "Caution – hot surface"]),
              ("SAFE CONDITION\n(information)", "green square / rectangle", ["First aid", "Emergency exit",
                                                                              "Assembly point"])]
    for k, (ttl, rule, items) in enumerate(groups):
        ax = canvas_ax(fig.add_subplot(g[k]), 40, 84)
        ax.text(20, 81, ttl, ha="center", va="top", fontsize=14, weight="bold", color=NAVY)
        ax.text(20, 72, rule, ha="center", va="top", fontsize=10, style="italic", color="#616161")
        for j, t in enumerate(items):
            cy = 58 - j * 22
            if k == 0:
                ax.add_patch(plt.Circle((20, cy), 7.5, fc="white", ec="#d32f2f", lw=6, zorder=3))
                [lambda: ax.add_patch(plt.Rectangle((14, cy - 1), 10, 2, fc="#424242", zorder=4)),
                 lambda: bolt(ax, 20, cy, 4, z=4),
                 lambda: ax.add_patch(plt.Polygon([(17, cy - 4), (17, cy + 4), (23, cy)], fc="#424242", zorder=4))][j]()
                ang = np.radians(45)
                line(ax, [(20 - 7.4 * np.cos(ang), cy + 7.4 * np.sin(ang)), (20 + 7.4 * np.cos(ang), cy - 7.4 * np.sin(ang))],
                     color="#d32f2f", lw=6, z=5)
            elif k == 1:
                ax.add_patch(plt.Circle((20, cy), 7.5, fc="#1565c0", ec="white", lw=1, zorder=3))
                if j == 0:
                    ax.add_patch(FancyBboxPatch((17, cy - 4), 6, 7, boxstyle="round,pad=0,rounding_size=2",
                                                fc="white", ec="white", zorder=4))
                elif j == 1:
                    ax.add_patch(Wedge((20, cy - 1), 4.6, 0, 180, fc="white", zorder=4))
                    ax.add_patch(plt.Rectangle((14.5, cy - 1.8), 11, 1.4, fc="white", zorder=4))
                else:
                    ax.add_patch(plt.Polygon([(15, cy - 3), (15, cy + 2), (19, cy + 2), (25, cy - 1), (25, cy - 3)],
                                             fc="white", zorder=4))
            elif k == 2:
                ax.add_patch(RegularPolygon((20, cy - 1.5), 3, radius=9, fc="#fdd835", ec="black", lw=3, zorder=3))
                if j == 0:
                    bolt(ax, 20, cy - 2, 3.6, z=4)
                elif j == 1:
                    ax.add_patch(plt.Polygon([(17.5, cy - 5), (22.5, cy - 5), (21.5, cy), (20, cy + 2), (18.5, cy)],
                                             fc="black", zorder=4))
                else:
                    for dx in (-2, 0, 2):
                        ax.plot(20 + dx + 0.6 * np.sin(np.linspace(0, 6, 30)), np.linspace(cy - 5, cy + 1, 30),
                                color="black", lw=2, zorder=4)
            else:
                ax.add_patch(plt.Rectangle((12, cy - 7), 16, 14, fc="#2e7d32", ec="white", zorder=3))
                if j == 0:
                    ax.add_patch(plt.Rectangle((18.6, cy - 4.5), 2.8, 9, fc="white", zorder=4))
                    ax.add_patch(plt.Rectangle((15.5, cy - 1.4), 9, 2.8, fc="white", zorder=4))
                elif j == 1:
                    ax.add_patch(plt.Rectangle((21, cy - 5), 5, 10, fc="white", zorder=4))
                    arrow(ax, (14, cy), (20, cy), color="white", lw=3)
                else:
                    for a in range(0, 360, 90):
                        th = np.radians(a)
                        arrow(ax, (20 + 5.5 * np.cos(th), cy + 5.5 * np.sin(th)), (20 + 1.8 * np.cos(th), cy + 1.8 * np.sin(th)),
                              color="white", lw=2.5)
            ax.text(20, cy - 9.5, t, ha="center", va="top", fontsize=11)
    footer(fig, "Colours and shapes as per IS 9457 / ISO 7010. Electrical panels must carry a DANGER board "
                "with voltage and a skull/lightning symbol.")


@diagram("Y1-D02", "Fire extinguishers – types, colour bands and the PASS method")
def d02(fig):
    g = grid(fig, 2, 1, height_ratios=[1.35, 1], hspace=0.12, bottom=0.04)
    ax = canvas_ax(fig.add_subplot(g[0]), 150, 52)
    types = [("Water", "#d32f2f", "A", False), ("Foam", "#fff3c4", "A, B", False), ("CO₂", "#212121", "B, Elec.", True),
             ("Dry powder\nABC", "#1565c0", "A, B, C, Elec.", True), ("Wet chemical", "#fdd835", "F (cooking oil)", False)]
    for k, (n, band, cls, elec) in enumerate(types):
        x = 12 + k * 29
        ax.add_patch(FancyBboxPatch((x - 5, 14), 10, 26, boxstyle="round,pad=0,rounding_size=4", fc="#d32f2f",
                                    ec="black", lw=2, zorder=3))
        ax.add_patch(plt.Rectangle((x - 5, 30), 10, 5, fc=band, ec="black", lw=1, zorder=4))
        ax.add_patch(plt.Rectangle((x - 1.5, 40), 3, 3, fc="#424242", zorder=4))
        line(ax, [(x + 1, 43), (x + 6, 44)], lw=3)
        line(ax, [(x + 1.5, 42), (x + 8, 38), (x + 8, 24)], lw=2, color="#212121")
        ax.text(x, 10, n, ha="center", va="top", fontsize=12, weight="bold")
        ax.text(x, 3, cls, ha="center", va="top", fontsize=10)
        ax.text(x + 13, 26, "✔ on live\nelectrical" if elec else "✘ NOT on\nelectrical", fontsize=9,
                color=GREEN if elec else "#c62828", va="center", ha="center")
    ax.text(75, 50, "Body red; the coloured band shows the content", ha="center", fontsize=12, color="#616161")
    a2 = canvas_ax(fig.add_subplot(g[1]), 150, 34, "PASS – how to use")
    for k, (l, t) in enumerate([("P", "PULL the\nsafety pin"), ("A", "AIM the nozzle at\nthe BASE of fire"),
                                ("S", "SQUEEZE the\nhandle"), ("S", "SWEEP side\nto side")]):
        x = 6 + k * 36
        a2.add_patch(plt.Circle((x + 5, 16), 6, fc=SAFFRON, ec="black", zorder=3))
        a2.text(x + 5, 16, l, ha="center", va="center", fontsize=22, weight="bold", color="white", zorder=4)
        a2.text(x + 13, 16, t, va="center", fontsize=12)
    a2.text(75, 1, "Switch OFF supply first; keep 2–3 m away with your back to an exit.", ha="center", fontsize=11,
            style="italic")


@diagram("Y1-D19", "Heating effect of current and change of resistance with temperature")
def d19(fig):
    from y2_a import rheostat
    g = grid(fig, 1, 2, width_ratios=[1.2, 1], wspace=0.08, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 80, 70, "Set-up")
    ax.add_patch(plt.Polygon([(40, 10), (64, 10), (66, 44), (38, 44)], fc="#e1f5fe", ec="black", lw=2))
    ax.add_patch(plt.Rectangle((38.6, 10), 26.8, 26, fc="#81d4fa", alpha=0.6))
    ax.text(52, 12, "water (known mass)", ha="center", fontsize=10)
    coil(ax, (44, 22), (60, 22), turns=7, amp=2.2, color="#c62828", lw=2.4)
    line(ax, [(44, 22), (44, 50), (30, 50)], color="#c62828"); line(ax, [(60, 22), (60, 50), (70, 50)], color="#c62828")
    ax.text(46, 16, "heater coil", ha="center", fontsize=10, color="#c62828")
    ax.add_patch(plt.Rectangle((54, 18), 2, 36, fc="white", ec="black", lw=1.5, zorder=5))
    ax.add_patch(plt.Rectangle((54.5, 19), 1, 14, fc="#d32f2f", zorder=6))
    ax.add_patch(plt.Circle((55, 18), 1.6, fc="#d32f2f", ec="black", zorder=6))
    ax.text(57.5, 54, "thermometer", fontsize=10)
    line(ax, [(4, 50), (12, 50)], color=PH); rheostat(ax, (12, 50), (24, 50), text="Rh")
    line(ax, [(24, 50), (26.6, 50)]); meter(ax, 29, 50, "A")
    line(ax, [(31.4, 50), (30, 50)])
    line(ax, [(70, 50), (74, 50), (74, 62), (4, 62)])
    ax.text(2, 56, "DC\nsupply", fontsize=10, ha="center", va="center")
    meter(ax, 52, 64.5, "V"); line(ax, [(44, 50), (44, 64.5), (49.6, 64.5)], lw=1.4)
    line(ax, [(54.4, 64.5), (60, 64.5), (60, 50)], lw=1.4)
    box(ax, 4, 0, 72, 6, "Heat H = I²Rt joules = V·I·t ;  H = m·s·Δθ (water)", fc=PALE, fs=11)
    a = graph(fig.add_subplot(g[1]), "Resistance vs temperature", "Temperature θ (°C)", "Resistance R (Ω)")
    th = np.linspace(0, 100, 50)
    a.plot(th, 10 * (1 + 0.0039 * th), color="#b87333", lw=3, label="Copper (α ≈ 0.0039 /°C)")
    a.plot(th, 10 * (1 + 0.0002 * th), color=NAVY, lw=3, ls="--", label="Nichrome / manganin (≈ constant)")
    a.legend(fontsize=11, loc="upper left")
    a.text(50, 10.6, "Rθ = R0 (1 + α θ)", fontsize=14, ha="center")
    a.set_ylim(9.5, 14.5)


@diagram("Y1-D22", "Electromagnetic induction – induced EMF, Fleming's right-hand rule, mutual induction")
def d22(fig):
    g = grid(fig, 1, 3, wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 50, 70, "Magnet moved into a coil")
    coil(ax, (16, 40), (40, 40), turns=7, amp=6, color="#b87333", lw=2.6)
    ax.add_patch(plt.Rectangle((0, 37), 6, 6, fc="#d32f2f", ec="black")); ax.add_patch(plt.Rectangle((6, 37), 6, 6, fc="#1565c0", ec="black"))
    ax.text(3, 40, "N", ha="center", va="center", color="white", weight="bold")
    ax.text(9, 40, "S", ha="center", va="center", color="white", weight="bold")
    arrow(ax, (2, 48), (12, 48), color=NAVY, lw=2.5); ax.text(7, 50, "move in", ha="center", fontsize=10)
    line(ax, [(16, 40), (16, 22), (22, 22)]); line(ax, [(40, 40), (40, 22), (34, 22)])
    ax.add_patch(plt.Circle((28, 22), 6, fc="white", ec="black", lw=2, zorder=4))
    line(ax, [(28, 20), (31, 26)], lw=2, color="#c62828", z=5)
    ax.text(28, 17.5, "G", ha="center", fontsize=12, weight="bold", zorder=5)
    ax.text(25, 8, "Needle deflects only while the\nmagnet MOVES; reverses when\nmagnet is pulled out.",
            ha="center", va="center", fontsize=11)
    a2 = canvas_ax(fig.add_subplot(g[1]), 50, 70, "Fleming's right-hand rule (generator)")
    o = (20, 30)
    for d_, c in [((0, 26), GREEN), ((22, 0), "#1565c0"), ((-14, -12), "#c62828")]:
        arrow(a2, o, (o[0] + d_[0], o[1] + d_[1]), color=c, lw=4)
    a2.text(21, 58, "Thumb – Motion", fontsize=12, color=GREEN)
    a2.text(43, 26, "First finger\n– Field", fontsize=12, color="#1565c0", ha="center", va="top")
    a2.text(4, 13, "Second finger –\ninduced Current", fontsize=12, color="#c62828", va="top")
    a2.text(25, 66, "all three at 90° to each other", ha="center", fontsize=11, style="italic")
    a3 = canvas_ax(fig.add_subplot(g[2]), 50, 70, "Mutual induction")
    a3.add_patch(plt.Rectangle((10, 24), 30, 30, fill=False, ec="#616161", lw=8))
    coil(a3, (10, 48), (10, 30), turns=5, amp=3, color="#c62828", lw=2.4)
    coil(a3, (40, 48), (40, 30), turns=7, amp=4, color="#1565c0", lw=2.4)
    from common import switch
    line(a3, [(10, 48), (3, 48), (3, 43)], color="#c62828")
    line(a3, [(0.5, 42.6), (5.5, 42.6)], lw=3); line(a3, [(1.8, 41.4), (4.2, 41.4)], lw=3)
    line(a3, [(3, 41.4), (3, 38)])
    switch(a3, (3, 38), (3, 30))
    line(a3, [(3, 30), (10, 30)], color="#c62828")
    a3.text(0, 62, "battery + switch", fontsize=10)
    arrow(a3, (6, 60), (3.5, 44), color="#616161", lw=1.2)
    line(a3, [(40, 48), (46, 48), (46, 16), (44, 16)], color="#1565c0"); line(a3, [(40, 30), (40, 16), (42, 16)])
    a3.add_patch(plt.Circle((43, 12), 4, fc="white", ec="black", lw=2, zorder=4))
    a3.text(43, 12, "G", ha="center", va="center", fontsize=11, weight="bold", zorder=5)
    a3.text(5, 12, "primary", fontsize=10, color="#c62828"); a3.text(24, 4, "secondary deflects at switch ON / OFF",
                                                                        ha="center", fontsize=10)
    footer(fig, "Faraday: e = N dΦ/dt.  Lenz: induced current opposes the change that produces it.")


def clamp(ax, x, y, r=5):
    from matplotlib.patches import Arc
    ax.add_patch(Arc((x, y), 2 * r, 2 * r, theta1=-60, theta2=240, lw=7, color="#ffb300", zorder=6))
    ax.add_patch(plt.Rectangle((x - 4, y - r - 16), 8, 13, fc="#ffb300", ec="black", lw=1.5, zorder=6))
    ax.add_patch(plt.Rectangle((x - 3, y - r - 9), 6, 4, fc="#c5e1a5", ec="black", zorder=7))
    return (x, y - r - 7)


@diagram("Y1-D55", "Clamp meter (tong tester) – measuring current")
def d55(fig):
    g = grid(fig, 1, 3, wspace=0.05, bottom=0.08)
    cases = [("Clamp ONE conductor", [(25, PH)], "reads 8.6 A ✔"), ("Clamp L and N together", [(23, PH), (27, NE)],
                                                                      "reads 0 A ✘\n(fields cancel)"),
             ("3-phase: one line at a time", [(25, "#d4a000")], "IR, IY, IB in turn")]
    for k, (ttl, wires, res) in enumerate(cases):
        ax = canvas_ax(fig.add_subplot(g[k]), 50, 70, ttl)
        for x, c in wires:
            line(ax, [(x, 66), (x, 20)], color=c, lw=3, z=4)
        if k == 2:
            for x, c in [(10, "#d32f2f"), (17, "#d4a000"), (33, "#1565c0")]:
                line(ax, [(x, 66), (x, 20)], color=c, lw=3, z=4)
        disp = clamp(ax, 25, 46)
        ax.text(25, disp[1] + 0.2, ["8.6", "0.0", "A"][k], ha="center", va="center", fontsize=10,
                family="monospace", weight="bold", zorder=8)
        ax.text(25, 16, res, ha="center", va="top", fontsize=12, color=GREEN if "✔" in res else
                ("#c62828" if "✘" in res else NAVY), weight="bold", zorder=8)
    footer(fig, "Select AC A range first; keep the conductor centred in the jaws; never clamp bare HT conductors.")
