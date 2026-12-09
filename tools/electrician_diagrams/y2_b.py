"""Year 2 – AC motors and alternators (D15–D35)."""
import numpy as np
import matplotlib.pyplot as plt

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram, grid,
                    canvas_ax, box, arrow, line, dot, footer, graph, panel_title, meter, coil,
                    resistor, capacitor, switch, cross, table)
from y1_b import terminal
from y1_c import winding
import ctrl
from ctrl import rails, rung, hold, lines3, contacts3, olr3, fuses3, motor3

LC = [R_, Y_, B_]


def tbox(ax, x, y, links, s=10, title=None):
    """Motor terminal box: top row W2 U2 V2, bottom row U1 V1 W1."""
    box(ax, x - 4, y - 4, 2 * s + 8, 16, "", fc="#fafafa", ec=NAVY, lw=2.5)
    top = ["W2", "U2", "V2"]
    bot = ["U1", "V1", "W1"]
    pos = {}
    for i in range(3):
        pos[top[i]] = (x + i * s, y + 8)
        pos[bot[i]] = (x + i * s, y)
    for n, p in pos.items():
        ax.add_patch(plt.Circle(p, 1.3, fc="#bdbdbd", ec="black", lw=1.5, zorder=6))
        ax.text(p[0], p[1] + (2.6 if n in top else -2.6), n, ha="center", va="center", fontsize=12,
                weight="bold", zorder=7)
    for a, b in links:
        pa, pb = pos[a], pos[b]
        ax.add_patch(plt.Polygon([(pa[0] - 0.8, pa[1]), (pb[0] - 0.8, pb[1]), (pb[0] + 0.8, pb[1]),
                                  (pa[0] + 0.8, pa[1])], closed=True, fc="#b87333", ec="#5d4037",
                                 lw=1, zorder=8))
    return pos


@diagram("Y2-D15", "3-phase motor terminal box – star and delta links")
def d15(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.08)
    for k, (ttl, kind) in enumerate([("STAR (Y) – links across top row", "y"),
                                     ("DELTA (Δ) – three vertical links", "d")]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 75, ttl)
        links = [("W2", "U2"), ("U2", "V2")] if kind == "y" else [("U1", "W2"), ("V1", "U2"), ("W1", "V2")]
        pos = tbox(ax, 25, 52, links)
        for i, c in enumerate(LC):
            line(ax, [(25 + i * 10, 52), (25 + i * 10, 44)], color=c, lw=3)
            ax.text(25 + i * 10, 42, ["L1", "L2", "L3"][i], ha="center", va="top", fontsize=13,
                    color=c, weight="bold")
        cx, cy = 35, 20
        if kind == "y":
            ends = []
            for i, a in enumerate([90, 210, 330]):
                t = np.radians(a)
                e = (cx + 12 * np.cos(t), cy + 12 * np.sin(t))
                winding(ax, (cx, cy), e, turns=3, color=LC[i], amp=1)
                ax.text(e[0] + 2 * np.cos(t), e[1] + 2 * np.sin(t), ["U1", "V1", "W1"][i], ha="center",
                        va="center", fontsize=12, weight="bold")
            dot(ax, cx, cy)
            ax.text(cx + 2, cy - 2.5, "U2 V2 W2", fontsize=11)
            res = "VL = √3 × Vph   IL = Iph"
        else:
            pts = [(cx, cy + 13), (cx - 12, cy - 7), (cx + 12, cy - 7)]
            for i, (a, b) in enumerate([(0, 1), (1, 2), (2, 0)]):
                winding(ax, pts[a], pts[b], turns=3, color=LC[i], amp=1)
            for p, n in zip(pts, ["U1/W2", "V1/U2", "W1/V2"]):
                dot(ax, *p)
                ax.text(p[0], p[1] + (2.5 if p[1] > cy else -3), n, ha="center", fontsize=11, weight="bold")
            res = "VL = Vph   IL = √3 × Iph"
        box(ax, 8, 0, 54, 6, res, fc=PALE, fs=13)
    footer(fig, "Terminals U2 V2 W2 are placed over W1 U1 V1 (shifted) so delta links run straight up.")


@diagram("Y2-D17", "Direct-on-line (DOL) starter – power and control circuit")
def d17(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.4], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 50, 80, "Power circuit")
    x0, s = 12, 8
    lines3(ax, x0, s, 76, 66)
    fuses3(ax, x0, s, 66, "F1 (fuses/MCB)")
    lines3(ax, x0, s, 62, 56, labels=None)
    contacts3(ax, x0, s, 56, "KM (main)", h=8)
    lines3(ax, x0, s, 48, 42, labels=None)
    olr3(ax, x0, s, 42, "F2 (OLR)", h=6)
    for i in range(3):
        line(ax, [(x0 + i * s, 36), (x0 + i * s, 30) if i == 1 else (x0 + 8, 30)], color=LC[i], lw=2.4)
    motor3(ax, x0 + s, 24, r=6)
    ax.text(x0 + s, 14, "U1 V1 W1", ha="center", fontsize=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 90, 80, "Control circuit")
    rails(ax2, 4, 86, 70, 30)
    y = 60
    xs = rung(ax2, 4, 86, y, [("nc", "F2 OLR\n95-96"), ("pbnc", "S0 Stop"), ("pbno", "S1 Start"),
                              ("wire", 4), ("coil", "KM")])
    hold(ax2, xs[2], xs[3], y, 9, "KM (13-14)\nhold-on")
    ax2.text(45, 36, "Press S1 → KM coil energises → main contacts close → motor starts;\n"
             "KM aux contact holds the circuit after S1 is released.\n"
             "Press S0 or overload (F2 trips) → KM drops → motor stops.", ha="center", fontsize=12,
             va="top")
    box(ax2, 4, 2, 82, 8, "Use for small motors (up to ≈ 5 HP): starting current 6–8 × full-load.",
        fc=PALE, fs=12)


@diagram("Y2-D16", "Automatic star-delta starter – power and control circuit")
def d16(fig):
    g = grid(fig, 1, 2, width_ratios=[1.15, 1.25], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 80, "Power circuit")
    x0, s = 8, 7
    lines3(ax, x0, s, 77, 71)
    fuses3(ax, x0, s, 71, "F1")
    lines3(ax, x0, s, 67, 63, labels=None)
    contacts3(ax, x0, s, 63, "KM1 main", h=7)
    lines3(ax, x0, s, 56, 53, labels=None)
    olr3(ax, x0, s, 53, "F2", h=5)
    lines3(ax, x0, s, 48, 40, labels=None)
    kx = 46
    for i in range(3):
        dot(ax, x0 + i * s, 46 - i * 1.5)
        line(ax, [(x0 + i * s, 46 - i * 1.5), (kx + i * s, 46 - i * 1.5), (kx + i * s, 42)], color=LC[i], lw=1.8)
    contacts3(ax, kx, s, 42, "", h=7)
    ax.text(kx + 2 * s + 1.5, 39, "KM3\n(Δ)", fontsize=12, weight="bold", va="center")
    box(ax, 3, 22, 26, 18, "", fc="#fafafa", ec=NAVY, lw=2)
    ax.text(16, 31, "MOTOR", ha="center", fontsize=11, color=NAVY, weight="bold")
    for i, (t1, t2) in enumerate([("U1", "U2"), ("V1", "V2"), ("W1", "W2")]):
        x = x0 + i * s
        terminal(ax, x, 38.5, r=0.9); terminal(ax, x, 23.5, r=0.9)
        ax.text(x + 1.3, 36, t1, fontsize=10); ax.text(x + 1.3, 25, t2, fontsize=10)
    # star contactor KM2 below U2 V2 W2
    for i in range(3):
        line(ax, [(x0 + i * s, 22.6), (x0 + i * s, 14)], color="#555", lw=2)
    contacts3(ax, x0, s, 14, "", h=7)
    ax.text(x0 + 2 * s + 1.5, 11, "KM2 (Y)", fontsize=12, weight="bold", va="center")
    line(ax, [(x0, 7), (x0 + 2 * s, 7)], lw=3)
    ax.text(x0 + s, 4.5, "star point", ha="center", fontsize=10, va="top")
    # KM3 outputs: L1 -> W2, L2 -> U2, L3 -> V2
    tgt = [2, 0, 1]
    for i in range(3):
        xk = kx + i * s
        xt = x0 + tgt[i] * s
        yy = 20 - i * 1.6
        line(ax, [(xk, 35), (xk, yy), (xt, yy)], color=LC[i], lw=1.6)
        dot(ax, xt, yy, color=LC[i])
    ax.text(48, 13, "KM3: L1→W2,\nL2→U2, L3→V2", fontsize=10, va="top")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 90, 80, "Control circuit")
    rails(ax2, 3, 87, 74, 14)
    y1 = 68
    xs = rung(ax2, 3, 87, y1, [("nc", "F2"), ("pbnc", "S0 Stop"), ("pbno", "S1 Start"), ("wire", 2),
                               ("coil", "KM1")])
    hold(ax2, xs[2], xs[3], y1, 7, "KM1")
    node = xs[4]
    ys = [54, 44, 34]
    for y, items in zip(ys, [[("tnc", "KT (delay\nopen)"), ("nc", "KM3"), ("coil", "KM2 (Y)")],
                            [("tcoil", "KT")],
                            [("tno", "KT (delay\nclose)"), ("nc", "KM2"), ("coil", "KM3 (Δ)")]]):
        line(ax2, [(node, y1), (node, y)])
        dot(ax2, node, y1, r=0.45)
        rung(ax2, node, 87, y, items if items[0][0] != "tcoil" else [("wire", 4)] + items)
    box(ax2, 3, 0, 84, 10, "S1: KM1 + KM2 (star) + timer KT on → motor starts in STAR.\n"
        "After set time: KT opens KM2, closes KM3 → motor runs in DELTA. KM2/KM3 interlocked.",
        fc=PALE, fs=11)


@diagram("Y2-D18", "Star-delta and auto-transformer starter connections")
def d18(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 75, "Manual star-delta (2-position)")
    for k, (t, kind, cx) in enumerate([("START: Star", "y", 18), ("RUN: Delta", "d", 52)]):
        cy = 40
        if kind == "y":
            for i, a in enumerate([90, 210, 330]):
                th = np.radians(a)
                winding(ax, (cx, cy), (cx + 12 * np.cos(th), cy + 12 * np.sin(th)), turns=3, color=LC[i], amp=1)
            dot(ax, cx, cy)
            v = "Each winding gets\nVL / √3 (58 %)\nI start = 1/3 of DOL"
        else:
            pts = [(cx, cy + 13), (cx - 12, cy - 7), (cx + 12, cy - 7)]
            for i, (a, b) in enumerate([(0, 1), (1, 2), (2, 0)]):
                winding(ax, pts[a], pts[b], turns=3, color=LC[i], amp=1)
            v = "Each winding gets\nfull VL\n(normal running)"
        ax.text(cx, 62, t, ha="center", fontsize=14, weight="bold", color=NAVY)
        ax.text(cx, 18, v, ha="center", va="top", fontsize=12)
    arrow(ax, (31, 40), (39, 40), color=SAFFRON, lw=3)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 70, 75, "Auto-transformer starter")
    lines3(ax2, 10, 8, 70, 62)
    for i in range(3):
        x = 10 + i * 8
        winding(ax2, (x, 58), (x, 34), turns=6, color=LC[i], amp=1.1)
        line(ax2, [(x, 62), (x, 58)], color=LC[i], lw=2.4)
        for f, y in [("80 %", 41), ("65 %", 45), ("50 %", 49)]:
            dot(ax2, x, y, r=0.4)
        if i == 2:
            for f, y in [("80 %", 41), ("65 %", 45), ("50 %", 49)]:
                ax2.text(x + 3, y, f, fontsize=10, va="center")
    line(ax2, [(10, 34), (26, 34)], lw=2)
    ax2.text(18, 31, "star point", ha="center", fontsize=10, va="top")
    box(ax2, 42, 36, 24, 26, "Start / Run\nchange-over\nswitch\n\nSTART → 65 % taps\nRUN → full line\n(transformer out)",
        fc="#fff3e0", fs=10, z=6)
    for i in range(3):
        x = 10 + i * 8
        dot(ax2, x, 60)
    for i in range(3):
        x = 10 + i * 8
        line(ax2, [(x, 61 - i * 1.4), (42, 61 - i * 1.4)], color=LC[i], lw=1.4)
        dot(ax2, x, 61 - i * 1.4, color=LC[i])
        line(ax2, [(x, 45), (42, 45 - i * 1.4)], color=LC[i], lw=1.4, ls="--")
    motor3(ax2, 54, 20, r=6)
    for i in range(3):
        line(ax2, [(50 + i * 4, 36), (50 + i * 4, 25)], color=LC[i], lw=2)
    box(ax2, 2, 0, 66, 9, "Start current & torque ∝ (tap)²; e.g. 65 % tap → 42 % of DOL.",
        fc=PALE, fs=11)


@diagram("Y2-D19", "Slip-ring induction motor with rotor resistance starter")
def d19(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 75, "Connection")
    lines3(ax, 8, 7, 72, 66)
    contacts3(ax, 8, 7, 66, "Main switch / contactor", h=7)
    lines3(ax, 8, 7, 59, 52, labels=None)
    ax.add_patch(plt.Circle((15, 40), 12, fc="#eceff1", ec="black", lw=2.2))
    ax.text(15, 40, "Stator\n(3-ph)", ha="center", va="center", fontsize=12)
    ax.add_patch(plt.Circle((15, 40), 5, fc="#cfd8dc", ec="black", lw=1.5, zorder=3))
    ax.text(15, 40, "rotor", ha="center", va="center", fontsize=9, zorder=4)
    line(ax, [(20, 40), (40, 40)], lw=5, color="#757575")
    for i in range(3):
        x = 28 + i * 4
        ax.add_patch(plt.Rectangle((x - 0.8, 36), 1.6, 8, fc="#b87333", ec="black", zorder=4))
        ax.add_patch(plt.Rectangle((x - 0.6, 45), 1.2, 2, fc="#424242", zorder=4))
        line(ax, [(x, 47), (x, 58 - i * 4), (56, 58 - i * 4)], color=LC[i], lw=2)
    ax.text(32, 32, "slip rings + brushes", ha="center", fontsize=11, va="top")
    for i in range(3):
        x0 = 56
        y = 58 - i * 4
        resistor(ax, (x0, y), (80, y), w=1.4, frac=0.7)
    line(ax, [(80, 58), (80, 50)], lw=2)
    dot(ax, 80, 58); dot(ax, 80, 54); dot(ax, 80, 50)
    ax.text(82, 54, "star\npoint", fontsize=11, va="center")
    line(ax, [(60, 64), (76, 46)], lw=3, color="#5d4037")
    ax.text(68, 64, "ganged handle", fontsize=11, ha="center")
    box(ax, 50, 14, 46, 18, "Start: ALL resistance IN\n→ low start current, HIGH torque\n"
        "Run: resistance OUT (rings shorted)", fc=PALE, fs=12)
    a2 = graph(fig.add_subplot(g[1]), "Torque–speed with rotor R", "Speed (% of Ns)", "Torque")
    sp = np.linspace(0, 99, 200)
    for r, c, lab in [(0.05, NAVY, "R2 (rings shorted)"), (0.25, GREEN, "R2 + R"), (0.7, PH, "R2 + 2R")]:
        sl = 1 - sp / 100
        T = 2 * 2.5 * sl * r / (r ** 2 + sl ** 2)
        a2.plot(sp, T, color=c, lw=2.5, label=lab)
    a2.legend(fontsize=11)
    a2.set_ylim(0, 2.8)


@diagram("Y2-D20", "Brake test on a 3-phase induction motor")
def d20(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 75, "Set-up")
    for i, y in enumerate([64, 58, 52]):
        line(ax, [(4, y), (44, y)], color=LC[i], lw=2.4)
        ax.text(1, y, ["L1", "L2", "L3"][i], fontsize=12, weight="bold", color=LC[i], va="center")
    box(ax, 8, 48, 8, 20, "TPIC\nswitch", fc="white", fs=9, z=6)
    meter(ax, 22, 64, "A", r=2)
    for x, y, t in [(30, 64, "W1"), (30, 52, "W2")]:
        meter(ax, x, y, "W", r=2.2, fc="#fffaf0")
        ax.text(x, y + 3.2 if y > 60 else y - 3.4, t, ha="center", fontsize=11, va="center")
    box(ax, 36, 48, 8, 20, "DOL\nstarter", fc="#fff3e0", fs=9, z=6)
    for i, y in enumerate([64, 58, 52]):
        line(ax, [(44, y), (48 + i * 2, y), (48 + i * 2, 44)], color=LC[i], lw=2.4)
    motor3(ax, 50, 38, r=7)
    line(ax, [(57, 38), (70, 38)], lw=5, color="#757575")
    ax.add_patch(plt.Circle((76, 38), 7, fc="#bdbdbd", ec="black", lw=2))
    ax.text(76, 38, "pulley\nr", ha="center", va="center", fontsize=10)
    for x, t in [(69.5, "S1"), (82.5, "S2")]:
        line(ax, [(x, 41), (x, 60)], color="#5d4037", lw=3)
        box(ax, x - 3, 60, 6, 8, t, fc="#e3f2fd", fs=11)
    ax.text(76, 26, "Tachometer: speed N", ha="center", fontsize=11, va="top")
    ax.text(26, 44, "W1 + W2 = input", fontsize=11, ha="center")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 75)
    box(ax2, 2, 4, 56, 66, "Calculation\n\nInput P = W1 + W2\n\nT = (S1 − S2) × 9.81 × r\n\n"
        "Output = 2πNT / 60\n\nη = Output / Input × 100 %\n\nSlip s = (Ns − N) / Ns\nNs = 120 f / P\n\n"
        "Repeat from no load to\n≈ 125 % full load", fc=PALE, fs=13)


@diagram("Y2-D21", "No-load and blocked-rotor tests on an induction motor")
def d21(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Test circuit (both tests)")
    box(ax, 2, 30, 14, 28, "3-ph\nvariac\n(0–440 V)", fc="#e3f2fd", fs=11)
    for i, y in enumerate([54, 44, 34]):
        line(ax, [(16, y), (70, y)], color=LC[i], lw=2.4)
    meter(ax, 24, 54, "A", r=2.2)
    meter(ax, 36, 54, "W", r=2.2, fc="#fffaf0"); ax.text(36, 57.5, "W1", ha="center", fontsize=11)
    meter(ax, 36, 34, "W", r=2.2, fc="#fffaf0"); ax.text(36, 30.5, "W2", ha="center", fontsize=11)
    meter(ax, 50, 49, "V", r=2.2)
    line(ax, [(50, 54), (50, 51.2)], lw=1.5); line(ax, [(50, 46.8), (50, 44)], lw=1.5)
    dot(ax, 50, 54); dot(ax, 50, 44)
    for i, y in enumerate([54, 44, 34]):
        line(ax, [(70, y), (74 + i * 3, y), (74 + i * 3, 30)], color=LC[i], lw=2.4)
    motor3(ax, 77, 22, r=7)
    box(ax, 60, 2, 36, 10, "BR test: rotor locked\n(clamp / brake)", fc="#fce4ec", fs=11)
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["", "No-load test", "Blocked rotor"], ["Voltage", "Rated", "Reduced (till\nrated current)"],
                ["Rotor", "Free, no load", "Locked"], ["W1 + W2\ngives", "Iron + friction\n& windage loss", "Copper loss\n(full load)"],
                ["Find", "I0, cos φ0,\nR0, X0", "Zeq, Req, Xeq"]], [0.24, 0.38, 0.38], fs=12,
          title="Comparison", row_h=0.15)
    ax2.text(0, 0.18, "Use both to draw the circle diagram /\nequivalent circuit and find efficiency.",
             transform=ax2.transAxes, fontsize=12, va="top")


@diagram("Y2-D22", "Dahlander (pole-changing) motor – Δ / YY connection")
def d22(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.08)
    for k, (ttl, kind) in enumerate([("LOW speed – Δ (e.g. 4 pole, 1500 rpm)", "d"),
                                     ("HIGH speed – YY (2 pole, 3000 rpm)", "yy")]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 75, ttl)
        cx, cy = 35, 38
        P = [(cx, cy + 22), (cx - 19, cy - 11), (cx + 19, cy - 11)]
        names_c = ["1U", "1V", "1W"]
        names_m = ["2U", "2V", "2W"]
        mids = []
        for i, (a, b) in enumerate([(0, 1), (1, 2), (2, 0)]):
            m = ((P[a][0] + P[b][0]) / 2, (P[a][1] + P[b][1]) / 2)
            mids.append(m)
            winding(ax, P[a], m, turns=2, color=LC[i], amp=0.9)
            winding(ax, m, P[b], turns=2, color=LC[i], amp=0.9)
        for p, n in zip(P, names_c):
            dot(ax, *p)
            ax.text(p[0], p[1] + (3 if p[1] > cy else -3.5), n, ha="center", fontsize=13, weight="bold")
        mid_names = ["2W", "2U", "2V"]
        for m, n in zip(mids, mid_names):
            dot(ax, *m)
            ax.text(m[0] + (-4 if m[0] < cx else (4 if m[0] > cx else 0)), m[1] + (0 if m[1] > cy - 12 else -3.5),
                    n, ha="center", fontsize=13, weight="bold", color=NAVY)
        if kind == "d":
            for p, c, t in zip(P, LC, ["L1", "L2", "L3"]):
                ax.text(p[0] + 3, p[1] + 3, f"← {t}", fontsize=11, color=c)
            res = "Supply to 1U 1V 1W; 2U 2V 2W open"
        else:
            for m, c, t in zip(mids, LC, ["L1", "L2", "L3"]):
                ax.text(m[0], m[1] + 4 if m[1] > cy - 12 else m[1] - 7.5, t, fontsize=11, color=c, ha="center")
            line(ax, [P[0], (cx, cy)], color="#6a1b9a", lw=2, ls="--")
            line(ax, [P[1], (cx, cy)], color="#6a1b9a", lw=2, ls="--")
            line(ax, [P[2], (cx, cy)], color="#6a1b9a", lw=2, ls="--")
            dot(ax, cx, cy, color="#6a1b9a")
            res = "Supply to 2U 2V 2W; 1U 1V 1W shorted"
        box(ax, 4, 0, 62, 8, res, fc=PALE, fs=12)
    footer(fig, "Speed ratio 2 : 1 from one tapped winding. Centre-tap lettering varies – follow the motor's connection plate.")


def stator_1ph(ax, cx, cy, r=14):
    ax.add_patch(plt.Circle((cx, cy), r, fc="#eceff1", ec="black", lw=2))
    ax.add_patch(plt.Circle((cx, cy), r * 0.45, fc="#cfd8dc", ec="black", lw=1.5))
    ax.text(cx, cy, "rotor", ha="center", va="center", fontsize=10)


@diagram("Y2-D23", "Single-phase motor – main and starting winding terminals")
def d23(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 90, 75, "Windings 90° apart (split-phase)")
    stator_1ph(ax, 30, 40, r=20)
    for s_ in (1, -1):
        winding(ax, (30 - 6, 40 + s_ * 15), (30 + 6, 40 + s_ * 15), turns=4, color=PH, amp=s_ * 1.4, lw=2.6)
        winding(ax, (30 + s_ * 15, 40 - 6), (30 + s_ * 15, 40 + 6), turns=4, color=B_, amp=-s_ * 1.2, lw=1.8)
    ax.text(30, 63, "Main (running) winding\nthick wire, low R", ha="center", fontsize=11, color=PH)
    ax.text(54, 40, "Starting (aux)\nwinding\nthin wire,\nhigh R", fontsize=11, color=B_, va="center")
    box(ax, 56, 4, 32, 18, "", fc="#fafafa", ec=NAVY, lw=2)
    for i, (t, c) in enumerate([("U1", PH), ("U2", PH), ("Z1", B_), ("Z2", B_)]):
        x = 60 + i * 8
        terminal(ax, x, 16, r=1)
        ax.text(x, 9, t, ha="center", fontsize=13, weight="bold", color=c)
    ax.text(72, 1, "terminal box", ha="center", fontsize=11, va="top")
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["Measure", "Typical"], ["U1–U2 (main)", "2 – 6 Ω (lower)"], ["Z1–Z2 (start)", "8 – 25 Ω (higher)"],
                ["Any coil → body", "≥ 1 MΩ (megger)"]], [0.5, 0.5], fs=14, title="Identify with multimeter",
          row_h=0.12)
    ax2.text(0, 0.45, "Old marking: M (main), S (start), C (common).\nCentrifugal switch / capacitor is in\n"
             "series with the starting winding.", transform=ax2.transAxes, fontsize=13, va="top")


@diagram("Y2-D24", "Capacitor-start induction motor – connection")
def d24(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit")
    line(ax, [(4, 60), (90, 60)], color=PH, lw=2.5)
    line(ax, [(4, 8), (90, 8)], color=NE, lw=2.5)
    ax.text(1, 60, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 8, "N", fontsize=15, weight="bold", va="center")
    box(ax, 8, 56, 14, 8, "DP switch", fc="white", fs=11, z=6)
    dot(ax, 34, 60); dot(ax, 34, 8)
    winding(ax, (34, 60), (34, 8), turns=7, color=PH, amp=1.6, lw=2.6)
    ax.text(38, 34, "Main\nwinding", fontsize=13, color=PH, va="center")
    dot(ax, 70, 60)
    capacitor(ax, (70, 60), (70, 46), plate=4, text="Cs (electrolytic,\nAC, 100–400 µF)", toff=-12)
    switch(ax, (70, 46), (70, 32), closed=True)
    ax.text(73, 39, "Centrifugal\nswitch (opens\nat ≈ 75 % speed)", fontsize=11, va="center")
    winding(ax, (70, 32), (70, 8), turns=5, color=B_, amp=1.2)
    ax.text(73, 20, "Starting\nwinding", fontsize=13, color=B_, va="center")
    dot(ax, 70, 8)
    a2 = canvas_ax(fig.add_subplot(g[1]), 60, 70, "Phase split by capacitor")
    o = (12, 30)
    arrow(a2, o, (52, 30), color="black", lw=2.5)
    a2.text(53, 30, "V", fontsize=15, va="center", weight="bold")
    arrow(a2, o, (40, 14), color=PH, lw=3)
    a2.text(41, 12, "Im (lags)", fontsize=13, color=PH)
    arrow(a2, o, (26, 56), color=B_, lw=3)
    a2.text(27, 58, "Is (leads)", fontsize=13, color=B_)
    a2.text(16, 36, "≈ 80–90°", fontsize=13)
    box(a2, 2, 0, 56, 8, "High starting torque (pumps, compressors)", fc=PALE, fs=12)


@diagram("Y2-D25", "Capacitor-run (PSC) motor with ammeters in main and auxiliary winding")
def d25(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit")
    line(ax, [(4, 60), (12, 60)], color=PH, lw=2.5)
    meter(ax, 15, 60, "A", r=2.4); ax.text(15, 64, "I (total)", ha="center", fontsize=11)
    line(ax, [(17.4, 60), (80, 60)], color=PH, lw=2.5)
    line(ax, [(4, 8), (80, 8)], color=NE, lw=2.5)
    ax.text(1, 60, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 8, "N", fontsize=15, weight="bold", va="center")
    dot(ax, 30, 60); dot(ax, 30, 8)
    meter(ax, 30, 50, "A", r=2.4); ax.text(33, 50, "Im", fontsize=12, va="center")
    line(ax, [(30, 60), (30, 52.4)], color=PH); line(ax, [(30, 47.6), (30, 42)], color=PH)
    winding(ax, (30, 42), (30, 8), turns=6, color=PH, amp=1.6, lw=2.6)
    ax.text(34, 26, "Main\nwinding", fontsize=13, color=PH, va="center")
    dot(ax, 64, 60); dot(ax, 64, 8)
    meter(ax, 64, 52, "A", r=2.4); ax.text(67, 52, "Ia", fontsize=12, va="center")
    line(ax, [(64, 60), (64, 54.4)]); line(ax, [(64, 49.6), (64, 46)])
    capacitor(ax, (64, 46), (64, 36), plate=4, text="Run capacitor\n(oil/film, e.g. 4 µF 440 V)", toff=-12)
    winding(ax, (64, 36), (64, 8), turns=5, color=B_, amp=1.2)
    ax.text(68, 22, "Auxiliary\nwinding", fontsize=13, color=B_, va="center")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Observations\n\n• Ia leads, Im lags V\n• I(total) < Im + Ia\n  (phasor sum)\n"
        "• Capacitor stays in circuit\n  – no centrifugal switch\n• Quiet, good PF; used in\n  fans, coolers, blowers\n\n"
        "Reverse: swap capacitor\nto the other winding\n(reversible PSC)", fc=PALE, fs=13)


@diagram("Y2-D26", "3-phase motor rewinding – winding data sheet and coil former")
def d26(fig):
    g = grid(fig, 1, 2, width_ratios=[1.2, 1], wspace=0.06, bottom=0.08)
    ax = fig.add_subplot(g[0])
    table(ax, [["Item", "Record (example 2 HP, 4 pole)"], ["Name plate", "415 V, 3.0 A, 1440 rpm, Δ"],
               ["No. of slots", "36"], ["Poles / phases", "4 / 3"], ["Slots per pole per phase", "36 / (4×3) = 3"],
               ["Coil pitch", "1 – 8 (short pitch)"], ["Coils per group", "3"], ["Turns per coil", "52"],
               ["Wire size", "21 SWG enamelled Cu"], ["Type of winding", "Lap, single layer / double"],
               ["Connection", "Delta, 6 leads"], ["Insulation class", "F (slot liner, wedges)"]],
          [0.45, 0.55], fs=13, title="Winding data sheet (fill BEFORE stripping)", row_h=0.08)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 75, "Adjustable coil former")
    box(ax2, 6, 30, 48, 30, "", fc="#d7ccc8", ec="#5d4037", lw=2.5, round_=False)
    for x, y in [(12, 36), (48, 36), (12, 54), (48, 54), (30, 58), (30, 32)]:
        ax2.add_patch(plt.Circle((x, y), 2, fc="#8d6e63", ec="black", zorder=4))
    from matplotlib.patches import FancyBboxPatch
    for k in range(4):
        d = k * 1.2
        ax2.add_patch(FancyBboxPatch((12 - d, 36 - d), 36 + 2 * d, 18 + 2 * d,
                                     boxstyle="round,pad=0,rounding_size=4", fill=False, ec="#b87333", lw=2, zorder=5))
    ax2.text(30, 45, "copper coil\non pins", ha="center", va="center", fontsize=12, color="#6d4c41", zorder=6)
    arrow(ax2, (12, 26), (48, 26), both=True, color=SAFFRON)
    ax2.text(30, 22, "span = coil pitch (measure old coil)", ha="center", fontsize=11, color=SAFFRON)
    ax2.text(30, 12, "Wind the required turns, tie the coil at\n4 places, then remove from former.",
             ha="center", fontsize=12)


@diagram("Y2-D30", "Single-phase concentric winding – main and starting (developed, 4 pole, 24 slots)")
def d30(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.12)[0]), 150, 84)
    S, dx, x0 = 24, 5.8, 8
    ys0, ys1 = 32, 54
    for i in range(S):
        x = x0 + i * dx
        ax.add_patch(plt.Rectangle((x - 1.4, ys0), 2.8, ys1 - ys0, fc="#eeeeee", ec="#bdbdbd", lw=0.8, zorder=1))
        ax.text(x, ys0 - 1, str(i + 1), ha="center", fontsize=10, va="top")

    def group(first, spans, col, top0, bot0, side, lw):
        c = first + (spans[0]) / 2
        for k, sp in enumerate(spans):
            a = x0 + (c - sp / 2) * dx + side
            b = x0 + (c + sp / 2) * dx + side
            yt, yb = top0 - k * 3, bot0 + k * 3
            line(ax, [(a, yb), (a, yt), (b, yt), (b, yb), (a, yb)], color=col, lw=lw)
        return x0 + c * dx

    for p in range(4):
        xc = group(p * 6, [5, 3], PH, 66, 20, -0.6, 2.6)
        ax.text(xc, 70, "N" if p % 2 == 0 else "S", ha="center", fontsize=15, weight="bold", color=PH)
        if p < 3:
            group(p * 6 + 3, [5, 3], B_, 60, 26, 0.6, 1.7)
    ax.text(x0 + 21 * dx, 76, "4th starting group\nwraps round to slots 22–3", ha="center", fontsize=10, color=B_)
    box(ax, 4, 1, 70, 12, "Main winding (red, thick): 4 groups, coils 1–6 & 2–5\nadjacent groups joined for alternate N–S poles",
        fc="#ffebee", fs=11)
    box(ax, 78, 1, 68, 12, "Starting winding (blue, thin): same groups shifted\nby 3 slots = 90° electrical; fits in the same slots",
        fc="#e3f2fd", fs=11)
    footer(fig, "Concentric coils of one group share the same centre (pole axis); main winding goes in first (bottom of slot).")


@diagram("Y2-D31", "Universal motor – reversing connections")
def d31(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.08)
    for k, (ttl, rev) in enumerate([("Forward", False), ("Reverse – armature leads interchanged", True)]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 70, ttl)
        line(ax, [(4, 56), (14, 56)], color=PH, lw=2.5)
        ax.text(1, 56, "L", fontsize=15, weight="bold", color=PH, va="center")
        winding(ax, (14, 56), (34, 56), turns=4, color="#6d4c41", amp=1.6, lw=2.6)
        ax.text(24, 61, "Field F1–F2", ha="center", fontsize=12)
        from y2_a import armature
        top, bot = armature(ax, 46, 40, r=6, text="A")
        ax.text(50, 49, "A2" if rev else "A1", fontsize=13, weight="bold")
        ax.text(50, 29, "A1" if rev else "A2", fontsize=13, weight="bold")
        line(ax, [(34, 56), (46, 56), top], color=PH, lw=2.2)
        line(ax, [bot, (46, 14), (4, 14)], color=NE, lw=2.2)
        winding(ax, (20, 14), (34, 14), turns=3, color="#6d4c41", amp=1.4, lw=2.6)
        ax.text(27, 9, "Field F3–F4", ha="center", fontsize=12)
        ax.text(1, 14, "N", fontsize=15, weight="bold", va="center")
        from matplotlib.patches import FancyArrowPatch
        ax.add_patch(FancyArrowPatch((58, 48), (58, 32), connectionstyle=f"arc3,rad={-0.6 if not rev else 0.6}",
                                     arrowstyle="-|>", mutation_scale=22, lw=2.5, color=GREEN))
        ax.text(64, 40, "CW" if not rev else "CCW", fontsize=14, color=GREEN, weight="bold", va="center")
    footer(fig, "Reverse current in EITHER armature OR field (not both). Reversing both leaves direction unchanged.")


@diagram("Y2-D32", "Alternator terminal box – stator U V W and field F1 F2")
def d32(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 75, "Windings")
    cx, cy = 22, 44
    for i, a in enumerate([90, 210, 330]):
        t = np.radians(a)
        e = (cx + 13 * np.cos(t), cy + 13 * np.sin(t))
        winding(ax, (cx, cy), e, turns=3, color=LC[i], amp=1)
        ax.text(e[0] + 2.5 * np.cos(t), e[1] + 2.5 * np.sin(t), "UVW"[i], ha="center", va="center",
                fontsize=13, weight="bold")
    dot(ax, cx, cy)
    ax.text(cx + 1.5, cy - 3, "N", fontsize=12)
    ax.text(cx, 24, "Stator (armature) –\n3-phase AC output", ha="center", fontsize=12, va="top")
    ax.add_patch(plt.Circle((54, 44), 8, fc="#eceff1", ec="black", lw=2))
    ax.add_patch(plt.Rectangle((50, 40), 8, 8, fc="#ef9a9a", ec="black"))
    ax.text(54, 44, "N S", ha="center", va="center", fontsize=11, weight="bold")
    winding(ax, (48, 60), (60, 60), turns=4, color="#6d4c41", amp=1.4)
    ax.text(54, 65, "Rotor field F1–F2\n(DC via slip rings)", ha="center", fontsize=11)
    ax.text(54, 24, "Rotor (field)", ha="center", fontsize=12, va="top")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 70, 75, "Terminal box")
    box(ax2, 6, 26, 58, 34, "", fc="#fafafa", ec=NAVY, lw=2.5)
    for i, t in enumerate(["U", "V", "W", "N"]):
        terminal(ax2, 14 + i * 12, 50, r=1.4)
        ax2.text(14 + i * 12, 54.5, t, ha="center", fontsize=15, weight="bold", color=(LC + [NE])[i])
    for i, t in enumerate(["F1 (+)", "F2 (−)"]):
        terminal(ax2, 24 + i * 22, 34, r=1.4)
        ax2.text(24 + i * 22, 29, t, ha="center", fontsize=14, weight="bold", va="top", color="#6d4c41")
    ax2.text(35, 42, "DC excitation", ha="center", fontsize=11, color="#6d4c41")
    box(ax2, 4, 2, 62, 16, "Older plates: U1-U2, V1-V2, W1-W2 (6 leads)\nfor star / delta. Field: F1-F2 or J-K.",
        fc=PALE, fs=12)


@diagram("Y2-D33", "Alternator driven by a DC motor, with field excitation")
def d33(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    from y2_a import armature, rheostat, dc_supply
    dc_supply(ax, 8, 66, 20)
    box(ax, 14, 61, 14, 10, "Starter", fc="#fff3e0", fs=11, z=6)
    line(ax, [(28, 66), (40, 66), (40, 52)], color="#c62828")
    top, bot = armature(ax, 40, 44, r=6, text="M")
    line(ax, [bot, (40, 20), (14, 20)])
    line(ax, [(21, 61), (21, 56)], color=B_)
    rheostat(ax, (21, 56), (21, 46), text="Rf", toff=-3)
    winding(ax, (21, 46), (21, 26), turns=5, color=B_)
    line(ax, [(21, 26), (21, 20)], color=B_)
    dot(ax, 21, 20)
    ax.text(10, 36, "Motor\nfield\n(speed\ncontrol)", fontsize=10, ha="center", color=B_)
    line(ax, [(46, 44), (64, 44)], lw=6, color="#757575")
    ax.text(55, 47, "coupling", ha="center", fontsize=11)
    ax.add_patch(plt.Circle((74, 44), 10, fc="#e8f5e9", ec="black", lw=2.2))
    ax.text(74, 44, "ALT\n3~", ha="center", va="center", fontsize=14, weight="bold")
    for i in range(3):
        line(ax, [(80, 50 - i * 6), (100, 50 - i * 6)], color=LC[i], lw=2.4)
    box(ax, 100, 34, 10, 22, "TPIC\nswitch", fc="white", fs=10, z=6)
    for i in range(3):
        line(ax, [(110, 50 - i * 6), (128, 50 - i * 6)], color=LC[i], lw=2.4)
    meter(ax, 118, 58, "V", r=2.4)
    line(ax, [(118, 55.6), (118, 50)], lw=1.5); dot(ax, 118, 50)
    meter(ax, 124, 60, "Hz", r=2.6, fs=10)
    line(ax, [(124, 57.4), (124, 44)], lw=1.5); dot(ax, 124, 44)
    box(ax, 128, 30, 18, 26, "3-ph\nLOAD\n(lamp\nbank)", fc=PALE, fs=12)
    line(ax, [(71, 34.5), (71, 20)], color="#6d4c41", lw=2)
    line(ax, [(77, 34.5), (77, 12)], color="#6d4c41", lw=2)
    ax.text(69, 30, "F1", fontsize=12, weight="bold", ha="right")
    ax.text(79, 30, "F2", fontsize=12, weight="bold")
    line(ax, [(71, 20), (80, 20)], color="#6d4c41", lw=2)
    rheostat(ax, (80, 20), (94, 20), text="Field rheostat")
    line(ax, [(94, 20), (100, 20)], color="#6d4c41", lw=2)
    meter(ax, 102.4, 20, "A", r=2.4)
    line(ax, [(104.8, 20), (112, 20)], color="#c62828", lw=2)
    line(ax, [(77, 12), (112, 12)], color="black", lw=2)
    box(ax, 112, 9, 16, 14, "DC\n220 V", fc="#fff3e0", fs=12, z=6)
    ax.text(110, 21.5, "+", fontsize=14, color="#c62828", weight="bold", ha="right")
    ax.text(110, 13.5, "−", fontsize=14, weight="bold", ha="right")
    ax.text(95, 6, "Alternator excitation (field F1–F2)", fontsize=11, color="#6d4c41", ha="center")
    footer(fig, "Run the DC motor at synchronous speed (f = PN/120 = 50 Hz), then raise alternator field till rated voltage.")


@diagram("Y2-D34", "Alternator load test and voltage regulation")
def d34(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.08, bottom=0.1)
    a = graph(fig.add_subplot(g[0]), "Terminal voltage vs load (constant speed & field)", "Load current I (% of rated)",
              "Terminal voltage V (V)")
    I = np.linspace(0, 120, 100)
    a.plot(I, 440 - 0.25 * I, color=GREEN, lw=3, label="Unity PF")
    a.plot(I, 440 - 0.75 * I, color=PH, lw=3, label="0.8 lagging PF")
    a.plot(I, 440 + 0.3 * I, color=B_, lw=3, label="0.8 leading PF")
    a.axhline(415, color="#9e9e9e", ls="--")
    a.text(2, 418, "rated V = 415 V", fontsize=12, color="#616161")
    a.legend(fontsize=13)
    a.set_ylim(320, 500)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 34, 56, 32, "Regulation\n\n% Reg = (E0 − V) / V × 100\n\nE0 = no-load voltage\nV = full-load voltage",
        fc=PALE, fs=14)
    box(ax2, 2, 2, 56, 28, "• Lagging load → voltage falls\n  (positive regulation)\n• Leading load → voltage rises\n"
        "  (negative regulation)\n• Keep speed constant (50 Hz)", fc=LIGHT, fs=13)


@diagram("Y2-D35", "Synchronous motor V-curves")
def d35(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.08, bottom=0.1)
    a = graph(fig.add_subplot(g[0]), "Armature current vs field current", "Field current If (A)",
              "Armature current Ia (A)")
    If = np.linspace(0.3, 2.2, 200)
    mins = []
    for load, c, base in [("No load", NAVY, 1.0), ("Half load", GREEN, 1.15), ("Full load", PH, 1.3)]:
        m = 1.0 + 0.12 * (base - 1) * 4
        imin = {"No load": 0.6, "Half load": 4.5, "Full load": 9}[load]
        Ia = np.sqrt(imin ** 2 + (9 * (If - base)) ** 2)
        a.plot(If, Ia, color=c, lw=3, label=load)
        mins.append((base, imin))
    xs, ys = zip(*mins)
    a.plot(xs, ys, "--", color=SAFFRON, lw=2)
    a.text(xs[-1] + 0.03, ys[-1] - 1.6, "unity PF\n(minimum Ia)", color=SAFFRON, fontsize=12)
    a.text(0.45, 13, "Under-excited\n(lagging PF)", fontsize=13, color="#616161")
    a.text(1.75, 13, "Over-excited\n(leading PF)", fontsize=13, color="#616161")
    a.legend(fontsize=12, loc="upper center")
    a.set_ylim(0, 18)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Test\n\n• Run motor at constant load\n• Vary field current If\n• Note armature current Ia\n\n"
        "Over-excited motor draws\nleading current → used as a\nsynchronous condenser for\npower-factor correction.",
        fc=PALE, fs=13)
