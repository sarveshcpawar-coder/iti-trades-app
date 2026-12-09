"""Year 2 – DC machines (D01–D14)."""
import numpy as np
import matplotlib.pyplot as plt

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram, grid,
                    canvas_ax, box, arrow, line, dot, footer, graph, panel_title, meter, coil,
                    resistor, switch, cross, table, flow)
from y1_b import terminal
from y1_c import winding

POS, NEG = "#c62828", "#222222"


def armature(ax, x, y, r=5, text="", fc="#eceff1", brushes=True, vertical=True):
    """DC armature: circle with two brushes. Returns (top, bottom) terminal points."""
    ax.add_patch(plt.Circle((x, y), r, fc=fc, ec="black", lw=2.2, zorder=5))
    if text:
        ax.text(x, y, text, ha="center", va="center", fontsize=14, weight="bold", zorder=6)
    if vertical:
        for s in (1, -1):
            ax.add_patch(plt.Rectangle((x - 1.2, y + s * r - (0 if s > 0 else 1.6)), 2.4, 1.6,
                                       fc="#424242", ec="black", zorder=6))
        return (x, y + r + 1.6), (x, y - r - 1.6)
    for s in (1, -1):
        ax.add_patch(plt.Rectangle((x + s * r - (0 if s > 0 else 1.6), y - 1.2), 1.6, 2.4,
                                   fc="#424242", ec="black", zorder=6))
    return (x - r - 1.6, y), (x + r + 1.6, y)


def rheostat(ax, p, q, text=None, toff=2.4):
    resistor(ax, p, q, w=1.4, text=text, toff=toff)
    m = (np.array(p) + np.array(q)) / 2
    v = np.array(q) - np.array(p)
    n = np.array([-v[1], v[0]]) / np.hypot(*v)
    arrow(ax, tuple(m - n * 2.2 - v / np.hypot(*v) * 1.6), tuple(m + n * 2.2 + v / np.hypot(*v) * 1.6),
          color="black", lw=1.4)


def dc_supply(ax, x, ytop, ybot, label_="220 V DC"):
    line(ax, [(x, ytop), (x + 6, ytop)], color=POS, lw=2.6)
    line(ax, [(x, ybot), (x + 6, ybot)], color=NEG, lw=2.6)
    ax.text(x - 1, ytop, "+", fontsize=17, weight="bold", color=POS, ha="right", va="center")
    ax.text(x - 1, ybot, "−", fontsize=17, weight="bold", ha="right", va="center")
    ax.text(x - 1, (ytop + ybot) / 2, label_, fontsize=12, ha="right", va="center", rotation=90)


@diagram("Y2-D01", "DC machine terminal markings – A1-A2, E1-E2, D1-D2")
def d01(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 90, 70, "Windings and terminal box (compound machine)")
    top, bot = armature(ax, 45, 46, r=6, text="A")
    line(ax, [top, (45, 58), (30, 58), (30, 20)], lw=2)
    line(ax, [bot, (45, 30), (40, 30), (40, 20)], lw=2)
    winding(ax, (60, 58), (60, 34), turns=7, color=B_, amp=1.2)
    line(ax, [(60, 58), (55, 58), (55, 20)], color=B_, lw=2)
    line(ax, [(60, 34), (60, 20)], color=B_, lw=2)
    ax.text(63, 46, "Shunt field\n(many turns,\nthin wire)", fontsize=12, color=B_, va="center")
    winding(ax, (16, 58), (16, 38), turns=3, color=PH, amp=1.6, lw=3)
    line(ax, [(16, 58), (10, 58), (10, 20)], color=PH, lw=3)
    line(ax, [(16, 38), (16, 20)], color=PH, lw=3)
    ax.text(19, 50, "Series field\n(few turns,\nthick wire)", fontsize=12, color=PH)
    box(ax, 4, 6, 66, 16, "", fc="#fafafa", ec=NAVY, lw=2.5)
    ax.text(37, 3, "Terminal box", ha="center", fontsize=12, va="top")
    for x, t in [(10, "D1"), (16, "D2"), (30, "A1"), (40, "A2"), (55, "E1"), (60, "E2")]:
        terminal(ax, x, 18, r=1)
        ax.text(x, 12, t, ha="center", fontsize=14, weight="bold")
    ax.set_ylim(-2, 70)
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["Mark", "Winding"], ["A1 – A2", "Armature"], ["B1 – B2", "Interpole (commutating)"],
                ["C1 – C2", "Compensating winding"], ["D1 – D2", "Series field"],
                ["E1 – E2", "Shunt field"], ["F1 – F2", "Separately excited field"]],
          [0.3, 0.7], fs=14, title="IS / IEC 60034-8 markings", row_h=0.1)
    ax2.text(0, 0.22, "Identify with an ohmmeter:\nseries field ≈ fraction of Ω,\n"
             "armature ≈ 1 Ω, shunt field ≈ 100s of Ω.", transform=ax2.transAxes, fontsize=13, va="top")


@diagram("Y2-D02", "Armature resistance by voltmeter-ammeter method")
def d02(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit (field open, machine at rest)")
    dc_supply(ax, 10, 58, 12, "Low-voltage DC (e.g. 12–24 V)")
    switch(ax, (16, 58), (28, 58), closed=True)
    rheostat(ax, (28, 58), (46, 58), text="Rheostat")
    line(ax, [(46, 58), (52.6, 58)], color=POS)
    meter(ax, 55, 58, "A")
    line(ax, [(57.4, 58), (70, 58), (70, 47.6)], color=POS)
    top, bot = armature(ax, 70, 38, r=6, text="Ra")
    ax.text(73, 47, "A1", fontsize=13, weight="bold"); ax.text(73, 27, "A2", fontsize=13, weight="bold")
    line(ax, [(70, 28.4), (70, 12), (16, 12)], color=NEG)
    dot(ax, 70, 52); dot(ax, 70, 20)
    line(ax, [(70, 52), (86, 52), (86, 40.4)], lw=1.8)
    meter(ax, 86, 38, "V")
    line(ax, [(86, 35.6), (86, 20), (70, 20)], lw=1.8)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Procedure\n\n• Pass about 10–20 % of\n  rated current\n• Note V and I for 3–4\n"
        "  readings, rotating the\n  armature a little each time\n\nRa = V / I  (average)\n\n"
        "Includes brush contact\nresistance.", fc=PALE, fs=14)


@diagram("Y2-D03", "DC shunt generator – connection and open circuit characteristic (OCC)")
def d03(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 80, 70, "Connection (no load)")
    box(ax, 2, 32, 16, 12, "Prime\nmover", fc="#eceff1", fs=12)
    line(ax, [(18, 38), (30, 38)], lw=5, color="#757575")
    ax.text(24, 41, "shaft", ha="center", fontsize=11)
    top, bot = armature(ax, 36, 38, r=6, text="G")
    line(ax, [top, (36, 58), (70, 58)], color=POS, lw=2.2)
    line(ax, [bot, (36, 18), (70, 18)], color=NEG, lw=2.2)
    rheostat(ax, (50, 58), (50, 46), text="Rf", toff=-3)
    dot(ax, 50, 58)
    winding(ax, (50, 46), (50, 24), turns=6, color=B_)
    line(ax, [(50, 24), (50, 18)], color=B_)
    dot(ax, 50, 18)
    ax.text(53, 35, "Shunt field\nE1–E2", fontsize=12, color=B_)
    dot(ax, 66, 58); dot(ax, 66, 18)
    line(ax, [(66, 58), (66, 40.4)])
    meter(ax, 66, 38, "V")
    line(ax, [(66, 35.6), (66, 18)])
    ax.text(70, 61, "+", fontsize=16, color=POS, weight="bold")
    ax.text(70, 13, "−", fontsize=16, weight="bold")
    box(ax, 4, 0, 72, 9, "If no voltage builds up: reverse field connections (residual magnetism).",
        fc=PALE, fs=11)
    a2 = graph(fig.add_subplot(g[1]), "OCC (magnetisation curve)", "Field current If (A)",
               "Generated EMF E0 (V)")
    If = np.linspace(0, 1.4, 100)
    E = 12 + 260 * np.tanh(If / 0.55)
    a2.plot(If, E, color=NAVY, lw=3)
    a2.plot([0, 1.1], [0, 1.1 * 270], "--", color=SAFFRON, lw=2)
    a2.text(0.62, 250, "field resistance line", color=SAFFRON, fontsize=13, rotation=48)
    a2.annotate("residual\nvoltage", (0, 12), (0.25, 40), fontsize=13,
                arrowprops=dict(arrowstyle="->", lw=1.5))
    a2.annotate("saturation", (1.25, 270), (0.85, 200), fontsize=13,
                arrowprops=dict(arrowstyle="->", lw=1.5))
    a2.set_xlim(0, 1.45); a2.set_ylim(0, 320)


@diagram("Y2-D04", "BLDC motor with Hall sensors and driver")
def d04(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 110, 75, "Block diagram")
    box(ax, 2, 50, 18, 14, "DC supply\n(24–48 V)", fc="#ffebee", fs=12)
    box(ax, 28, 44, 28, 26, "", fc="#fff3e0")
    ax.text(42, 67, "3-phase inverter", ha="center", fontsize=13, weight="bold")
    for i in range(3):
        for j in range(2):
            box(ax, 31 + i * 8.5, 47 + j * 9, 6, 6, "", fc="white", fs=8)
            ax.text(34 + i * 8.5, 50 + j * 9, f"Q{i*2+j+1}", ha="center", va="center", fontsize=9)
    arrow(ax, (20, 57), (28, 57))
    cx, cy = 84, 52
    ax.add_patch(plt.Circle((cx, cy), 16, fc="#eceff1", ec="black", lw=2))
    for k, (a, c, n) in enumerate([(90, R_, "U"), (210, Y_, "V"), (330, B_, "W")]):
        t = np.radians(a)
        p = (cx + 11 * np.cos(t), cy + 11 * np.sin(t))
        ax.add_patch(plt.Circle(p, 3, fc=c, alpha=0.7))
        ax.text(*p, n, ha="center", va="center", fontsize=12, weight="bold", color="white")
    ax.add_patch(plt.Circle((cx, cy), 6, fc="#90a4ae", ec="black"))
    ax.add_patch(plt.Rectangle((cx - 6, cy - 1.5), 6, 3, fc=PH))
    ax.add_patch(plt.Rectangle((cx, cy - 1.5), 6, 3, fc=B_))
    ax.text(cx - 3, cy, "N", ha="center", va="center", fontsize=9, color="white", weight="bold")
    ax.text(cx + 3, cy, "S", ha="center", va="center", fontsize=9, color="white", weight="bold")
    ax.text(cx, 32, "Stator windings U V W,\npermanent-magnet rotor", ha="center", fontsize=11, va="top")
    for i, c in enumerate([R_, Y_, B_]):
        line(ax, [(56, 64 - i * 6), (68 + i * 2, 64 - i * 6)], color=c, lw=2.5)
    box(ax, 28, 10, 28, 16, "Controller (MCU)\n6-step commutation", fc=LIGHT, fs=12)
    arrow(ax, (42, 26), (42, 44))
    ax.text(44, 33, "gate signals", fontsize=11)
    for i in range(3):
        ax.add_patch(plt.Rectangle((cx - 9 + i * 6.5, 37), 4, 3, fc="#4caf50", ec="black"))
    ax.text(cx + 12, 38, "H1 H2 H3", fontsize=11)
    line(ax, [(cx - 7, 37), (cx - 7, 18), (56, 18)], color=GREEN, lw=2)
    arrow(ax, (60, 18), (56, 18), color=GREEN)
    ax.text(70, 20, "Hall sensor signals (rotor position)", fontsize=11, color=GREEN)
    box(ax, 2, 10, 20, 16, "Speed command\n(pot / PWM)", fc="#f1f8e9", fs=11)
    arrow(ax, (22, 18), (28, 18))
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["Step", "H1 H2 H3", "High", "Low"], ["1", "1 0 1", "U", "V"], ["2", "1 0 0", "U", "W"],
                ["3", "1 1 0", "V", "W"], ["4", "0 1 0", "V", "U"], ["5", "0 1 1", "W", "U"],
                ["6", "0 0 1", "W", "V"]], [0.18, 0.36, 0.23, 0.23], fs=14,
          title="Commutation table (typical)", row_h=0.1)
    ax2.text(0, 0.24, "Two phases are energised at a time;\nsequence depends on motor make.",
             transform=ax2.transAxes, fontsize=12, va="top")


@diagram("Y2-D05", "External characteristics of DC series, shunt and compound generators")
def d05(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.08, bottom=0.1)
    a = graph(fig.add_subplot(g[0]), "Terminal voltage V vs load current IL", "Load current IL (A)",
              "Terminal voltage V (V)")
    I = np.linspace(0, 40, 200)
    a.plot(I, 230 - 0.9 * I - 0.02 * I ** 2, color=B_, lw=3, label="Shunt (drooping)")
    a.plot(I, 230 + 0.2 * I - 0.004 * I ** 2, color=GREEN, lw=3, label="Level / flat compound")
    a.plot(I, 230 + 1.0 * I - 0.012 * I ** 2, color="#6a1b9a", lw=3, label="Over-compound")
    a.plot(I, 230 - 2.2 * I, color="#9e9e9e", lw=2.5, ls="--", label="Differential compound")
    Is = np.linspace(2, 40, 200)
    a.plot(Is, 260 * np.tanh(Is / 14) - 0.6 * Is, color=PH, lw=3, label="Series (rising)")
    a.legend(fontsize=13, loc="lower left")
    a.set_ylim(0, 300)
    ax2 = fig.add_subplot(g[1])
    with __import__("common").circuit(ax2, "Load test circuit", unit=3) as d:
        import schemdraw.elements as elm
        d += (gsrc := elm.SourceV().up().length(5).label("Generator\n(driven at\nrated speed)", loc="top"))
        d += elm.MeterA().right().label("IL", loc="bot", ofst=0.5)
        d += elm.Switch().right().label("S")
        d += elm.Dot()
        d.push()
        d += elm.ResistorVar().down().length(5).label("Load\n(lamp bank)", loc="bot")
        d += elm.Dot()
        d.pop()
        d += elm.Line().right().length(6)
        d += elm.MeterV().down().length(5).label("V", loc="bot", ofst=0.5)
        d += elm.Line().left().length(6)
        d += elm.Line().left().tox(gsrc.start)
    footer(fig, "Shunt voltage drops with load (Ia·Ra drop + armature reaction); series voltage rises with load.")


def _dc_gen_compound(ax, cx, title, differential):
    top, bot = armature(ax, cx, 36, r=5, text="G")
    line(ax, [top, (cx, 48)], lw=2)
    winding(ax, (cx, 48), (cx + 16, 48), turns=3, color=PH, amp=1.4, lw=3)
    ax.text(cx + 8, 52, "Series D1–D2", ha="center", fontsize=11, color=PH)
    line(ax, [(cx + 16, 48), (cx + 28, 48)], color=POS, lw=2.2)
    line(ax, [bot, (cx, 20), (cx + 28, 20)], color=NEG, lw=2.2)
    dot(ax, cx + 4, 48) if False else None
    line(ax, [(cx, 44), (cx - 8, 44), (cx - 8, 40)], color=B_)
    winding(ax, (cx - 8, 40), (cx - 8, 26), turns=5, color=B_)
    line(ax, [(cx - 8, 26), (cx - 8, 22), (cx, 22)], color=B_)
    dot(ax, cx, 44); dot(ax, cx, 22)
    ax.text(cx - 10, 33, "Shunt\nE1–E2", fontsize=11, color=B_, ha="right", va="center")
    for y, s in [(56, 1), (12, -1)]:
        pass
    if differential:
        arrow(ax, (cx + 12, 56), (cx + 4, 56), color=PH, lw=2.5)
    else:
        arrow(ax, (cx + 4, 56), (cx + 12, 56), color=PH, lw=2.5)
    arrow(ax, (cx - 14, 30) if True else None, (cx - 14, 38), color=B_, lw=2.5)
    ax.text(cx + 8, 58.5, "series flux", ha="center", fontsize=11, color=PH)
    ax.text(cx - 14, 41, "shunt flux", ha="center", fontsize=11, color=B_)
    res = ("Series flux AIDS shunt flux →\nvoltage held up with load" if not differential else
           "Series flux OPPOSES shunt flux →\nvoltage falls sharply with load")
    box(ax, cx - 22, 0, 52, 10, res, fc=PALE, fs=12)


@diagram("Y2-D06", "Cumulative and differential compound generator connections")
def d06(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.08)
    for k, (ttl, diff) in enumerate([("Cumulative compound", False), ("Differential compound", True)]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 65, ttl)
        _dc_gen_compound(ax, 28, ttl, diff)
        if diff:
            line(ax, [(39, 51), (36, 48)], color=PH, lw=0)
            ax.text(36, 44.5, "D2   D1", fontsize=12, color=PH)
            ax.patches[-0] if False else None
        else:
            ax.text(36, 44.5, "D1   D2", fontsize=12, color=PH)
        ax.text(60, 22, "−", fontsize=16, weight="bold")
        ax.text(58, 50, "+", fontsize=16, weight="bold", color=POS)
    footer(fig, "To change from cumulative to differential, interchange the series field ends D1 and D2.")


@diagram("Y2-D08", "DC machine – main poles, interpoles and armature (4-pole)")
def d08(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.04, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 80, 80, "Cross-section")
    c = (40, 40)
    ax.add_patch(plt.Circle(c, 36, fc="#90a4ae", ec="black", lw=2))
    ax.add_patch(plt.Circle(c, 31, fc="white", ec="black", lw=2))
    ax.text(40, 78, "Yoke", ha="center", fontsize=12)
    for k, a in enumerate([90, 0, 270, 180]):
        t = np.radians(a)
        u, n = np.array([np.cos(t), np.sin(t)]), np.array([-np.sin(t), np.cos(t)])
        base = np.array(c) + u * 31
        core = [base + n * 4, base + n * 4 - u * 12, base - n * 4 - u * 12, base - n * 4]
        ax.add_patch(plt.Polygon(core, fc="#b0bec5", ec="black", lw=1.5, zorder=3))
        shoe = [base - u * 11 + n * 7, base - u * 13.5 + n * 7, base - u * 13.5 - n * 7, base - u * 11 - n * 7]
        ax.add_patch(plt.Polygon(shoe, fc="#b0bec5", ec="black", lw=1.5, zorder=3))
        for s in (1, -1):
            w = [base + n * s * 4 - u * 2, base + n * s * 7 - u * 2, base + n * s * 7 - u * 10,
                 base + n * s * 4 - u * 10]
            ax.add_patch(plt.Polygon(w, fc="#ef9a9a", ec="black", lw=1, zorder=4))
        p = base - u * 7
        ax.text(*(np.array(c) + u * 23 + n * 9), "N" if k % 2 == 0 else "S", fontsize=16,
                weight="bold", color=NAVY, ha="center", va="center")
        ti = np.radians(a + 45)
        ui, ni = np.array([np.cos(ti), np.sin(ti)]), np.array([-np.sin(ti), np.cos(ti)])
        bi = np.array(c) + ui * 31
        ic = [bi + ni * 2, bi + ni * 2 - ui * 12, bi - ni * 2 - ui * 12, bi - ni * 2]
        ax.add_patch(plt.Polygon(ic, fc="#ffe082", ec="black", lw=1.5, zorder=3))
        for s in (1, -1):
            w = [bi + ni * s * 2 - ui * 2, bi + ni * s * 4 - ui * 2, bi + ni * s * 4 - ui * 9,
                 bi + ni * s * 2 - ui * 9]
            ax.add_patch(plt.Polygon(w, fc="#ffb74d", ec="black", lw=1, zorder=4))
    ax.add_patch(plt.Circle(c, 16.5, fc="#cfd8dc", ec="black", lw=2, zorder=2))
    for a in np.arange(0, 360, 15):
        t = np.radians(a)
        ax.add_patch(plt.Circle((40 + 14.5 * np.cos(t), 40 + 14.5 * np.sin(t)), 0.9, fc="#b87333", zorder=3))
    ax.add_patch(plt.Circle(c, 4, fc="#757575", ec="black", zorder=3))
    ax.text(40, 40, "shaft", ha="center", va="center", fontsize=9, color="white", zorder=4)
    ax.text(40, 31, "Armature", ha="center", fontsize=11, zorder=4)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 80)
    for y, fc, t in [(66, "#b0bec5", "Main pole (core + shoe)"), (56, "#ef9a9a", "Field coils:\nshunt + series"),
                     (46, "#ffe082", "Interpole (between main\npoles, on neutral axis)"),
                     (36, "#ffb74d", "Interpole winding – in\nseries with armature"),
                     (26, "#cfd8dc", "Armature (slotted,\nlaminated)")]:
        box(ax2, 2, y - 3, 6, 6, "", fc=fc, round_=False)
        ax2.text(10, y, t, fontsize=13, va="center")
    box(ax2, 2, 2, 56, 16, "Interpole polarity (generator):\nsame as the NEXT main pole\nin the direction of rotation.",
        fc=PALE, fs=12)


@diagram("Y2-D09", "Brake test on a DC motor")
def d09(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 75, "Set-up")
    dc_supply(ax, 8, 62, 14)
    box(ax, 14, 56, 16, 12, "Starter", fc="#fff3e0", fs=12, z=6)
    meter(ax, 37, 62, "A")
    line(ax, [(30, 62), (34.6, 62)], color=POS)
    line(ax, [(39.4, 62), (50, 62), (50, 46)], color=POS)
    top, bot = armature(ax, 50, 38, r=6, text="M")
    line(ax, [bot, (50, 14), (14, 14)], color=NEG)
    dot(ax, 44, 62) ; dot(ax, 44, 14)
    line(ax, [(22, 56), (22, 46)], color=B_)
    winding(ax, (22, 46), (22, 24), turns=6, color=B_)
    line(ax, [(22, 24), (22, 14)], color=B_)
    dot(ax, 22, 14)
    ax.text(25, 35, "Shunt\nfield", fontsize=11, color=B_, va="center")
    line(ax, [(44, 62), (44, 40.4)], lw=1.6); meter(ax, 44, 38, "V", r=2.2); line(ax, [(44, 35.6), (44, 14)], lw=1.6)
    line(ax, [(56, 38), (70, 38)], lw=5, color="#757575")
    ax.add_patch(plt.Circle((76, 38), 7, fc="#bdbdbd", ec="black", lw=2))
    ax.text(76, 38, "pulley\nradius r", ha="center", va="center", fontsize=10)
    line(ax, [(69.5, 41), (69.5, 62)], color="#5d4037", lw=3)
    line(ax, [(82.5, 41), (82.5, 62)], color="#5d4037", lw=3)
    from matplotlib.patches import Arc
    ax.add_patch(Arc((76, 38), 13, 13, theta1=180, theta2=360, lw=3, color="#5d4037"))
    for x, t in [(69.5, "S1"), (82.5, "S2")]:
        box(ax, x - 3, 62, 6, 8, t, fc="#e3f2fd", fs=11)
        line(ax, [(x, 70), (x, 74)], lw=2)
    ax.text(90, 52, "belt / rope\nbrake", fontsize=11)
    ax.text(76, 26, "water cooling\nof pulley", ha="center", fontsize=10, va="top")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 75)
    box(ax2, 2, 4, 56, 66, "Calculation\n\nInput = V × I  (W)\n\nTorque T = (S1 − S2) × 9.81 × r\n(N·m, S in kg, r in m)\n\n"
        "Output = 2πNT / 60  (W)\n(N = speed in rpm,\ntachometer)\n\nη = Output / Input × 100 %",
        fc=PALE, fs=13)


def _starter(ax, four_point):
    from matplotlib.patches import Arc
    P = (40, 20)
    angs = np.linspace(150, 30, 7)
    def at(r, a):
        t = np.radians(a)
        return (P[0] + r * np.cos(t), P[1] + r * np.sin(t))
    studs = [at(28, a) for a in angs]
    for k, a in enumerate(angs):
        x, y = studs[k]
        ax.add_patch(plt.Rectangle((x - 1.3, y - 1.3), 2.6, 2.6, fc="#b87333", ec="black", zorder=5))
        line(ax, [studs[k], at(33, a)], lw=1.3)
        if k < len(angs) - 1:
            resistor(ax, at(33, a), at(33, angs[k + 1]), w=1.2, frac=0.55)
    ax.text(*at(38, 90), "starting resistance", ha="center", fontsize=11)
    ax.add_patch(Arc(P, 40, 40, theta1=30, theta2=150, lw=5, color="#f9a825", zorder=3))
    ax.text(*at(16, 90), "brass arc", ha="center", fontsize=10, color="#8d6e63")
    h = at(31, 160)
    line(ax, [P, h], lw=6, color="#5d4037")
    ax.add_patch(plt.Circle(P, 1.6, fc="black", zorder=7))
    ax.text(h[0] - 1, h[1] + 2, "handle\n(OFF)", fontsize=10, ha="center")
    nv = at(31, 22)
    ax.add_patch(plt.Rectangle((nv[0] - 1, nv[1] - 2.5), 5, 5, fc="#9e9e9e", ec="black", zorder=5))
    ax.text(nv[0] + 5, nv[1] + 2, "NVC", fontsize=12, weight="bold", color=B_)
    ax.text(nv[0] + 5, nv[1] - 2, "(holds handle\nat RUN)", fontsize=9, color=B_, va="top")
    tL, tF, tA, tN = (6, 0), (30, 0), (60, 0), (78, 0)
    terms = [("L", tL), ("F", tF), ("A", tA)] + ([("N", tN)] if four_point else [])
    for t, p in terms:
        terminal(ax, *p, r=1.2)
        ax.text(p[0], p[1] - 4.5, t, ha="center", fontsize=15, weight="bold")
    # L -> OLR -> pivot
    line(ax, [(6, 1.2), (6, 8), (12, 8)], color=POS, lw=2)
    coil(ax, (12, 8), (22, 8), turns=4, amp=1.2, color=PH, lw=2)
    ax.text(17, 11, "OLR", ha="center", fontsize=11, color=PH, weight="bold")
    line(ax, [(22, 8), (40, 8), P], color=POS, lw=2)
    # last stud -> A
    line(ax, [studs[-1], (studs[-1][0] + 6, studs[-1][1]), (studs[-1][0] + 6, 6), (60, 6), (60, 1.2)],
         color="#424242", lw=2)
    arc_end = at(20, 30)
    if four_point:
        line(ax, [at(20, 150), (14, at(20, 150)[1]), (14, 4), (30, 4), (30, 1.2)], color=B_, lw=2)
        coil(ax, (nv[0] + 4, nv[1]), (nv[0] + 4, nv[1] - 9), turns=4, amp=1, color=B_)
        line(ax, [arc_end, (nv[0] - 2, arc_end[1]), (nv[0] - 2, nv[1]), (nv[0] - 1, nv[1])], color=B_, lw=1.6)
        resistor(ax, (nv[0] + 4, nv[1] - 9), (nv[0] + 4, 6), w=1, frac=0.6, text="R", toff=2)
        line(ax, [(nv[0] + 4, 6), (78, 6), (78, 1.2)], color=B_, lw=1.6)
        note = "NVC + R across supply (arc → N):\nfield rheostat does not affect NVC"
    else:
        line(ax, [arc_end, (nv[0] - 2, arc_end[1]), (nv[0] - 2, nv[1]), (nv[0] - 1, nv[1])], color=B_, lw=1.6)
        coil(ax, (nv[0] + 4, nv[1]), (nv[0] + 4, nv[1] - 9), turns=4, amp=1, color=B_)
        line(ax, [(nv[0] + 4, nv[1] - 9), (nv[0] + 4, 3.5), (30, 3.5), (30, 1.2)], color=B_, lw=1.6)
        note = "NVC in series with shunt field (arc → NVC → F):\nfield weakening may release the handle"
    box(ax, 2, 60, 80, 9, note, fc=PALE, fs=11)


@diagram("Y2-D10", "DC motor starters – 3-point and 4-point (internal diagrams)")
def d10(fig):
    g = grid(fig, 1, 2, wspace=0.06, bottom=0.12)
    for k, (ttl, four) in enumerate([("3-point starter (L, F, A)", False), ("4-point starter (L, F, A, N)", True)]):
        ax = canvas_ax(fig.add_subplot(g[k]), 85, 70, ttl)
        _starter(ax, four)
        ax.set_ylim(-8, 70)
    footer(fig, "Both: handle moves from OFF across studs (cutting out resistance); NVC holds it at RUN; "
                "OLR shorts NVC on overload.")


@diagram("Y2-D12", "DC shunt motor speed control – field and armature control")
def d12(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit")
    dc_supply(ax, 8, 60, 12)
    box(ax, 14, 55, 14, 10, "Starter", fc="#fff3e0", fs=11, z=6)
    line(ax, [(28, 60), (88, 60)], color=POS)
    line(ax, [(14, 12), (88, 12)], color=NEG)
    dot(ax, 40, 60)
    rheostat(ax, (40, 60), (40, 44), text="Field\nrheostat", toff=-5)
    winding(ax, (40, 44), (40, 22), turns=6, color=B_)
    line(ax, [(40, 22), (40, 12)], color=B_)
    dot(ax, 40, 12)
    ax.text(43, 33, "Shunt field", fontsize=12, color=B_)
    dot(ax, 70, 60)
    rheostat(ax, (70, 60), (70, 46), text="Armature\nrheostat", toff=-5.5)
    top, bot = armature(ax, 70, 34, r=5.5, text="M")
    line(ax, [(70, 46), top], color=POS)
    line(ax, [bot, (70, 12)], color=NEG)
    dot(ax, 70, 12)
    meter(ax, 84, 36, "V", r=2.2)
    line(ax, [(84, 60), (84, 38.2)]); line(ax, [(84, 33.8), (84, 12)])
    dot(ax, 84, 60); dot(ax, 84, 12)
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["Method", "Effect"], ["Field control\n(R in field ↑)", "Flux ↓ → speed ↑\n(ABOVE normal)"],
                ["Armature control\n(R in armature ↑)", "V across Ra ↓ → speed ↓\n(BELOW normal)"]],
          [0.45, 0.55], fs=13, title="N ∝ (V − Ia·Ra) / Φ", row_h=0.18)
    ax2.text(0, 0.36, "• Never open the field while running\n  (speed rises dangerously).\n"
             "• Armature rheostat wastes power –\n  use for short periods.", transform=ax2.transAxes,
             fontsize=13, va="top")


@diagram("Y2-D14", "Simplex lap winding – developed diagram (4 poles, 12 coils)")
def d14(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.12)[0]), 150, 82)
    S, yb, dx, x0 = 12, 3, 8.6, 8
    top, bot, seg_y = 62, 32, 18
    pole_w = S * dx / 4
    for k in range(4):
        xs = x0 - dx / 2 + k * pole_w
        box(ax, xs + 2, 72, pole_w - 4, 6, "N" if k % 2 == 0 else "S",
            fc="#ef9a9a" if k % 2 == 0 else "#90caf9", fs=14, round_=False)
    ax.add_patch(plt.Rectangle((x0 + S * dx - dx / 2, 10), 3 * dx + 4, 70, fc="#f5f5f5", ec="none", zorder=0))
    ax.text(x0 + S * dx + dx, 77, "repeats\n(slots 1-3)", ha="center", fontsize=10, color="#777")
    cols = plt.cm.tab20(np.linspace(0, 1, S))
    for i in range(S):
        xt = x0 + i * dx
        xb = x0 + (i + yb) * dx + 2.6
        c = cols[i]
        alpha = 1.0
        line(ax, [(xt, bot), (xt, top)], color=c, lw=2.6)
        line(ax, [(xb, bot), (xb, top)], color=c, lw=2.6, ls="--")
        line(ax, [(xt, top), ((xt + xb) / 2, top + 6), (xb, top)], color=c, lw=2)
        line(ax, [(xt, bot), (x0 + i * dx + 1.3, seg_y + 3)], color=c, lw=2)
        line(ax, [(xb, bot), (x0 + (i + 1) * dx + 1.3, seg_y + 3)], color=c, lw=2)
        ax.text(xt + 1.3, 46, str(i + 1), fontsize=10, ha="center", va="center",
                bbox=dict(fc="white", ec="none", pad=0.5), zorder=8)
    for j in range(S + 1):
        x = x0 + j * dx + 1.3
        faded = j == S
        box(ax, x - dx / 2 + 0.6, seg_y - 3, dx - 1.2, 6, str(j % S + 1),
            fc="#eeeeee" if faded else "#ffe0b2", fs=11, round_=False)
    for k in range(4):
        x = x0 + 1.3 + (k * 3 + 1) * dx
        box(ax, x - 4, 4, 8, 5, "+" if k % 2 == 0 else "−", fc="#424242", color="white", fs=13, round_=False)
    ax.text(146, seg_y, "Commutator\nsegments", fontsize=12, va="center", ha="right")
    ax.text(146, 6.5, "Brushes", fontsize=12, va="center", ha="right")
    ax.text(146, 52, "slot No.\n— top layer\n- - bottom layer", fontsize=12, va="center", ha="right")
    footer(fig, "Coil span = 3 slots (one pole pitch). Each coil starts and ends on ADJACENT commutator segments. "
                "Parallel paths A = poles P = 4.")
