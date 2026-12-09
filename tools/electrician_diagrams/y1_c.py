"""Year 1 – domestic appliances and transformers (D60–D71)."""
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Ellipse

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram,
                    grid, canvas_ax, box, arrow, line, dot, label, footer, panel_title, lamp,
                    meter, coil, resistor, capacitor, switch, cross, table, flow)
from y1_b import terminal


def winding(ax, p, q, turns=5, color="black", amp=1.2, lw=2.2):
    """Coil with straight leads (lead = 15 % each end)."""
    p, q = np.array(p, float), np.array(q, float)
    a, b = p + (q - p) * 0.15, q - (q - p) * 0.15
    line(ax, [p, a], color=color, lw=lw)
    line(ax, [b, q], color=color, lw=lw)
    coil(ax, a, b, turns=turns, amp=amp, color=color, lw=lw)


def transformer(ax, x, y, h=16, gap=5, turns=(5, 4), pcol="black", scol="black", core=True):
    """Two vertical windings side by side; returns primary (top, bottom) and secondary ends."""
    p_top, p_bot = (x, y + h / 2), (x, y - h / 2)
    s_top, s_bot = (x + gap, y + h / 2), (x + gap, y - h / 2)
    winding(ax, p_top, p_bot, turns=turns[0], color=pcol, amp=-1.2)
    winding(ax, s_top, s_bot, turns=turns[1], color=scol, amp=1.2)
    if core:
        for dx in (gap / 2 - 0.5, gap / 2 + 0.5):
            line(ax, [(x + dx, y - h / 2 + 1), (x + dx, y + h / 2 - 1)], lw=2)
    return p_top, p_bot, s_top, s_bot


@diagram("Y1-D60", "Automatic electric iron – internal wiring with thermostat")
def d60(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit")
    line(ax, [(4, 56), (24, 56)], color=PH, lw=2.5)
    line(ax, [(4, 14), (92, 14)], color=NE, lw=2.5)
    line(ax, [(4, 6), (60, 6)], color=EA, lw=2.5, ls="--")
    for y, t, c in [(56, "L", PH), (14, "N", NE), (6, "E", EA)]:
        ax.text(1, y, t, fontsize=15, weight="bold", color=c, va="center")
    box(ax, 6, 59, 16, 7, "3-pin plug /\ncord", fc="white", fs=10)
    box(ax, 24, 48, 26, 16, "", fc="#fff3e0")
    ax.text(37, 61, "Thermostat", ha="center", fontsize=12, weight="bold")
    line(ax, [(24, 56), (30, 56)], color=PH)
    line(ax, [(30, 56), (40, 58)], lw=3, color="#795548")
    line(ax, [(41, 56), (50, 56)], color=PH)
    ax.add_patch(plt.Circle((41, 56), 0.6, color="black"))
    ax.text(37, 50.5, "bimetal strip + knob\n(opens when hot)", ha="center", fontsize=10)
    line(ax, [(50, 56), (70, 56), (70, 46)], color=PH)
    dot(ax, 60, 56)
    box(ax, 62, 22, 16, 24, "", fc="#ffccbc")
    coil(ax, (70, 44), (70, 24), turns=8, amp=2.5, color="#bf360c", lw=2.5)
    ax.text(80, 34, "Heating\nelement\n(in sole\nplate)", fontsize=12, va="center")
    line(ax, [(70, 22), (70, 14)])
    dot(ax, 70, 14)
    resistor(ax, (60, 56), (60, 40), w=1.4, text="R", toff=-2.5)
    lamp(ax, 60, 34, r=2, on=True)
    line(ax, [(60, 40), (60, 36)])
    line(ax, [(60, 32), (60, 14)])
    dot(ax, 60, 14)
    ax.text(55, 30, "Neon\nindicator", fontsize=11, ha="right")
    line(ax, [(54, 6), (54, 18), (90, 18), (90, 26)], color=EA, lw=2, ls="--")
    ax.text(91, 21, "Body (earthed)", fontsize=11, ha="right", color=EA, va="bottom")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Faults to check\n\n• No heat: cord / element open\n  (test continuity)\n"
        "• Overheats: thermostat\n  contacts welded\n• Shock: element touching body\n  (IR test ≥ 2 MΩ)\n"
        "• Indicator off but heating:\n  neon / resistor open", fc=PALE, fs=13)


@diagram("Y1-D61", "Induction cooker – block diagram")
def d61(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    items = ["230 V AC\n50 Hz", "EMI filter\n+ fuse", "Bridge\nrectifier", "DC link\n(L + C)",
             "IGBT resonant\ninverter\n20–40 kHz", "Work coil\n+ resonant C"]
    cs, w = flow(ax, items, y=52, x0=2, x1=128, h=18, fs=12,
                 fc=["#ffebee", "#eceff1", "#e3f2fd", "#e3f2fd", "#fff3e0", "#fce4ec"])
    box(ax, 132, 46, 16, 12, "Iron pan\n(eddy current\nheating)", fc="#cfd8dc", fs=10)
    arrow(ax, (cs[5] + w / 2, 52), (132, 52), color=PH, ls="--")
    box(ax, 40, 12, 30, 16, "Microcontroller\n(power level, timer,\nprotections)", fc="#e8eaf6", fs=12)
    box(ax, 80, 12, 22, 16, "IGBT gate\ndriver", fc="#fff3e0", fs=12)
    box(ax, 4, 12, 28, 16, "Keypad / display", fc="#f1f8e9", fs=12)
    box(ax, 110, 12, 36, 16, "Sensors: pan detect,\ncoil temp, IGBT temp,\ncurrent; cooling fan",
        fc="#eceff1", fs=11)
    arrow(ax, (32, 20), (40, 20), both=True)
    arrow(ax, (70, 20), (80, 20))
    arrow(ax, (91, 28), (cs[4], 43))
    line(ax, [(128, 12), (128, 6), (55, 6)], color="#6a1b9a", lw=2.2)
    arrow(ax, (55, 6), (55, 12), color="#6a1b9a")
    footer(fig, "Only ferromagnetic (iron / steel) pans work – the coil's alternating field heats the pan itself.")


@diagram("Y1-D63", "Semi-automatic washing machine – wiring diagram")
def d63(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    line(ax, [(4, 72), (146, 72)], color=PH, lw=2.5)
    line(ax, [(4, 6), (146, 6)], color=NE, lw=2.5)
    ax.text(1, 72, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 6, "N", fontsize=15, weight="bold", va="center")
    # wash side
    ax.text(40, 77, "WASH SIDE", ha="center", fontsize=14, weight="bold", color=NAVY)
    box(ax, 18, 54, 30, 12, "Wash timer\n(alternates contacts\nA and B)", fc="#e3f2fd", fs=11, z=6)
    line(ax, [(33, 72), (33, 66)], color=PH)
    dot(ax, 33, 72)
    line(ax, [(24, 54), (24, 44)], color="#ef6c00", lw=2.2)
    line(ax, [(42, 54), (42, 44)], color="#6a1b9a", lw=2.2)
    ax.text(22, 49, "A", fontsize=13, weight="bold", color="#ef6c00", ha="right")
    ax.text(44, 49, "B", fontsize=13, weight="bold", color="#6a1b9a")
    ax.add_patch(plt.Circle((33, 30), 11, fc=LIGHT, ec="black", lw=2, zorder=2))
    ax.text(33, 26, "Wash motor\n(PSC)", ha="center", fontsize=11, zorder=6)
    winding(ax, (24, 44), (33, 33), turns=3, color="#ef6c00")
    winding(ax, (42, 44), (33, 33), turns=3, color="#6a1b9a")
    dot(ax, 33, 33)
    line(ax, [(33, 33), (33, 19)], lw=2)
    line(ax, [(33, 19), (33, 6)])
    dot(ax, 33, 6)
    capacitor(ax, (24, 44), (42, 44), plate=3, text="Run capacitor", toff=3)
    box(ax, 50, 30, 24, 14, "A → clockwise\nB → anticlockwise", fc=PALE, fs=11)
    # drain
    ax.text(84, 77, "DRAIN", ha="center", fontsize=14, weight="bold", color=NAVY)
    box(ax, 76, 44, 16, 14, "Drain\nselector\n(mechanical)", fc="#f1f8e9", fs=10)
    # spin side
    ax.text(120, 77, "SPIN SIDE", ha="center", fontsize=14, weight="bold", color=NAVY)
    dot(ax, 104, 72)
    line(ax, [(104, 72), (104, 66)], color=PH)
    switch(ax, (104, 66), (104, 56), closed=True)
    ax.text(106, 61, "Lid safety switch", fontsize=11, va="center")
    box(ax, 96, 44, 16, 10, "Spin timer", fc="#e3f2fd", fs=11, z=6)
    line(ax, [(104, 56), (104, 54)], color=PH)
    line(ax, [(104, 44), (104, 40), (114, 40)], color=PH)
    ax.add_patch(plt.Circle((122, 28), 10, fc=LIGHT, ec="black", lw=2, zorder=2))
    ax.text(122, 24, "Spin motor", ha="center", fontsize=11, zorder=6)
    winding(ax, (114, 40), (122, 31), turns=3, color=PH)
    winding(ax, (130, 40), (122, 31), turns=3, color="#6a1b9a")
    capacitor(ax, (114, 40), (130, 40), plate=3, text="Capacitor", toff=3)
    dot(ax, 122, 31)
    line(ax, [(122, 31), (122, 6)])
    dot(ax, 122, 6)
    box(ax, 132, 46, 16, 12, "Brake\n(released\nwhen lid\nclosed)", fc="#fce4ec", fs=9)
    footer(fig, "Opening the lid cuts the spin motor and applies the brake.")


@diagram("Y1-D64", "Ceiling fan – winding terminals with capacitor and regulator")
def d64(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Connection")
    line(ax, [(4, 58), (12, 58)], color=PH, lw=2.5)
    line(ax, [(4, 8), (94, 8)], color=NE, lw=2.5)
    ax.text(1, 58, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 8, "N", fontsize=15, weight="bold", va="center")
    switch(ax, (12, 58), (24, 58), closed=True)
    ax.text(18, 62, "Switch", ha="center", fontsize=12)
    box(ax, 26, 52, 20, 12, "Regulator\n(electronic /\nstep type)", fc="#fff3e0", fs=11, z=6)
    line(ax, [(24, 58), (26, 58)], color=PH)
    line(ax, [(46, 58), (60, 58)], color=PH)
    ax.add_patch(plt.Circle((70, 32), 18, fc=LIGHT, ec="#9e9e9e", lw=1.5, zorder=1))
    ax.text(70, 51.5, "Fan motor (stator)", ha="center", fontsize=12)
    R, S, C = (60, 46), (80, 46), (70, 18)
    winding(ax, R, C, turns=4, color=PH)
    winding(ax, S, C, turns=4, color="#6a1b9a")
    for p, t in [(R, "R"), (S, "S"), (C, "C")]:
        terminal(ax, *p)
        ax.text(p[0] + (-2.5 if t == "R" else 2.5), p[1] + (2 if t != "C" else -3), t,
                ha="center", fontsize=14, weight="bold")
    ax.text(58, 32, "Running\nwinding", fontsize=11, ha="right", color=PH)
    ax.text(82, 32, "Starting\nwinding", fontsize=11, color="#6a1b9a")
    line(ax, [(60, 58), (60, 46.7)], color=PH)
    capacitor(ax, (60, 58), (80, 58), plate=3.5, text="2.5 µF / 440 V", toff=3.5)
    line(ax, [(80, 58), (80, 46.7)], color="#6a1b9a")
    line(ax, [(70, 17.3), (70, 8)])
    dot(ax, 60, 58); dot(ax, 70, 8)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Identify terminals with\nan ohmmeter\n\nR–C : lower Ω (running)\n"
        "S–C : higher Ω (starting)\nR–S : sum of both\n\nTo reverse rotation,\n"
        "interchange the capacitor\nto the other winding.", fc=PALE, fs=14)


@diagram("Y1-D65", "Transformer terminal marking and polarity test")
def d65(fig):
    g = grid(fig, 1, 2, wspace=0.05, bottom=0.1)
    for k, (ttl, mode) in enumerate([("Subtractive polarity", "sub"), ("Additive polarity", "add")]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 70, ttl)
        pt, pb, st, sb = transformer(ax, 28, 38, h=24, gap=12, turns=(6, 4))
        line(ax, [(6, pt[1]), pt], color=PH)
        line(ax, [(6, pb[1]), pb])
        ax.add_patch(plt.Circle((6, 38), 3, fc="white", ec="black", lw=2))
        ax.text(6, 38, "~", ha="center", va="center", fontsize=18)
        line(ax, [(6, pt[1]), (6, 41)], color=PH)
        line(ax, [(6, 35), (6, pb[1])])
        ax.text(24, pt[1] + 2, "A1", fontsize=13, weight="bold")
        ax.text(24, pb[1] - 4, "A2", fontsize=13, weight="bold")
        top2, bot2 = ("a1", "a2") if mode == "sub" else ("a2", "a1")
        ax.text(42, pt[1] + 2, top2, fontsize=13, weight="bold")
        ax.text(42, pb[1] - 4, bot2, fontsize=13, weight="bold")
        line(ax, [pt, (pt[0], 56), (st[0], 56), st], color=SAFFRON, lw=2.5)
        ax.text(34, 57.5, "link", ha="center", fontsize=12, color=SAFFRON)
        line(ax, [pb, (pb[0], 18), (36, 18)], lw=1.5)
        line(ax, [sb, (sb[0], 18), (44, 18)], lw=1.5)
        meter(ax, 40, 18, "V", r=2.6, fc=PALE)
        ax.text(12, 44, "V1 = 230 V", fontsize=12)
        ax.text(48, 38, "V2 = 24 V", fontsize=12)
        res = "V = V1 − V2 = 206 V" if mode == "sub" else "V = V1 + V2 = 254 V"
        box(ax, 8, 2, 54, 10, res, fc=PALE, fs=15)
    footer(fig, "Link one primary and one secondary terminal; voltmeter across the other two terminals.")


def _wattmeter_cc(ax, p, q, text="W"):
    meter(ax, (p[0] + q[0]) / 2, p[1], text, fc="#fffaf0")
    line(ax, [p, ((p[0] + q[0]) / 2 - 2.4, p[1])])
    line(ax, [((p[0] + q[0]) / 2 + 2.4, p[1]), q])


@diagram("Y1-D66", "Open circuit (OC) and short circuit (SC) tests on a transformer")
def d66(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.12)
    for k, (ttl, kind) in enumerate([("OC test – on LV side, HV open → iron loss", "oc"),
                                     ("SC test – on HV side, LV shorted → copper loss", "sc")]):
        ax = canvas_ax(fig.add_subplot(g[k]), 80, 60, ttl)
        ax.add_patch(plt.Circle((6, 30), 3.2, fc="white", ec="black", lw=2))
        ax.text(6, 30, "~", ha="center", va="center", fontsize=18)
        ax.text(6, 22, "Variac", ha="center", fontsize=11)
        line(ax, [(6, 33.2), (6, 46), (12, 46)])
        line(ax, [(6, 26.8), (6, 14), (50, 14)])
        _wattmeter_cc(ax, (12, 46), (22, 46))
        ax.text(17, 50, "W", ha="center", fontsize=12)
        meter(ax, 28, 46, "A")
        line(ax, [(22, 46), (25.6, 46)])
        line(ax, [(30.4, 46), (50, 46)])
        line(ax, [(17, 43.6), (17, 38), (36, 38), (36, 14)], color="#9e9e9e", lw=1.2, ls="--")
        ax.text(26, 35.5, "W pressure coil", fontsize=9, color="#777")
        dot(ax, 40, 46); dot(ax, 40, 14)
        line(ax, [(40, 46), (40, 32.4)])
        meter(ax, 40, 30, "V")
        line(ax, [(40, 27.6), (40, 14)])
        pt, pb, st, sb = transformer(ax, 50, 30, h=32, gap=10, turns=(4 if kind == "oc" else 8,
                                                                    8 if kind == "oc" else 4))
        ax.text(48, 48, "LV" if kind == "oc" else "HV", ha="right", fontsize=12, weight="bold")
        ax.text(62, 48, "HV" if kind == "oc" else "LV", fontsize=12, weight="bold")
        if kind == "oc":
            line(ax, [st, (70, 46)]); line(ax, [sb, (70, 14)])
            terminal(ax, 70, 46); terminal(ax, 70, 14)
            ax.text(72, 30, "open", fontsize=13, va="center")
            res = "Rated voltage on LV.\nW reads iron (core) loss Pi;\nA reads no-load current I0."
        else:
            line(ax, [st, (72, 46), (72, 32.4)], lw=3)
            meter(ax, 72, 30, "A")
            line(ax, [(72, 27.6), (72, 14), sb], lw=3)
            res = "Raise voltage (5–10 %) till\nrated current flows;\nW reads full-load copper loss Pcu."
        box(ax, 4, -2, 72, 12, res, fc=PALE, fs=12)
        ax.set_ylim(-3, 60)
    footer(fig, "Efficiency η = output / (output + Pi + Pcu).")


@diagram("Y1-D67", "Current transformer (CT) and potential transformer (PT) with meters")
def d67(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 70, "CT – ammeter (in series with line)")
    line(ax, [(4, 54), (66, 54)], color=PH, lw=4)
    ax.text(1, 54, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(66, 57, "to load", fontsize=12, ha="right")
    ax.add_patch(Ellipse((30, 54), 5, 14, fill=False, ec="#6d4c41", lw=6, zorder=6))
    ax.text(30, 64, "CT 100/5 A", ha="center", fontsize=13)
    ax.text(23, 47, "P1", fontsize=12); ax.text(34, 47, "P2", fontsize=12)
    line(ax, [(28.5, 47), (28.5, 36), (24, 36), (24, 26)], color="#555", lw=2)
    line(ax, [(31.5, 47), (31.5, 36), (36, 36), (36, 26)], color="#555", lw=2)
    ax.text(22, 33, "S1", fontsize=12, ha="right"); ax.text(38, 33, "S2", fontsize=12)
    meter(ax, 30, 22, "A", r=3.4)
    line(ax, [(24, 26), (24, 22), (26.6, 22)], color="#555", lw=2)
    line(ax, [(33.4, 22), (36, 22), (36, 26)], color="#555", lw=2)
    line(ax, [(36, 22), (36, 14), (36, 10)], color=EA, lw=2)
    line(ax, [(33, 10), (39, 10)], color=EA, lw=3)
    ax.text(40, 12, "S2 earthed", fontsize=11, color=EA)
    box(ax, 2, -2, 66, 10, "Ammeter scale 0–100 A, coil 5 A.\nNEVER open CT secondary on load.",
        fc=PALE, fs=12)
    ax.set_ylim(-3, 70)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 70, 70, "PT – voltmeter (across line)")
    line(ax2, [(4, 58), (66, 58)], color=PH, lw=4)
    line(ax2, [(4, 50), (66, 50)], color=Y_, lw=4)
    ax2.text(1, 58, "R", fontsize=15, weight="bold", color=PH, va="center")
    ax2.text(1, 50, "Y", fontsize=15, weight="bold", color=Y_, va="center")
    for x, y, c in [(26, 58, PH), (34, 50, Y_)]:
        dot(ax2, x, y, color=c)
        line(ax2, [(x, y), (x, 46)], color=c, lw=2)
        box(ax2, x - 1.5, 42, 3, 4, "", fc="white", round_=False, z=7)
        line(ax2, [(x, 42), (x, 40)], color=c, lw=2)
    ax2.text(37, 44, "HV fuses", fontsize=11)
    pt, pb, st, sb = None, None, None, None
    winding(ax2, (26, 40), (34, 40), turns=6, amp=-1.4)
    winding(ax2, (26, 32), (34, 32), turns=3, amp=1.4)
    line(ax2, [(26, 36), (34, 36)], lw=2)
    line(ax2, [(26, 35), (34, 35)], lw=2)
    ax2.text(40, 36, "PT 11 kV / 110 V", fontsize=13, va="center")
    line(ax2, [(26, 32), (26, 20), (27.4, 20)], color="#555", lw=2)
    line(ax2, [(34, 32), (34, 20), (32.6, 20)], color="#555", lw=2)
    meter(ax2, 30, 20, "V", r=2.6)
    line(ax2, [(34, 20), (34, 12)], color=EA, lw=2)
    line(ax2, [(31, 12), (37, 12)], color=EA, lw=3)
    ax2.text(38, 13, "secondary earthed", fontsize=11, color=EA)
    box(ax2, 2, -2, 66, 10, "Voltmeter 0–11 kV scale, coil 110 V.\nNEVER short PT secondary.",
        fc=PALE, fs=12)
    ax2.set_ylim(-3, 70)


@diagram("Y1-D68", "Two single-phase transformers in parallel – voltmeter check")
def d68(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 110, 70, "Connection")
    line(ax, [(4, 60), (100, 60)], color=PH, lw=2.5)
    line(ax, [(4, 8), (100, 8)], color=NE, lw=2.5)
    ax.text(1, 60, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 8, "N", fontsize=15, weight="bold", va="center")
    for x, t in [(20, "T1"), (56, "T2")]:
        pt, pb, st, sb = transformer(ax, x, 34, h=24, gap=9)
        line(ax, [pt, (x, 60)], color=PH); dot(ax, x, 60)
        line(ax, [pb, (x, 8)]); dot(ax, x, 8)
        ax.text(x + 4.5, 49, t, ha="center", fontsize=14, weight="bold")
        ax.text(x + 11, 46, "a1", fontsize=12); ax.text(x + 11, 20, "a2", fontsize=12)
    line(ax, [(29, 46), (29, 52), (65, 52), (65, 46)], color=SAFFRON, lw=2.5)
    line(ax, [(29, 22), (29, 16), (40, 16)], color=SAFFRON, lw=2.5)
    line(ax, [(65, 22), (65, 16), (52, 16)], color=SAFFRON, lw=2.5)
    switch(ax, (40, 16), (52, 16), closed=False)
    ax.text(46, 21, "S (close only if V = 0)", ha="center", fontsize=11)
    line(ax, [(40, 16), (40, 12), (43.6, 12)], color="#555", lw=1.5)
    line(ax, [(52, 16), (52, 12), (48.4, 12)], color="#555", lw=1.5)
    meter(ax, 46, 12, "V", r=2.2, fc=PALE)
    line(ax, [(65, 52), (90, 52), (90, 40)], color=SAFFRON, lw=2.5)
    box(ax, 82, 26, 16, 14, "LOAD", fc=LIGHT, fs=13)
    line(ax, [(90, 26), (90, 16), (65, 16)], color=SAFFRON, lw=2.5)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Conditions for parallel\noperation\n\n• Same voltage ratio\n"
        "• Same polarity\n  (voltmeter across S reads 0)\n• Similar % impedance\n"
        "• Same phase sequence\n  (3-phase)\n\nIf V = 2 × V2 → polarity\nwrong: interchange a1–a2\nof one transformer.",
        fc=PALE, fs=13)


def star(ax, cx, cy, r=9, color="black", names=("", "", ""), lead=4):
    ends = []
    for k, a in enumerate([90, 210, 330]):
        t = np.radians(a)
        e = (cx + r * np.cos(t), cy + r * np.sin(t))
        winding(ax, (cx, cy), e, turns=3, amp=0.9, color=color, lw=1.8)
        ends.append(e)
    dot(ax, cx, cy, r=0.5)
    return ends


def delta(ax, cx, cy, r=10, color="black"):
    pts = [(cx + r * np.cos(np.radians(a)), cy + r * np.sin(np.radians(a))) for a in (90, 210, 330)]
    for a, b in [(0, 1), (1, 2), (2, 0)]:
        winding(ax, pts[a], pts[b], turns=3, amp=0.9, color=color, lw=1.8)
    for p in pts:
        dot(ax, *p, r=0.5)
    return pts


@diagram("Y1-D69", "Three single-phase transformers – Δ-Δ, Δ-Y, Y-Y and Y-Δ connections")
def d69(fig):
    g = grid(fig, 2, 2, hspace=0.22, wspace=0.06, bottom=0.08)
    combos = [("Δ – Δ", "d", "d", "VL2 = VL1 / K"), ("Δ – Y", "d", "y", "VL2 = √3 VL1 / K  (30° shift)"),
              ("Y – Y", "y", "y", "VL2 = VL1 / K"), ("Y – Δ", "y", "d", "VL2 = VL1 / (√3 K)  (30° shift)")]
    for k, (ttl, p, s, rel) in enumerate(combos):
        ax = canvas_ax(fig.add_subplot(g[k]), 90, 40, ttl)
        for side, kind, cx in [("P", p, 22), ("S", s, 66)]:
            ends = delta(ax, cx, 20) if kind == "d" else star(ax, cx, 20)
            names = ["R", "Y", "B"] if side == "P" else ["a", "b", "c"]
            for e, n, c in zip(ends, names, [R_, Y_, B_]):
                lx = e[0] + (-4 if e[0] < cx else (4 if e[0] > cx else 0))
                ly = e[1] + (3 if e[1] > 20 else -3)
                ax.text(lx, ly, n, fontsize=13, weight="bold", ha="center", va="center",
                        color=c if side == "P" else NAVY)
            if kind == "y":
                ax.text(cx + 1.5, 17.5, "n", fontsize=12)
        ax.text(22, 35, "Primary", ha="center", fontsize=12)
        ax.text(66, 35, "Secondary", ha="center", fontsize=12)
        arrow(ax, (36, 20), (52, 20), color=SAFFRON)
        ax.text(44, 3, rel, ha="center", fontsize=12, color=NAVY)
    footer(fig, "K = turns ratio of each transformer. Use identical units; check polarity of each before closing the bank.")


@diagram("Y1-D71", "Small transformer winding – bobbin layers and E-I laminations")
def d71(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 70, "E-I lamination (interleaved)")
    E = [(10, 10), (60, 10), (60, 50), (50, 50), (50, 18), (42, 18), (42, 50), (28, 50), (28, 18),
         (20, 18), (20, 50), (10, 50)]
    ax.add_patch(plt.Polygon(E, fc="#90a4ae", ec="black", lw=2))
    ax.add_patch(plt.Rectangle((10, 52), 50, 8, fc="#b0bec5", ec="black", lw=2))
    ax.text(35, 56, "I", ha="center", va="center", fontsize=18, weight="bold")
    ax.text(35, 13, "E", ha="center", va="center", fontsize=18, weight="bold")
    ax.add_patch(plt.Rectangle((22, 20), 4, 30, fc="#ffcc80", ec="black", alpha=0.7))
    ax.add_patch(plt.Rectangle((44, 20), 4, 30, fc="#ffcc80", ec="black", alpha=0.7))
    ax.text(35, 35, "centre\nlimb\n(2× width)", ha="center", va="center", fontsize=11)
    ax.text(35, 3, "Alternate E-I and I-E in each layer → low air gap, low noise", ha="center",
            fontsize=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 70, 70, "Bobbin section (half)")
    ax2.add_patch(plt.Rectangle((8, 8), 6, 54, fc="#90a4ae", ec="black"))
    ax2.text(11, 4, "core", ha="center", fontsize=11)
    ax2.add_patch(plt.Rectangle((14, 8), 2, 54, fc="#fff9c4", ec="black"))
    layers = [("Primary layers\n(thin wire, many turns)", "#ef9a9a", 4), ("Inter-winding\ninsulation", "#fffde7", 1),
              ("Secondary layers\n(thick wire)", "#a5d6a7", 3), ("Outer insulation\ntape", "#fffde7", 1)]
    x = 16
    for t, c, n in layers:
        for i in range(n):
            w = 2.4 if c not in ("#fffde7",) else 1.2
            ax2.add_patch(plt.Rectangle((x, 10), w, 50, fc=c, ec="black", lw=0.8))
            if c != "#fffde7":
                for y in np.arange(11.5, 59, 2.4):
                    ax2.add_patch(plt.Circle((x + w / 2, y), 0.9, fc="#b87333", ec="none"))
            x += w
            if c not in ("#fffde7",) and i < n - 1:
                ax2.add_patch(plt.Rectangle((x, 10), 0.5, 50, fc="white", ec="black", lw=0.5))
                x += 0.5
        ax2.annotate(t, (x - 1, 58 - layers.index((t, c, n)) * 13), (48, 58 - layers.index((t, c, n)) * 13),
                     fontsize=11, va="center", arrowprops=dict(arrowstyle="-", color=NAVY))
    ax2.text(30, 2, "Paper between layers; end-cheeks of bobbin hold the layers", ha="center", fontsize=11)
    footer(fig, "Turns per volt ≈ 1 / (4.44 f B A). Primary wound first, secondary over it.")
