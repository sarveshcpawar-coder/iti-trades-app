"""Year 2 – control panels, drives (Y2-D48 to Y2-D58)."""
import numpy as np
import matplotlib.pyplot as plt

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram, grid, footer, canvas_ax,
                    box, arrow, line, dot, table, flow, meter, lamp, resistor, capacitor)
from ctrl import rails, rung, hold, no, nc, lines3, contacts3, olr3, fuses3, motor3, LC
from y2_c import diode, ground


def par(ax, x0, x1, y, dy, text, pb=False):
    """Parallel NO contact (push-button if pb) bridging x0..x1, dy below the rung."""
    line(ax, [(x0, y), (x0, y - dy)])
    line(ax, [(x1, y), (x1, y - dy)])
    no(ax, x0, y - dy, text, w=x1 - x0, pb=pb)
    dot(ax, x0, y, r=0.45)
    dot(ax, x1, y, r=0.45)


def drop(ax, x, y0, y1):
    line(ax, [(x, y0), (x, y1)])
    dot(ax, x, y0, r=0.45)


def rev_power(ax, x0, s, ytop, kx, names=("KM1 (F)", "KM2 (R)"), h=7):
    """Forward / reverse contactor pair. KM2 swaps L1 and L3. Returns y below the re-join."""
    yt = ytop
    for i in range(3):
        dot(ax, x0 + i * s, yt - i * 1.5)
        line(ax, [(x0 + i * s, yt - i * 1.5), (kx + i * s, yt - i * 1.5), (kx + i * s, yt - 6)], color=LC[i],
             lw=1.8)
    lines3(ax, x0, s, yt, yt - 6, labels=None)
    contacts3(ax, x0, s, yt - 6, "", h=h)
    contacts3(ax, kx, s, yt - 6, "", h=h)
    ax.text(x0 + s, yt - 6 - h - 1.8, names[0], ha="center", fontsize=12, weight="bold", va="top")
    ax.text(kx + s, yt - 6 - h - 1.8, names[1], ha="center", fontsize=12, weight="bold", va="top")
    yb = yt - 6 - h
    tgt = [2, 1, 0]
    yj = yb - 6
    for i in range(3):
        xk = kx + i * s
        yy = yj - i * 1.5
        line(ax, [(xk, yb), (xk, yy), (x0 + tgt[i] * s, yy)], color=LC[i], lw=1.6)
        dot(ax, x0 + tgt[i] * s, yy, color=LC[tgt[i]])
    lines3(ax, x0, s, yb, yj - 4, labels=None)
    return yj - 4


@diagram("Y2-D48", "Control cabinet – layout of components (back plate and door)")
def d48(fig):
    g = grid(fig, 1, 2, width_ratios=[1.35, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 90, 84, "Back plate (mounting plate)")
    box(ax, 4, 2, 82, 78, "", fc="#eceff1", ec="#455a64", lw=3, round_=False)
    duct = dict(fc="#b0bec5", ec="#607d8b", fs=10, round_=False, lw=1.2, z=3)
    for y in (70, 47, 24):
        box(ax, 8, y, 74, 4, "wiring duct", **duct)
    box(ax, 8, 6, 4, 64, "", **duct); box(ax, 78, 6, 4, 64, "", **duct)

    def rail(y):
        box(ax, 14, y + 4, 62, 1.6, "", fc="#9e9e9e", ec="#616161", round_=False, lw=1, z=3)

    rail(56)
    items = [("MCCB /\nMCB 3P", 16, 12, "#ffffff"), ("MCB 2P\ncontrol", 30, 8, "#ffffff"),
             ("SMPS /\ntransf.", 40, 9, "#e3f2fd"), ("Timer\nKT", 51, 7, "#fff8e1"), ("Phase\nfail", 60, 7, "#fff8e1"),
             ("Fuses", 69, 6, "white")]
    for t, x, w, c in items:
        box(ax, x, 53, w, 15, t, fc=c, ec=NAVY, fs=9, round_=False, z=5)
    rail(33)
    for k, t in enumerate(["KM1", "KM2", "KM3"]):
        box(ax, 16 + k * 14, 30, 12, 15, t + "\ncontactor", fc="white", ec=NAVY, fs=9, round_=False, z=5)
    box(ax, 58, 30, 16, 15, "OLR\n(on KM1)", fc="#ffccbc", ec=NAVY, fs=9, round_=False, z=5)
    rail(10)
    for k in range(14):
        box(ax, 15 + k * 4.4, 9, 3.8, 10, str(k + 1), fc="#c8e6c9" if k < 4 else "#e0e0e0", ec="#455a64", fs=8,
            round_=False, lw=1, z=5)
    ax.text(45, 7, "Terminal strip X1 (power | control) – all outgoing cables", ha="center", fontsize=10,
            va="top")
    ax.text(84, 40, "earth bar", rotation=90, fontsize=10, color=GREEN, va="center")
    line(ax, [(85.5, 10), (85.5, 66)], color=GREEN, lw=4)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 84, "Door (front)")
    box(ax2, 4, 2, 52, 78, "", fc="#eceff1", ec="#455a64", lw=3, round_=False)
    for k, l in enumerate(["A", "V"]):
        box(ax2, 10 + k * 22, 56, 16, 16, "", fc="white", ec="black", round_=False, z=4)
        ax2.text(18 + k * 22, 64, l, ha="center", va="center", fontsize=18, weight="bold", zorder=6)
    ax2.text(30, 52, "meters with selector switches below", ha="center", fontsize=9)
    for k, c in enumerate([R_, Y_, B_]):
        ax2.add_patch(plt.Circle((14 + k * 8, 44), 2.4, fc=c, ec="black", zorder=4))
    ax2.text(46, 44, "phase\nindicators", fontsize=9, ha="center", va="center")
    for k, (c, t) in enumerate([("#2e7d32", "START\nS1"), ("#c62828", "STOP\nS0"), ("#f9a825", "TRIP")]):
        ax2.add_patch(plt.Circle((14 + k * 15, 30), 3.4, fc=c, ec="black", lw=2, zorder=4))
        ax2.text(14 + k * 15, 24.5, t, ha="center", va="top", fontsize=10)
    ax2.add_patch(plt.Circle((30, 11), 5, fc="#d32f2f", ec="black", lw=2.5, zorder=4))
    ax2.add_patch(plt.Circle((30, 11), 7, fc="#fdd835", ec="black", lw=1.5, zorder=3))
    ax2.text(44, 11, "Emergency\nstop", fontsize=10, va="center")
    footer(fig, "Power flows top → bottom; keep 30–50 mm between devices and duct; heat-producing items at the top; "
                "earth every metal part.")


@diagram("Y2-D49", "Local and remote control of a motor (DOL) – two stations")
def d49(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.5], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 80, "Stations and cable")
    box(ax, 4, 40, 22, 30, "LOCAL\n(on panel)", fc=LIGHT, fs=12)
    box(ax, 36, 40, 20, 30, "REMOTE\nstation", fc="#fff3e0", fs=12)
    for bx in (15, 46):
        for k, (c, t) in enumerate([("#c62828", "STOP"), ("#2e7d32", "START")]):
            ax.add_patch(plt.Circle((bx - 4 + k * 8, 47), 2.6, fc=c, ec="black", zorder=4))
    for k in range(3):
        line(ax, [(26, 60 - k * 4), (36, 60 - k * 4)], lw=2, color=["#795548", "#212121", "#9e9e9e"][k])
        ax.text(31, 61 - k * 4, str(k + 1), ha="center", fontsize=9)
    ax.text(31, 74, "3-core control cable\n(1, 2, 3)", ha="center", fontsize=11)
    box(ax, 4, 4, 52, 28, "Rule:\nAll STOP buttons in SERIES\n(any one stops the motor)\n\n"
        "All START buttons in PARALLEL\n(any one starts the motor)", fc=PALE, fs=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 92, 80, "Control circuit")
    rails(ax2, 4, 88, 72, 20)
    y = 62
    xs = rung(ax2, 4, 88, y, [("nc", "F2 OLR"), ("pbnc", "S0 local\nstop"), ("pbnc", "S0R remote\nstop"),
                              ("pbno", "S1 local\nstart"), ("wire", 6), ("coil", "KM")])
    par(ax2, xs[3], xs[4], y, 10, "S1R remote\nstart", pb=True)
    par(ax2, xs[3], xs[4], y, 20, "KM hold-on")
    line(ax2, [(xs[3], y - 10), (xs[3], y - 20)]); line(ax2, [(xs[4], y - 10), (xs[4], y - 20)])
    ax2.text(46, 26, "Wires 1–2–3 go to the remote station: 1→2 = remote stop, 2→3 = remote start.",
             ha="center", fontsize=11, va="top")
    box(ax2, 4, 2, 84, 12, "Test: start from local, stop from remote; start from remote, stop from local.\n"
        "Also check OLR trip stops the motor from both stations.", fc=PALE, fs=11)


@diagram("Y2-D50", "Forward-reverse starter with interlock – power and control circuit")
def d50(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.35], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 82, "Power circuit")
    x0, s = 8, 7
    lines3(ax, x0, s, 78, 72)
    fuses3(ax, x0, s, 72, "F1")
    lines3(ax, x0, s, 68, 64, labels=None)
    yb = rev_power(ax, x0, s, 64, 34)
    ax.text(36, 34, "KM2 swaps\nL1 ↔ L3", fontsize=11, va="top")
    olr3(ax, x0, s, yb, "F2 OLR", h=5)
    lines3(ax, x0, s, yb - 5, yb - 9, labels=None)
    motor3(ax, x0 + s, yb - 15, r=6)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 90, 82, "Control circuit")
    rails(ax2, 3, 87, 76, 24)
    y1 = 68
    xs = rung(ax2, 3, 87, y1, [("nc", "F2"), ("pbnc", "S0 Stop"), ("pbno", "S1 FWD"), ("nc", "S2"),
                               ("nc", "KM2"), ("coil", "KM1")])
    hold(ax2, xs[2], xs[3], y1, 7, "KM1")
    y2 = 50
    drop(ax2, xs[2], y1, y2)
    xs2 = rung(ax2, xs[2], 87, y2, [("pbno", "S2 REV"), ("nc", "S1"), ("nc", "KM1"), ("coil", "KM2")])
    hold(ax2, xs2[0], xs2[1], y2, 7, "KM2")
    ax2.text(xs[4] + 4.5, y1 + 4.2, "electrical\ninterlock", ha="center", fontsize=9, color=PH)
    ax2.text(xs[3] + 4.5, y1 + 4.2, "push-button\ninterlock", ha="center", fontsize=9, color=B_)
    box(ax2, 3, 2, 84, 16, "KM1 NC in KM2 coil circuit and KM2 NC in KM1 coil circuit stop both contactors closing\n"
        "together (that would short L1–L3). Press STOP before reversing a running motor\n"
        "(unless push-button interlock is fitted).", fc=PALE, fs=11)


@diagram("Y2-D51", "Automatic star-delta starter with forward / reverse – power and control")
def d51(fig):
    from y1_b import terminal
    g = grid(fig, 1, 2, width_ratios=[1.05, 1.4], wspace=0.03, bottom=0.06)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 86, "Power circuit")
    x0, s = 8, 6
    lines3(ax, x0, s, 83, 79)
    fuses3(ax, x0, s, 79, "F1")
    lines3(ax, x0, s, 75, 73, labels=None)
    yb = rev_power(ax, x0, s, 73, 32, names=("KF", "KR"), h=6)
    olr3(ax, x0, s, yb, "F2", h=4)
    y = yb - 4
    lines3(ax, x0, s, y, y - 8, labels=None)
    kx = 46
    for i in range(3):
        dot(ax, x0 + i * s, y - 2 - i * 1.5)
        line(ax, [(x0 + i * s, y - 2 - i * 1.5), (kx + i * s, y - 2 - i * 1.5), (kx + i * s, y - 5)],
             color=LC[i], lw=1.6)
    contacts3(ax, kx, s, y - 5, "", h=6)
    ax.text(kx + 2 * s + 1.5, y - 8, "KΔ", fontsize=12, weight="bold", va="center")
    ym = y - 8
    box(ax, 3, ym - 15, 22, 15, "", fc="#fafafa", ec=NAVY, lw=2)
    ax.text(14, ym - 7.5, "MOTOR", ha="center", fontsize=10, color=NAVY, weight="bold")
    for i, (t1, t2) in enumerate([("U1", "U2"), ("V1", "V2"), ("W1", "W2")]):
        xx = x0 + i * s
        terminal(ax, xx, ym - 1.5, r=0.8); terminal(ax, xx, ym - 13.5, r=0.8)
        ax.text(xx + 1.1, ym - 3.8, t1, fontsize=9); ax.text(xx + 1.1, ym - 12.6, t2, fontsize=9)
        line(ax, [(xx, ym - 14.3), (xx, ym - 18)], color="#555", lw=2)
    contacts3(ax, x0, s, ym - 18, "", h=6)
    ax.text(x0 + 2 * s + 1.5, ym - 21, "KY", fontsize=12, weight="bold", va="center")
    line(ax, [(x0, ym - 24), (x0 + 2 * s, ym - 24)], lw=3)
    tgt = [2, 0, 1]
    for i in range(3):
        xk = kx + i * s
        yy = ym - 16 - i * 1.4
        line(ax, [(xk, y - 11), (xk, yy), (x0 + tgt[i] * s, yy)], color=LC[i], lw=1.4)
        dot(ax, x0 + tgt[i] * s, yy, color=LC[i])
    ax.text(kx - 2, ym - 23, "KΔ: L1→W2, L2→U2, L3→V2", fontsize=9, va="top")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 96, 86, "Control circuit")
    rails(ax2, 3, 93, 80, 10)
    y1 = 74
    xs = rung(ax2, 3, 93, y1, [("nc", "F2"), ("pbnc", "S0 Stop"), ("pbno", "S1 FWD"), ("nc", "KR"),
                               ("coil", "KF")])
    hold(ax2, xs[2], xs[3], y1, 6, "KF")
    y2 = 61
    drop(ax2, xs[2], y1, y2)
    xs2 = rung(ax2, xs[2], 93, y2, [("pbno", "S2 REV"), ("nc", "KF"), ("coil", "KR")])
    hold(ax2, xs2[0], xs2[1], y2, 6, "KR")
    # star-delta part runs when KF or KR is on
    y3 = 47
    drop(ax2, xs[2], y2, y3)
    xa = rung(ax2, xs[2], 93, y3, [("no", "KF"), ("wire", 2)])
    par(ax2, xa[0], xa[1], y3, 6, "KR")
    node = xa[2]
    for y, items in [(y3, [("tcoil", "KT")]),
                     (31, [("tnc", "KT (delay\nopen)"), ("nc", "KΔ"), ("coil", "KY")]),
                     (19, [("tno", "KT (delay\nclose)"), ("nc", "KY"), ("coil", "KΔ")])]:
        if y != y3:
            drop(ax2, node, y3, y)
        rung(ax2, node, 93, y, items if items[0][0] != "tcoil" else [("wire", 3)] + items)
    box(ax2, 3, 0, 90, 7, "Choose direction (KF or KR) → motor starts in STAR (KY) → after KT time, changes to DELTA (KΔ).",
        fc=PALE, fs=10)


@diagram("Y2-D52", "Sequential control of three motors (M1 → M2 → M3)")
def d52(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.6], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 80, "Example: conveyor line")
    for k, t in enumerate(["M1\nconveyor 3\n(delivery)", "M2\nconveyor 2", "M3\nconveyor 1\n(feed)"]):
        box(ax, 6, 58 - k * 20, 48, 14, t, fc=[LIGHT, "#e8f5e9", "#fff3e0"][k], fs=12)
        if k < 2:
            arrow(ax, (30, 58 - k * 20), (30, 52 - k * 20), color=SAFFRON, lw=3)
    ax.text(30, 10, "Start order M1 → M2 → M3\n(stop in reverse or all at once)\n"
            "so material never piles up.", ha="center", fontsize=12, va="center")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 100, 80, "Control circuit")
    rails(ax2, 3, 97, 74, 16)
    y1 = 66
    xs = rung(ax2, 3, 97, y1, [("nc", "F2x\nall OLRs"), ("pbnc", "S0\nStop all"), ("pbno", "S1 M1"),
                               ("coil", "KM1")])
    hold(ax2, xs[2], xs[3], y1, 7, "KM1")
    node = xs[2]
    for k, (y, prev) in enumerate([(50, "KM1"), (34, "KM2")]):
        drop(ax2, node, y1 if k == 0 else 50, y)
        xx = rung(ax2, node, 97, y, [("no", prev + "\n(permit)"), ("pbno", f"S{k + 2} M{k + 2}"),
                                     ("coil", f"KM{k + 2}")])
        hold(ax2, xx[1], xx[2], y, 7, f"KM{k + 2}")
    box(ax2, 3, 2, 94, 10, "KM2 cannot start until KM1 is ON (KM1 NO in series); KM3 needs KM2.\n"
        "For automatic sequence replace S2/S3 with on-delay timer contacts.", fc=PALE, fs=11)


@diagram("Y2-D54", "Meters, CTs and sensors in a control panel")
def d54(fig):
    g = grid(fig, 1, 3, width_ratios=[1.1, 1, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 80, "CT + ammeter selector switch")
    for i in range(3):
        x = 12 + i * 12
        line(ax, [(x, 74), (x, 30)], color=LC[i], lw=3)
        ax.text(x, 75.5, ["L1", "L2", "L3"][i], ha="center", fontsize=12, weight="bold", color=LC[i])
        ax.add_patch(plt.Circle((x, 60), 3, fill=False, ec="black", lw=2.5, zorder=5))
        ax.text(x - 3.6, 65, f"CT{i + 1}", fontsize=10, ha="right")
        line(ax, [(x + 3, 61), (x + 6, 61), (x + 6, 48 - i * 2)], lw=1.4)
        ax.text(x + 4, 62.5, "S1", fontsize=8)
        line(ax, [(x - 2.1, 57.9), (x - 2.1, 56)], lw=1.4)
    box(ax, 12, 30, 34, 12, "Ammeter selector\nswitch (R–Y–B–OFF)", fc="#fff3e0", fs=11, z=6)
    for i in range(3):
        line(ax, [(18 + i * 12, 48 - i * 2), (18 + i * 12, 42)], lw=1.4)
    line(ax, [(29, 30), (29, 22)], lw=1.6)
    meter(ax, 29, 19, "A", r=3)
    line(ax, [(29, 16), (29, 12), (52, 12), (52, 56), (9.9, 56)], lw=1.4)
    ax.text(10, 54.5, "S2", fontsize=8, va="top")
    ax.text(53, 34, "S2 common", rotation=90, fontsize=9, va="center")
    ground(ax, 52, 10)
    box(ax, 2, 0, 56, 9, "CT 100/5 A, ammeter 0–100 A.\nNever open a live CT secondary!", fc=PALE, fs=9)
    a2 = canvas_ax(fig.add_subplot(g[1]), 56, 80, "Voltmeter + selector")
    for i in range(3):
        x = 10 + i * 10
        line(a2, [(x, 74), (x, 62)], color=LC[i], lw=3)
        box(a2, x - 1, 54, 2, 8, "", fc="white", round_=False, lw=1.5, z=6)
        line(a2, [(x, 54), (x, 46)], lw=1.4)
        a2.text(x, 75.5, ["L1", "L2", "L3"][i], ha="center", fontsize=12, weight="bold", color=LC[i])
    a2.text(36, 58, "control\nfuses 2 A", fontsize=10, va="center")
    box(a2, 6, 34, 30, 12, "Voltmeter selector\n(RY–YB–BR–OFF)", fc="#fff3e0", fs=11, z=6)
    line(a2, [(16, 34), (16, 26)], lw=1.4); line(a2, [(26, 34), (26, 26)], lw=1.4)
    meter(a2, 21, 22, "V", r=3.2)
    line(a2, [(16, 26), (18.6, 23.6)], lw=1.4); line(a2, [(26, 26), (23.4, 23.6)], lw=1.4)
    a2.text(28, 12, "0–500 V voltmeter reads\nline voltage of the\nselected pair", ha="center", fontsize=11,
            va="top")
    a3 = canvas_ax(fig.add_subplot(g[2]), 56, 80, "3-wire PNP proximity sensor")
    a3.add_patch(plt.Rectangle((4, 50), 18, 8, fc="#90a4ae", ec="black", lw=2))
    a3.add_patch(plt.Rectangle((2, 49), 3, 10, fc="#ffb300", ec="black", lw=1.5))
    a3.text(13, 54, "sensor", ha="center", va="center", fontsize=11)
    a3.text(2, 62, "target\n(metal)", fontsize=10)
    line(a3, [(22, 56), (28, 56), (28, 68), (54, 68)], color="#795548", lw=2.4)
    a3.text(30, 69.5, "Brown: +24 V DC", fontsize=11, color="#795548")
    line(a3, [(22, 54), (36, 54)], color="#212121", lw=2.4)
    a3.text(23, 55.5, "Black: out", fontsize=9)
    line(a3, [(22, 52), (28, 52), (28, 38), (54, 38)], color="#1565c0", lw=2.4)
    a3.text(30, 34.5, "Blue: 0 V", fontsize=11, color="#1565c0")
    box(a3, 36, 48, 16, 12, "Relay coil /\nPLC input", fc="white", fs=10, z=6)
    line(a3, [(44, 48), (44, 38)], lw=2)
    dot(a3, 44, 38)
    box(a3, 2, 2, 52, 26, "PNP: output switches +24 V to load\n(load to 0 V).\nNPN: output switches 0 V\n"
        "(load to +24 V).\nCheck sensing distance\nand LED on sensor.", fc=PALE, fs=11)


@diagram("Y2-D55", "Control panel testing – cold test and hot test")
def d55(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 84, "Test sequence")
    steps = [("1. Visual check", "tight terminals, ferrules, earth", LIGHT),
             ("2. Cold test (power OFF)", "continuity / Ω with multimeter", "#e3f2fd"),
             ("3. Insulation test", "500 V megger ≥ 1 MΩ", "#e3f2fd"),
             ("4. Hot test – control only", "power fuses out, motor off", "#fff3e0"),
             ("5. Hot test – full load", "motor on, check current & direction", "#ffebee")]
    for k, (t, sub, c) in enumerate(steps):
        y = 70 - k * 15
        box(ax, 6, y, 48, 11, f"{t}\n{sub}", fc=c, fs=12)
        if k < 4:
            arrow(ax, (30, y), (30, y - 4), color=NAVY, lw=2.5)
    a2 = fig.add_subplot(g[1])
    table(a2, [["Cold test (meter on Ω, panel dead)", "Expected"],
               ["Across control L–N terminals", "open (∞)"], ["… press S1 (start)", "coil resistance (100–600 Ω)"],
               ["… press S1 and S0 together", "open (stop breaks circuit)"],
               ["… push KM1 in by hand", "coil Ω (hold-on path OK)"], ["Main contact L1–U1 (KM pressed)", "≈ 0 Ω"],
               ["Hot test", "Expected"], ["Start / stop each button", "contactor picks / drops"],
               ["Interlock (F + R together)", "second one will not pick"], ["Timer", "changes over at set time"],
               ["Trip OLR (test button)", "motor stops, TRIP lamp"]], [0.58, 0.42], fs=12, row_h=0.085)
    for i in (6,):
        a2.add_patch(plt.Rectangle((0, 1 - (i + 1) * 0.085), 1, 0.085, fc=NAVY, transform=a2.transAxes, zorder=3))
        a2.text(0.012, 1 - (i + 0.5) * 0.085, "Hot test (supply ON, careful)", color="white", weight="bold",
                fontsize=12, va="center", transform=a2.transAxes, zorder=4)
        a2.text(0.592, 1 - (i + 0.5) * 0.085, "Expected", color="white", weight="bold", fontsize=12,
                va="center", transform=a2.transAxes, zorder=4)


def scr_bridge(ax, x, y, w=20, h=16):
    """Six-pulse thyristor bridge drawn in a box; returns (+, −) output points."""
    box(ax, x, y, w, h, "", fc="white", ec=NAVY, lw=1.6)
    for k in range(3):
        xx = x + 4 + k * 6
        diode(ax, (xx, y + 2), (xx, y + h / 2 - 0.5), size=1.1)
        diode(ax, (xx, y + h / 2 + 0.5), (xx, y + h - 2), size=1.1)
        line(ax, [(xx, y + h / 2 - 0.5), (xx, y + h / 2 + 0.5)], lw=1.5)
        line(ax, [(xx + 0.5, y + 4.6), (xx + 1.4, y + 4.0)], lw=1.2)
        line(ax, [(xx + 0.5, y + h - 4.4), (xx + 1.4, y + h - 5.0)], lw=1.2)
    line(ax, [(x + 4, y + h - 2), (x + 16, y + h - 2)], lw=1.5)
    line(ax, [(x + 4, y + 2), (x + 16, y + 2)], lw=1.5)
    return (x + w, y + h - 2), (x + w, y + 2)


@diagram("Y2-D56", "DC drive (thyristor converter) – speed control and reversal of a DC shunt motor")
def d56(fig):
    from y2_a import armature
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 156, 80)
    for i in range(3):
        line(ax, [(2, 60 - i * 3), (22, 60 - i * 3)], color=LC[i], lw=2.4)
        ax.text(1, 60 - i * 3, ["L1", "L2", "L3"][i], fontsize=10, ha="right", va="center", color=LC[i])
    box(ax, 10, 50, 7, 14, "MCB", fc="white", fs=10, z=6)
    box(ax, 22, 14, 64, 58, "", fc="#f5f9ff", ec=NAVY, lw=2.5)
    ax.text(54, 68.5, "DC DRIVE", ha="center", fontsize=15, weight="bold", color=NAVY)
    pos, neg = scr_bridge(ax, 26, 44, w=22, h=18)
    ax.text(37, 41.5, "Armature converter\n(6 thyristors)", ha="center", fontsize=10, va="top")
    box(ax, 56, 32, 24, 9, "Field supply\n(diode bridge)", fc="#e8f5e9", fs=10, z=4)
    box(ax, 26, 17, 54, 11, "Control card: speed ref, ramp, current limit,\nfiring circuit, speed / current loops",
        fc="#fff3e0", fs=10)
    arrow(ax, (33, 28), (33, 44), color=SAFFRON, lw=2)
    ax.text(34.5, 30, "gate pulses", fontsize=9, color=SAFFRON)
    line(ax, [pos, (96, 60)], color=PH, lw=2.4); line(ax, [neg, (96, 46)], lw=2.4)
    ax.text(88, 61, "A+", fontsize=11, weight="bold"); ax.text(88, 47, "A−", fontsize=11, weight="bold")
    box(ax, 96, 42, 18, 22, "Reversing\ncontactors\nKF / KR\n(swap A1–A2)", fc="white", fs=10, z=6)
    line(ax, [(114, 60), (126, 60), (126, 58)], lw=2.4, color=PH)
    top, bot = armature(ax, 126, 53, r=5, text="M")
    line(ax, [bot, (126, 46), (114, 46)], lw=2.4)
    ax.text(119, 61.5, "A1", fontsize=11, weight="bold"); ax.text(119, 47.5, "A2", fontsize=11, weight="bold")
    line(ax, [(131, 53), (135, 53)], lw=5, color="#757575")
    ax.add_patch(plt.Circle((138, 53), 3, fc="white", ec="black", lw=2, zorder=5))
    ax.text(138, 53, "TG", ha="center", va="center", fontsize=9, weight="bold", zorder=6)
    ax.text(138, 58, "tacho", ha="center", fontsize=9)
    from y1_c import winding
    line(ax, [(80, 38.5), (148, 38.5), (148, 42)], color="#6d4c41", lw=1.8)
    winding(ax, (148, 42), (148, 62), turns=4, color="#6d4c41")
    line(ax, [(148, 62), (148, 66), (153, 66), (153, 34.5), (80, 34.5)], color="#6d4c41", lw=1.8)
    ax.text(150, 69, "Field E1–E2", fontsize=11, color="#6d4c41", ha="center")
    line(ax, [(138, 50), (138, 8), (60, 8), (60, 17)], lw=1.6, color=GREEN)
    ax.text(100, 5, "tacho feedback (actual speed)", ha="center", fontsize=10, color=GREEN)
    resistor(ax, (8, 32), (8, 18), text="speed\npot\n10 kΩ", toff=-5, fs=10)
    line(ax, [(8, 32), (8, 36), (22, 36)], lw=1.4); line(ax, [(8, 18), (8, 14), (22, 14)], lw=1.4)
    arrow(ax, (14, 25), (9.6, 25), color="black", lw=1.6)
    line(ax, [(14, 25), (22, 25)], lw=1.4)
    ax.text(16, 26, "ref", fontsize=9)
    footer(fig, "Speed ∝ armature voltage (up to base speed): raise the pot → firing angle falls → more Va → more speed. "
                "Stop before reversing.")


@diagram("Y2-D57", "SCR speed control of a universal motor (half-wave)")
def d57(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 80, 70, "Circuit")
    line(ax, [(4, 62), (60, 62)], color=PH, lw=2.5); line(ax, [(4, 8), (60, 8)], color=NE, lw=2.5)
    ax.text(2, 62, "L", fontsize=15, weight="bold", color=PH, va="center", ha="right")
    ax.text(2, 8, "N", fontsize=15, weight="bold", va="center", ha="right")
    ax.text(2, 35, "230 V\nAC", fontsize=12, va="center", ha="right")
    dot(ax, 60, 62)
    ax.add_patch(plt.Circle((60, 50), 5, fc=LIGHT, ec="black", lw=2, zorder=5))
    ax.text(60, 50, "M", ha="center", va="center", fontsize=15, weight="bold", zorder=6)
    ax.text(66, 50, "universal\nmotor", fontsize=11, va="center")
    line(ax, [(60, 62), (60, 55)]); line(ax, [(60, 45), (60, 38)])
    diode(ax, (60, 38), (60, 8), size=2.2)
    ax.text(63, 24, "SCR\n(TYN612)", fontsize=12, va="center")
    gy = 23 - 2.2 * 0.6 + 0.5
    dot(ax, 22, 62)
    resistor(ax, (22, 62), (22, 50), text="R1 2.2 kΩ", toff=-6, fs=11)
    resistor(ax, (22, 50), (22, 34), text="VR 5 kΩ", toff=-5.5, fs=11)
    arrow(ax, (27, 42), (23.4, 42), color="black", lw=1.8)
    line(ax, [(27, 42), (30, 42)])
    diode(ax, (30, 42), (44, 42), size=1.5, text="D1", toff=2.5)
    line(ax, [(44, 42), (48, 42), (48, gy - 3.4), (56, gy - 3.4), (59.4, 23 - 1.3)], lw=2)
    ax.text(52, gy - 6, "G", fontsize=12, weight="bold")
    resistor(ax, (22, 34), (22, 8), text="R2 1 kΩ", toff=-5.5, fs=11)
    dot(ax, 22, 8)
    ax.text(40, 2, "D1 passes positive gate pulses only; SCR conducts on positive half cycles.", ha="center",
            fontsize=10)
    a2 = canvas_ax(fig.add_subplot(g[1]), 50, 70, "Motor voltage")
    t = np.linspace(0, 2, 600)
    s = np.sin(2 * np.pi * t)
    for k, (al, yy, ttl) in enumerate([(0.15, 50, "VR low → early firing → high speed"),
                                       (0.6, 22, "VR high → late firing → low speed")]):
        ph = (t % 1)
        o = np.where((ph < 0.5) & (ph > al * 0.5), s, 0)
        a2.plot(4 + t * 21, yy + 8 * s, color="#bdbdbd", lw=1.4)
        a2.plot(4 + t * 21, yy + 8 * o, color=PH, lw=2.6)
        line(a2, [(4, yy), (46, yy)], lw=0.8, color="#9e9e9e")
        a2.text(25, yy + 11, ttl, ha="center", fontsize=11)
    box(a2, 2, 1, 46, 9, "Half-wave: max ≈ 50 % power;\nuse TRIAC for full-wave control.", fc=PALE, fs=10)


@diagram("Y2-D58", "AC drive (VFD) – power, control terminals and basic parameters")
def d58(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.06)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 80)
    for i in range(3):
        line(ax, [(2, 66 - i * 3), (24, 66 - i * 3)], color=LC[i], lw=2.4)
        ax.text(1, 66 - i * 3, "RST"[i], fontsize=11, ha="right", va="center", color=LC[i], weight="bold")
    box(ax, 9, 56, 7, 14, "MCCB", fc="white", fs=9, z=6)
    box(ax, 24, 28, 50, 46, "", fc="#f5f9ff", ec=NAVY, lw=2.5)
    ax.text(49, 70.5, "VFD (AC drive)", ha="center", fontsize=14, weight="bold", color=NAVY)
    for k, (t, c) in enumerate([("Rectifier\nAC → DC", "#e3f2fd"), ("DC bus\n(capacitor)", "#fff8e1"),
                                ("IGBT inverter\nDC → var. f AC", "#e8f5e9")]):
        box(ax, 27 + k * 16, 54, 14, 12, t, fc=c, fs=9)
        if k < 2:
            arrow(ax, (41 + k * 16, 60), (43 + k * 16, 60), color=NAVY, lw=2)
    ax.text(27, 66.6, "R S T", fontsize=9)
    for i in range(3):
        line(ax, [(74, 66 - i * 3), (84, 66 - i * 3)], color=LC[i], lw=2.4)
    motor3(ax, 90, 61, r=6)
    ax.text(77, 68.5, "U V W", fontsize=10)
    term = [("FWD", "run forward"), ("REV", "run reverse"), ("COM", "common"), ("+10V", "pot supply"),
            ("AI1", "pot wiper (speed)"), ("GND", "pot end"), ("TA-TC", "fault relay")]
    for k, (t, d) in enumerate(term):
        x = 27 + k * 6.6
        box(ax, x, 30, 5.6, 6, t, fc="#eeeeee", fs=7.5, round_=False, lw=1, z=6)
    ax.text(49, 39, "Control terminals (names differ by make)", ha="center", fontsize=10)
    from common import switch
    for k, nm in enumerate(["FWD", "REV"]):
        x = 29.8 + k * 6.6
        line(ax, [(x, 30), (x, 22)], lw=1.4)
        switch(ax, (x, 22), (x, 14))
        line(ax, [(x, 14), (x, 10), (43, 10), (43, 30)], lw=1.4)
    ax.text(26, 18, "S-F\nS-R", fontsize=9, ha="right", va="center")
    line(ax, [(49.6, 30), (49.6, 24), (60, 24)], lw=1.4)
    resistor(ax, (60, 24), (60, 12), text="", fs=9)
    line(ax, [(60, 12), (62.8, 12), (62.8, 30)], lw=1.4)
    arrow(ax, (64, 18), (60.8, 18), color="black", lw=1.6)
    line(ax, [(64, 18), (64, 27), (56.2, 27), (56.2, 30)], lw=1.4)
    ax.text(66, 16, "speed pot\n10 kΩ", fontsize=9, va="center")
    box(ax, 2, 0, 96, 7, "Never switch a contactor between VFD and motor while running; earth drive and motor; "
        "no capacitors on U V W.", fc=PALE, fs=10)
    a2 = fig.add_subplot(g[1])
    table(a2, [["Basic parameter (example)", "Set to"], ["Motor rated voltage", "415 V"],
               ["Motor rated current", "from name plate"], ["Motor rated frequency", "50 Hz"],
               ["Motor rated speed", "1440 rpm"], ["Run command source", "terminals (FWD/REV)"],
               ["Frequency source", "AI1 (pot)"], ["Maximum frequency", "50 Hz"], ["Minimum frequency", "5 Hz"],
               ["Acceleration time", "10 s"], ["Deceleration time", "10 s"], ["Stop mode", "ramp to stop"]],
          [0.58, 0.42], fs=12, title="Parameter programming", row_h=0.08)
