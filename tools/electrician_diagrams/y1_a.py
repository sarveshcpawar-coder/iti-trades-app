"""Year 1 – basic electricity, DC/AC circuits (D12–D33)."""
import numpy as np
import schemdraw.elements as elm

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram, grid,
                    circuit, canvas_ax, box, arrow, line, dot, label, graph, footer,
                    panel_title, lamp, meter, coil, resistor, capacitor, switch, cross,
                    table)


@diagram("Y1-D14", "Ohm's law – circuit with ammeter & voltmeter, and V-I graph")
def d14(fig):
    g = grid(fig, 1, 2, width_ratios=[1.35, 1], wspace=0.12, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Circuit", unit=3.5) as d:
        d += (bat := elm.Battery().up().length(5).label("DC supply\n0–12 V", loc="top"))
        d += elm.Switch().right().label("S")
        d += elm.MeterA().right().label("Ammeter", loc="bot", ofst=0.5)
        d += elm.ResistorVar().right().label("Rheostat", loc="top")
        d += elm.Dot()
        d.push()
        d += elm.Resistor().down().length(5).label("R = 10 Ω", loc="top")
        d += elm.Dot()
        d.pop()
        d += elm.Line().right().length(3)
        d += elm.MeterV().down().length(5).label("Voltmeter", loc="bot", ofst=0.5)
        d += elm.Line().left().length(3)
        d += elm.Line().left().tox(bat.start)
    a2 = graph(fig.add_subplot(g[1]), "V-I graph (R constant)", "Current I (A)",
               "Voltage V (V)")
    I = np.array([0, 0.2, 0.4, 0.6, 0.8, 1.0, 1.2])
    a2.plot(I, I * 10, "-o", color=NAVY, lw=2.5, ms=8)
    a2.annotate("slope = V / I = R", (0.8, 8), (0.1, 10.5), fontsize=15, color=SAFFRON,
                arrowprops=dict(arrowstyle="->", color=SAFFRON, lw=2))
    a2.set_xlim(0, 1.3)
    a2.set_ylim(0, 13)
    footer(fig, "Ohm's law: V = I × R  —  ammeter in series, voltmeter in parallel with R")


@diagram("Y1-D15", "Kirchhoff's laws – network with junctions and loops")
def d15(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Two-source network", unit=4) as d:
        d += (e1 := elm.Battery().up().length(6).label("E1\n12 V", loc="top"))
        d += (r1 := elm.Resistor().right().length(5).label("R1 = 4 Ω"))
        d += elm.CurrentLabelInline(direction="in").at(r1).label("I1", loc="bot")
        d += (ja := elm.Dot().label("A", loc="top"))
        d.push()
        d += (r3 := elm.Resistor().down().length(4).label("R3 = 2 Ω", loc="bot"))
        d += (l3 := elm.Line().down().length(2))
        d += elm.CurrentLabelInline(direction="in").at(l3).label("I3", loc="bot")
        d += (jb := elm.Dot().label("B", loc="bot"))
        d.pop()
        d += (r2 := elm.Resistor().right().length(5).label("R2 = 6 Ω"))
        d += elm.CurrentLabelInline(direction="out").at(r2).label("I2", loc="bot")
        d += (e2 := elm.Battery().down().length(6).reverse().label("E2\n6 V", loc="top"))
        d += (bl2 := elm.Line().left().tox(jb.start))
        d += (bl1 := elm.Line().left().tox(e1.start))
        d += elm.LoopCurrent([r1, r3, bl1, e1], direction="cw", pad=0.6).label("Loop 1", fontsize=15)
        d += elm.LoopCurrent([r2, e2, bl2, r3], direction="cw", pad=0.6).label("Loop 2", fontsize=15)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 40, 56, 26, "KCL (junction A)\nCurrent in = current out\nI1 + I2 = I3",
        fc=LIGHT, fs=16)
    box(ax2, 2, 6, 56, 30, "KVL (any closed loop)\nΣ EMF = Σ IR drops\n\nLoop 1: E1 = I1·R1 + I3·R3\n"
        "Loop 2: E2 = I2·R2 + I3·R3", fc=PALE, fs=15)
    footer(fig, "Mark junctions and loop directions first, then write one equation per loop.")


@diagram("Y1-D16", "Series and parallel resistor circuits with meters")
def d16(fig):
    g = grid(fig, 1, 2, wspace=0.12, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Series: same current, voltages add") as d:
        d += (b := elm.Battery().up().label("V", loc="bot"))
        d += elm.MeterA().right().label("A", loc="top", ofst=0.5)
        rs = []
        for name in ["R1", "R2", "R3"]:
            d += (r := elm.Resistor().right().label(name, loc="bot"))
            rs.append(r)
        d += elm.Line().down()
        d += elm.Line().left().tox(b.start)
        for i, r in enumerate(rs):
            d += elm.Line().up().at(r.start).length(1.6)
            d += elm.MeterV().right().length(3).label(f"V{i+1}", loc="top", ofst=0.5)
            d += elm.Line().down().toy(r.end)
    ax2 = fig.add_subplot(g[1])
    with circuit(ax2, "Parallel: same voltage, currents add") as d:
        d += (b := elm.Battery().up().length(5).label("V", loc="bot"))
        d += elm.MeterA().right().label("A (total)", loc="top", ofst=0.5)
        d += elm.Dot()
        for i, name in enumerate(["R1", "R2", "R3"]):
            d.push()
            d += elm.MeterA().down().length(2.5).label(f"A{i+1}", loc="bot", ofst=0.4)
            d += elm.Resistor().down().length(2.5).label(name, loc="bot")
            d += (bot := elm.Dot() if i < 2 else elm.Line().length(0))
            d.pop()
            if i < 2:
                d += elm.Line().right().length(3)
                d += elm.Dot()
        d += elm.Line().left().at(bot.end).tox(b.start)
    footer(fig, "Series: Rt = R1 + R2 + R3   (I same, V = V1+V2+V3)      "
                "Parallel: 1/Rt = 1/R1 + 1/R2 + 1/R3   (V same, I = I1+I2+I3)")


@diagram("Y1-D12", "Underground cable – layers and straight-through joint stages")
def d12(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.4], wspace=0.08, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 60, "Cross-section (3½-core XLPE, armoured)")
    import matplotlib.pyplot as plt
    cx, cy = 28, 30
    rings = [(26, "#333333", "Outer PVC sheath"), (23.5, "#9e9e9e", "Steel wire / strip armour"),
             (21.5, "#424242", "Inner sheath (bedding)"), (19.5, "#e0e0e0", "Filler")]
    for r, c, _ in rings:
        ax.add_patch(plt.Circle((cx, cy), r, color=c, zorder=1))
    cores = [(0, 8, R_, 10), (120, 8, Y_, 10), (240, 8, B_, 10), (60, 4.5, "#222222", 14.5)]
    for ang, rr, c, dist in cores:
        a = np.radians(ang + 90)
        x, y = cx + dist * np.cos(a), cy + dist * np.sin(a)
        ax.add_patch(plt.Circle((x, y), rr, color=c, zorder=2))
        ax.add_patch(plt.Circle((x, y), rr * 0.6, color="#b87333", zorder=3))
    names = ["Outer PVC sheath", "Armour", "Inner sheath", "Filler",
             "XLPE insulation (R Y B)", "Copper/Al conductor", "Reduced neutral"]
    tips = [(cx + 25, cy + 4), (cx + 22.6, cy - 6), (cx + 20.7, cy - 12), (cx + 6, cy - 16),
            (cx - 8.7 + 6, cy - 5), (cx - 8.7, cy - 5), (cx + 8.7 + 4, cy + 5)]
    ys = [58, 52, 46, 8, 3, -3, -9]
    for n, t, yy in zip(names[:4], tips[:4], ys[:4]):
        ax.annotate(n, t, (55, yy), fontsize=14, ha="left", va="center",
                    arrowprops=dict(arrowstyle="-", color=NAVY, lw=1.2))
    ax.set_xlim(0, 100)
    ax.text(2, -4, "Cores: Red, Yellow, Blue + reduced neutral (black).\n"
            "Copper/aluminium conductor inside each core.", fontsize=14, va="top")
    ax.set_ylim(-14, 60)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 100, 70, "Straight-through joint – stages")
    steps = ["1. Mark & remove outer sheath and armour (keep armour ends for bonding)",
             "2. Remove inner sheath and fillers; spread cores",
             "3. Strip insulation to half ferrule length + 5 mm",
             "4. Fit & crimp connector (ferrule) on each core",
             "5. Fill gaps / wrap insulating tape; fit heat-shrink tube on each core",
             "6. Bond armour across joint with earth braid / copper strap",
             "7. Fit outer heat-shrink sleeve (or resin kit) over whole joint",
             "8. Megger test core–core & core–armour before energising"]
    for i, t in enumerate(steps):
        y = 64 - i * 8
        box(ax2, 1, y - 3.2, 98, 6.4, "", fc=(LIGHT if i % 2 else PALE), lw=1.2)
        ax2.text(3, y, t, fontsize=13, va="center")


@diagram("Y1-D13", "Megger (insulation tester) connections on a cable")
def d13(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    import matplotlib.pyplot as plt
    for k, (ttl, tgt) in enumerate([("Core to core", "core"), ("Core to armour (earth)", "arm")]):
        ax = canvas_ax(fig.add_subplot(g[k]), 70, 60, ttl)
        box(ax, 2, 32, 22, 20, "", fc="#fff8e1")
        ax.text(13, 46, "MEGGER", ha="center", fontsize=14, weight="bold")
        ax.text(13, 40, "500 V / 1 kV", ha="center", fontsize=12)
        ax.add_patch(plt.Circle((8, 34.5), 1.1, fc="white", ec="black", lw=2, zorder=5))
        ax.add_patch(plt.Circle((18, 34.5), 1.1, fc="white", ec="black", lw=2, zorder=5))
        ax.text(8, 37.5, "L", ha="center", fontsize=13, weight="bold")
        ax.text(18, 37.5, "E", ha="center", fontsize=13, weight="bold")
        # cable end
        ax.add_patch(plt.Rectangle((40, 18), 26, 12, fc="#9e9e9e", ec="black", lw=2))
        ax.add_patch(plt.Rectangle((40, 20), 26, 8, fc="#424242", ec="black", lw=1))
        for i, c in enumerate([R_, Y_, B_]):
            line(ax, [(66, 21.5 + i * 2.5), (74 - i, 21.5 + i * 2.5 + 8 + i * 3)], color=c, lw=5)
        ends = [(74, 29.5), (73, 35), (72, 40.5)]
        ax.text(41, 15, "Armour", fontsize=12)
        ax.set_xlim(0, 80)
        line(ax, [(8, 33.4), (8, 10), (74, 10), (74, 29.5)], color=PH, lw=2.5)
        if tgt == "core":
            line(ax, [(18, 33.4), (18, 8), (79, 8), (79, 35), (73, 35)], color=NAVY, lw=2.5)
            ax.text(40, 3, "L → Red core, E → Yellow core\nRepeat R–Y, Y–B, B–R", fontsize=13)
        else:
            line(ax, [(18, 33.4), (18, 6), (44, 6), (44, 18)], color=EA, lw=2.5)
            ax.text(40, 1, "L → each core in turn, E → armour\nOther cores also tied to armour",
                    fontsize=13)
        ax.set_ylim(-6, 56)
    footer(fig, "Cable must be dead and isolated. Good insulation: ≥ 1 MΩ (LT cable usually much higher).")


@diagram("Y1-D17", "Open and short faults in series and parallel lamp circuits")
def d17(fig):
    g = grid(fig, 2, 2, hspace=0.25, wspace=0.08)
    cases = [("Series – OPEN fault", "series", "open", "All lamps OFF (circuit broken)"),
             ("Series – SHORT across L2", "series", "short", "L2 OFF, L1 & L3 brighter"),
             ("Parallel – OPEN in L2 branch", "par", "open", "Only L2 OFF, others normal"),
             ("Parallel – SHORT across L2", "par", "short", "Fuse blows – ALL OFF")]
    for k, (ttl, kind, fault, res) in enumerate(cases):
        ax = canvas_ax(fig.add_subplot(g[k]), 80, 40, ttl)
        line(ax, [(5, 30), (5, 8)])
        ax.text(2, 19, "~\n230 V", fontsize=12, ha="center", va="center")
        if kind == "series":
            line(ax, [(5, 30), (75, 30), (75, 8), (5, 8)])
            for i, x in enumerate([22, 40, 58]):
                on = fault == "short" and i != 1
                lamp(ax, x, 30, on=on)
                ax.text(x, 34.5, f"L{i+1}", ha="center", fontsize=13)
            if fault == "open":
                ax.add_patch(__import__("matplotlib.pyplot").pyplot.Rectangle((48, 28), 3, 4, fc="white", ec="white", zorder=6))
                cross(ax, 49.5, 30)
                ax.text(49.5, 23, "break", color=PH, ha="center", fontsize=12)
            else:
                line(ax, [(36, 30), (36, 24), (44, 24), (44, 30)], color=PH, lw=3.5)
                ax.text(40, 20.5, "short", color=PH, ha="center", fontsize=12)
        else:
            line(ax, [(5, 30), (12, 30)])
            ax.add_patch(__import__("matplotlib.pyplot").pyplot.Rectangle((12, 28.8), 6, 2.4, fc="white", ec="black", lw=2, zorder=5))
            ax.text(15, 34, "Fuse", ha="center", fontsize=12)
            if fault == "short":
                cross(ax, 15, 30, s=1.2)
            line(ax, [(18, 30), (70, 30)])
            line(ax, [(5, 8), (70, 8)])
            for i, x in enumerate([30, 50, 70]):
                line(ax, [(x, 30), (x, 8)])
                on = (fault == "open" and i != 1)
                lamp(ax, x, 19, on=on)
                ax.text(x + 4, 19, f"L{i+1}", fontsize=13, va="center")
                dot(ax, x, 30)
                dot(ax, x, 8)
            if fault == "open":
                cross(ax, 50, 26)
            else:
                line(ax, [(50, 26), (45, 26), (45, 12), (50, 12)], color=PH, lw=3.5)
                ax.text(43, 19, "short", color=PH, ha="right", fontsize=12)
        box(ax, 8, -2, 64, 6, res, fc=PALE, fs=13, lw=1.2)
        ax.set_ylim(-3, 38)


@diagram("Y1-D18", "Wheatstone bridge")
def d18(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.05, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Bridge circuit", unit=4) as d:
        d += (p := elm.Resistor().theta(45).label("P", loc="top"))
        d += (b := elm.Dot().label("B", loc="top"))
        d += (q := elm.Resistor().theta(-45).label("Q", loc="top"))
        d += (c := elm.Dot().label("C", loc="right"))
        d += (s_ := elm.Resistor().theta(-135).label("S (unknown)", loc="bot"))
        d += (dd := elm.Dot().label("D", loc="bot"))
        d += (r := elm.ResistorVar().theta(135).label("R (known, variable)", loc="bot"))
        d += elm.Dot().label("A", loc="top")
        d += elm.MeterArrow().endpoints(b.center, dd.center).label("G", loc="bot", ofst=0.3)
        d += elm.Line().at(p.start).left().length(2.5)
        d += elm.Line().down().length(5.5)
        d += elm.Switch().right().length(2.5).label("S")
        d += elm.Battery().right().length(2.5).label("E")
        d += elm.Line().right().tox(q.end[0] + 2.5)
        d += elm.Line().up().toy(q.end)
        d += elm.Line().left().tox(q.end)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 38, 56, 26, "Balance condition\n(galvanometer reads zero)\n\nP / Q = R / S",
        fc=LIGHT, fs=17)
    box(ax2, 2, 6, 56, 26, "Unknown resistance\n\nS = R × Q / P", fc=PALE, fs=18)
    footer(fig, "Adjust R until G shows no deflection, then calculate S.")


@diagram("Y1-D20", "Series-parallel combination circuit")
def d20(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "R1 in series with (R2 ∥ R3)", unit=4) as d:
        d += (b := elm.Battery().up().length(6).label("V = 12 V", loc="top"))
        d += elm.MeterA().right().label("A", loc="bot", ofst=0.5)
        d += elm.Resistor().right().label("R1 = 2 Ω")
        d += elm.Dot()
        d.push()
        d += elm.Resistor().down().length(6).label("R2 = 6 Ω", loc="bot")
        d += (n := elm.Dot())
        d.pop()
        d += elm.Line().right().length(4)
        d += elm.Resistor().down().length(6).label("R3 = 3 Ω", loc="bot")
        d += elm.Line().left().length(4)
        d += elm.Line().left().tox(b.start)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Step 1: R2 ∥ R3\n= (6 × 3) / (6 + 3) = 2 Ω\n\n"
        "Step 2: Rt = R1 + 2\n= 2 + 2 = 4 Ω\n\nStep 3: I = V / Rt\n= 12 / 4 = 3 A",
        fc=PALE, fs=17)
    footer(fig, "Reduce parallel groups first, then add series resistances.")


@diagram("Y1-D21", "Magnetic field of a bar magnet and a solenoid (right-hand grip rule)")
def d21(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    ax = fig.add_subplot(g[0])
    import matplotlib.pyplot as plt
    x, y = np.meshgrid(np.linspace(-6, 6, 300), np.linspace(-4.5, 4.5, 240))
    def field(x0, q):
        dx, dy = x - x0, y
        r3 = (dx ** 2 + dy ** 2) ** 1.5 + 1e-9
        return q * dx / r3, q * dy / r3
    bx1, by1 = field(1.8, 1)
    bx2, by2 = field(-1.8, -1)
    bx, by = bx1 + bx2, by1 + by2
    inside = (np.abs(x) < 2.2) & (np.abs(y) < 0.7)
    bx[inside] = np.nan
    seeds = [(2.3, s) for s in np.linspace(-0.6, 0.6, 7)] + [(2.3, 0.0)]
    ax.streamplot(x, y, bx, by, color=NAVY, density=1.1, linewidth=1.3, arrowsize=1.4)
    ax.add_patch(plt.Rectangle((-2.2, -0.7), 2.2, 1.4, color="#1565c0", zorder=5))
    ax.add_patch(plt.Rectangle((0, -0.7), 2.2, 1.4, color="#c62828", zorder=5))
    ax.text(-1.1, 0, "S", color="white", fontsize=22, weight="bold", ha="center", va="center", zorder=6)
    ax.text(1.1, 0, "N", color="white", fontsize=22, weight="bold", ha="center", va="center", zorder=6)
    ax.set_aspect("equal")
    ax.axis("off")
    panel_title(ax, "Bar magnet: lines leave N, enter S")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 80, 60, "Solenoid: right-hand grip rule")
    for i in range(8):
        xc = 22 + i * 5
        ax2.add_patch(__import__("matplotlib.patches").patches.Ellipse((xc, 30), 4, 16, fill=False, ec="#b87333", lw=3))
    line(ax2, [(22, 22), (14, 22), (14, 10)], color=PH, lw=2.5)
    line(ax2, [(57, 22), (66, 22), (66, 10)], color=NE, lw=2.5)
    ax2.text(14, 7, "+", fontsize=20, ha="center", color=PH, weight="bold")
    ax2.text(66, 7, "−", fontsize=20, ha="center", weight="bold")
    arrow(ax2, (30, 41), (40, 41), color=PH)
    ax2.text(35, 44, "current I", ha="center", fontsize=13, color=PH)
    ax2.text(60, 30, "N", fontsize=26, weight="bold", color=R_, va="center")
    ax2.text(15, 30, "S", fontsize=26, weight="bold", color=B_, va="center")
    arrow(ax2, (25, 30), (55, 30), color=NAVY, lw=3)
    ax2.text(40, 26, "B inside", ha="center", fontsize=13, color=NAVY)
    box(ax2, 4, 48, 72, 10, "Curl right-hand fingers in the direction of current;\n"
        "the thumb points to the N pole.", fc=PALE, fs=13)
    footer(fig, "Field lines never cross; closer lines mean a stronger field.")


@diagram("Y1-D23", "Choke: resistance by DC and impedance by AC")
def d23(fig):
    g = grid(fig, 1, 3, width_ratios=[1, 1, 0.8], wspace=0.08, bottom=0.1)
    for k, (ttl, src) in enumerate([("DC test → R = V / I", "dc"), ("AC test → Z = V / I", "ac")]):
        ax = fig.add_subplot(g[k])
        with circuit(ax, ttl, unit=3) as d:
            if src == "dc":
                d += (s := elm.Battery().up().length(5).label("DC\n12 V", loc="top"))
            else:
                d += (s := elm.SourceSin().up().length(5).label("AC (variac)\n0–230 V", loc="top"))
            d += elm.MeterA().right().label("A", loc="bot", ofst=0.5)
            d += elm.Line().right().length(2)
            d += elm.Dot()
            d.push()
            d += elm.Inductor2(loops=4).down().length(5).label("Choke", loc="bot")
            d += elm.Dot()
            d.pop()
            d += elm.Line().right().length(3)
            d += elm.MeterV().down().length(5).label("V", loc="bot", ofst=0.5)
            d += elm.Line().left().length(3)
            d += elm.Line().left().tox(s.start)
    ax3 = canvas_ax(fig.add_subplot(g[2]), 40, 70)
    box(ax3, 1, 8, 38, 56, "Calculation\n\nR = Vdc / Idc\nZ = Vac / Iac\n\n"
        "XL = √(Z² − R²)\n\nL = XL / (2πf)\n(f = 50 Hz)", fc=PALE, fs=15)
    footer(fig, "Use a low DC voltage for the R test – the choke has very little DC resistance.")


@diagram("Y1-D24", "Types of capacitors and series / parallel grouping")
def d24(fig):
    import matplotlib.pyplot as plt
    from matplotlib.patches import Ellipse, FancyBboxPatch
    g = grid(fig, 2, 1, height_ratios=[1, 1.1], hspace=0.2)
    ax = canvas_ax(fig.add_subplot(g[0]), 140, 40, "Common types")
    xs = [12, 40, 68, 96, 124]
    names = ["Ceramic disc\n(pF–nF, non-polar)", "Electrolytic\n(µF, POLARISED)",
             "Polyester / PPC film\n(fan & motor run)", "Motor start\n(electrolytic, AC)",
             "Variable (gang)\n(tuning)"]
    ax.add_patch(plt.Circle((xs[0], 26), 6, color="#e67e22"))
    ax.add_patch(plt.Rectangle((xs[1] - 5, 17), 10, 16, color="#1e3a8a"))
    ax.add_patch(plt.Rectangle((xs[1] + 2, 17), 2, 16, color="#cbd5e1"))
    ax.text(xs[1] + 3, 25, "−", fontsize=14, ha="center", va="center")
    ax.add_patch(FancyBboxPatch((xs[2] - 8, 18), 16, 14, boxstyle="round,pad=0.3", color="#424242"))
    ax.text(xs[2], 25, "2.5 µF\n440 V", color="white", ha="center", va="center", fontsize=11)
    ax.add_patch(plt.Rectangle((xs[3] - 6, 15), 12, 20, color="#111111"))
    ax.text(xs[3], 25, "MFD\n200", color="white", ha="center", va="center", fontsize=11)
    for i in range(5):
        ax.add_patch(plt.Rectangle((xs[4] - 7 + i * 3, 18), 1.2, 14, color="#9e9e9e"))
    for x in xs:
        line(ax, [(x - 2, 15), (x - 2, 9)], color="#777777", lw=2)
        line(ax, [(x + 2, 15), (x + 2, 9)], color="#777777", lw=2)
    for x, n in zip(xs, names):
        ax.text(x, 4, n, ha="center", va="center", fontsize=12)
    g2 = g[1].subgridspec(1, 2, wspace=0.1)
    a1 = fig.add_subplot(g2[0])
    with circuit(a1, "Series:  1/Ct = 1/C1 + 1/C2 + 1/C3", unit=3) as d:
        d += (b := elm.Battery().up().length(4).label("V", loc="top"))
        for n in ["C1", "C2", "C3"]:
            d += elm.Capacitor().right().label(n)
        d += elm.Line().down().length(4)
        d += elm.Line().left().tox(b.start)
    a2 = fig.add_subplot(g2[1])
    with circuit(a2, "Parallel:  Ct = C1 + C2 + C3", unit=3) as d:
        d += (b := elm.Battery().up().length(4).label("V", loc="top"))
        d += elm.Line().right().length(2)
        for i, n in enumerate(["C1", "C2", "C3"]):
            d += elm.Dot()
            d.push()
            d += elm.Capacitor().down().length(4).label(n, loc="bot")
            d.pop()
            if i < 2:
                d += elm.Line().right().length(3)
        d += elm.Line().at((2, 0)).left().length(2)
        d += elm.Line().at((2, 0)).right().length(6)


@diagram("Y1-D25", "R-L-C series circuit and voltage phasor triangle")
def d25(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Series circuit (same current I)", unit=3) as d:
        d += (s := elm.SourceSin().up().length(6).label("AC\n230 V\n50 Hz", loc="top"))
        d += elm.MeterA().right().label("A", loc="bot", ofst=0.5)
        parts = [(elm.Resistor, "R", "VR"), (elm.Inductor2, "L", "VL"), (elm.Capacitor, "C", "VC")]
        es = []
        for cls, n, v in parts:
            e = cls().right().length(3.5).label(n, loc="bot")
            d += e
            es.append((e, v))
        d += elm.Line().down().length(6)
        d += elm.Line().left().tox(s.start)
        for e, v in es:
            d += elm.Line().up().at(e.start).length(1.8)
            d += elm.MeterV().right().length(3.5).label(v, loc="top", ofst=0.5)
            d += elm.Line().down().toy(e.end)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 70, 70, "Phasor diagram (XL > XC)")
    o = (10, 22)
    arrow(ax2, o, (60, 22), color=NAVY, lw=2.5)
    ax2.text(61, 22, "I", fontsize=16, va="center", color=NAVY, weight="bold")
    arrow(ax2, o, (42, 22), color=GREEN, lw=4)
    ax2.text(26, 18, "VR = IR", fontsize=14, ha="center", color="#2e7d32")
    arrow(ax2, o, (10, 62), color=PH, lw=3)
    ax2.text(7, 62, "VL", fontsize=14, ha="right", color=PH)
    arrow(ax2, o, (10, 4), color=B_, lw=3)
    ax2.text(7, 4, "VC", fontsize=14, ha="right", color=B_)
    arrow(ax2, (42, 22), (42, 44), color="#6a1b9a", lw=3)
    ax2.text(44, 33, "VL − VC", fontsize=14, color="#6a1b9a")
    arrow(ax2, o, (42, 44), color="black", lw=3.5)
    ax2.text(22, 38, "V", fontsize=18, weight="bold")
    ax2.text(18, 25.5, "φ", fontsize=16)
    box(ax2, 46, 50, 23, 18, "V = √(VR² + (VL−VC)²)\nZ = √(R² + (XL−XC)²)\ncos φ = R / Z",
        fc=PALE, fs=11)
    footer(fig, "V ≠ VR + VL + VC arithmetically – voltages add as phasors.")


@diagram("Y1-D26", "R-L-C parallel circuit with branch ammeters")
def d26(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Parallel circuit (same voltage V)", unit=3) as d:
        d += (s := elm.SourceSin().up().length(8).label("AC\n230 V", loc="top"))
        d += elm.MeterA().right().label("A (I total)", loc="top", ofst=0.5)
        d += elm.Line().right().length(1)
        for i, (cls, n, a) in enumerate([(elm.Resistor, "R", "IR"), (elm.Inductor2, "L", "IL"),
                                         (elm.Capacitor, "C", "IC")]):
            d += elm.Dot()
            d.push()
            d += elm.MeterA().down().length(3).label(a, loc="bot", ofst=0.4)
            d += cls().down().length(5).label(n, loc="bot")
            d.pop()
            if i < 2:
                d += elm.Line().right().length(4)
        d += elm.Line().at(s.start).right().length(13)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "IR in phase with V\nIL lags V by 90°\nIC leads V by 90°\n\n"
        "I = √(IR² + (IL − IC)²)\n\ncos φ = IR / I\n\nAt resonance IL = IC,\nI is minimum (= IR)",
        fc=PALE, fs=16)


@diagram("Y1-D27", "Wattmeter connection – current coil in series, pressure coil across supply")
def d27(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.08)[0]), 150, 80)
    import matplotlib.pyplot as plt
    line(ax, [(10, 60), (40, 60)], color=PH, lw=3)
    line(ax, [(10, 15), (130, 15)], color=NE, lw=3)
    ax.text(6, 60, "L", fontsize=18, weight="bold", color=PH, va="center")
    ax.text(6, 15, "N", fontsize=18, weight="bold", va="center")
    ax.text(3, 37, "1-phase\n230 V AC", fontsize=13, va="center")
    box(ax, 40, 30, 50, 42, "", fc="#fffaf0", ec=NAVY, lw=2.5)
    ax.text(65, 68, "WATTMETER", ha="center", fontsize=15, weight="bold", color=NAVY)
    for x, t in [(42, "M"), (88, "L"), (55, "C"), (75, "V")]:
        yy = 60 if t in "ML" else 33
        ax.add_patch(plt.Circle((x, yy), 1.2, fc="white", ec="black", lw=2, zorder=6))
        ax.text(x, yy + (3 if t in "ML" else -3.5), t, ha="center", fontsize=15, weight="bold")
    coil(ax, (46, 60), (84, 60), turns=6, amp=2.2, color=PH, lw=3.5)
    line(ax, [(43.2, 60), (46, 60)], color=PH, lw=3)
    line(ax, [(84, 60), (86.8, 60)], color=PH, lw=3)
    ax.text(65, 53.5, "Current coil (CC) – thick, few turns", ha="center", fontsize=12, color=PH)
    coil(ax, (75, 36), (75, 50), turns=8, amp=1.2, color=B_, lw=1.8)
    line(ax, [(75, 34.2), (75, 36)], color=B_)
    line(ax, [(55, 34.2), (55, 50), (75, 50)], color=B_)
    ax.text(77, 43, "Pressure coil (PC)\nthin, many turns", fontsize=12, color=B_, va="center")
    line(ax, [(42, 60), (42, 46), (55, 46)], color=NAVY, lw=2, ls="--")
    ax.text(44, 42, "M–C link", fontsize=11, color=NAVY)
    line(ax, [(75, 31.8), (75, 15)], color=B_, lw=2.5)
    dot(ax, 75, 15)
    line(ax, [(88, 60), (130, 60)], color=PH, lw=3)
    box(ax, 115, 27, 20, 22, "LOAD\n(lamp /\nheater)", fc=PALE, fs=13)
    line(ax, [(125, 60), (125, 49)], color=PH, lw=3)
    line(ax, [(125, 27), (125, 15)], color=NE, lw=3)
    footer(fig, "CC (M–L) in series with the load; PC (C–V) across the supply. Power P = V I cos φ.")


@diagram("Y1-D28", "3-phase load with capacitor bank for power factor improvement")
def d28(fig):
    import matplotlib.pyplot as plt
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 120, 80, "Connection")
    ys = [70, 64, 58]
    for y, c, n in zip(ys, [R_, Y_, B_], "RYB"):
        line(ax, [(4, y), (116, y)], color=c, lw=3)
        ax.text(1, y, n, color=c, fontsize=15, weight="bold", va="center")
    box(ax, 12, 54, 14, 20, "TPN\nswitch", fc="white", fs=13, z=6)
    box(ax, 32, 54, 18, 20, "kW / PF\nmeter", fc=LIGHT, fs=13, z=6)
    for i, y in enumerate(ys):
        x = 66 + i * 4
        line(ax, [(x, y), (x, 38)], color=[R_, Y_, B_][i], lw=2.5)
        dot(ax, x, y)
    ax.add_patch(plt.Circle((70, 28), 11, fc=LIGHT, ec="black", lw=2.5, zorder=6))
    ax.text(70, 28, "M\n3~", ha="center", va="center", fontsize=20, weight="bold", zorder=7)
    ax.text(70, 10, "Induction motor\n(lagging PF ≈ 0.7)", ha="center", fontsize=13)
    xs = [92, 102, 112]
    for i, (x, y) in enumerate(zip(xs, ys)):
        line(ax, [(x, y), (x, 50)], color=[R_, Y_, B_][i], lw=2.5)
        dot(ax, x, y)
    box(ax, 88, 44, 28, 6, "Contactor", fc="white", fs=12, z=6)
    tri = [(92, 38), (112, 38), (102, 20)]
    for x, t in zip(xs, [tri[0], tri[2], tri[1]]):
        pass
    line(ax, [(92, 44), (92, 38)], color=R_, lw=2.5)
    line(ax, [(112, 44), (112, 38)], color=B_, lw=2.5)
    line(ax, [(102, 44), (102, 41), (118, 41), (118, 20), (102, 20)], color=Y_, lw=2.5)
    capacitor(ax, tri[0], tri[1], gap=1.2, plate=4)
    capacitor(ax, tri[1], tri[2], gap=1.2, plate=4)
    capacitor(ax, tri[2], tri[0], gap=1.2, plate=4)
    for p in tri:
        dot(ax, *p)
    ax.text(102, 10, "Capacitor bank\n(delta connected)", ha="center", fontsize=13)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 80, "Power triangle")
    o = (6, 62)
    arrow(ax2, o, (48, 62), color=NAVY, lw=3)
    ax2.text(27, 65, "kW (unchanged)", ha="center", fontsize=13, color=NAVY)
    arrow(ax2, (48, 62), (48, 22), color=PH, lw=3)
    ax2.text(50, 26, "kVAR\nbefore", fontsize=13, color=PH)
    arrow(ax2, o, (48, 22), color=PH, lw=2, ls="--")
    ax2.text(14, 36, "kVA before", fontsize=13, color=PH)
    arrow(ax2, o, (48, 50), color=GREEN, lw=3)
    ax2.text(50, 52, "kVAR\nafter", fontsize=13, color=GREEN)
    ax2.text(18, 52, "kVA after", fontsize=13, color=GREEN)
    box(ax2, 2, 2, 56, 12, "Capacitor kVAR cancels part of the\nmotor kVAR → PF rises to ≈ 0.95",
        fc=PALE, fs=13)


@diagram("Y1-D29", "Phase sequence meter and the effect of a broken neutral")
def d29(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.08)
    import matplotlib.pyplot as plt
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 70, "Phase sequence indicator")
    ax.add_patch(plt.Circle((35, 38), 18, fc="#fafafa", ec="black", lw=2.5))
    ax.add_patch(plt.Circle((35, 38), 10, fc="#cfd8dc", ec="black", lw=1.5))
    for a in range(0, 360, 45):
        r = np.radians(a)
        line(ax, [(35, 38), (35 + 10 * np.cos(r), 38 + 10 * np.sin(r))], color="#607d8b", lw=1.5)
    from matplotlib.patches import FancyArrowPatch
    ax.add_patch(FancyArrowPatch((22, 52), (48, 52), connectionstyle="arc3,rad=-0.45",
                                 arrowstyle="-|>", mutation_scale=22, lw=2.5, color=GREEN))
    ax.text(35, 62, "Clockwise = R-Y-B correct", ha="center", fontsize=13, color=GREEN)
    for i, (n, c) in enumerate(zip("RYB", [R_, Y_, B_])):
        x = 21 + i * 14
        ax.add_patch(plt.Circle((x, 14), 2, color=c))
        ax.text(x, 9, n, ha="center", fontsize=15, weight="bold", color=c)
        line(ax, [(x, 16), (x, 22)], color=c, lw=2.5)
    ax.text(35, 2, "Anticlockwise → interchange any two phases", ha="center", fontsize=13, color=PH)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 80, 70, "Broken neutral – unbalanced star load")
    for i, (n, c) in enumerate(zip("RYB", [R_, Y_, B_])):
        y = 60 - i * 7
        line(ax2, [(4, y), (20 + i * 18, y), (20 + i * 18, 34)], color=c, lw=2.5)
        ax2.text(1, y, n, color=c, fontsize=14, weight="bold", va="center")
    line(ax2, [(4, 39), (13, 39)], color=NE, lw=2.5)
    ax2.text(1, 39, "N", fontsize=14, weight="bold", va="center")
    cross(ax2, 15.5, 39)
    ax2.text(15.5, 43, "broken", fontsize=12, color=PH, ha="center")
    loads = [("1 lamp", 20), ("3 lamps", 38), ("6 lamps", 56)]
    for (t, x) in loads:
        lamp(ax2, x, 28, on=True)
        ax2.text(x + 3.5, 28, t, fontsize=12, va="center")
        line(ax2, [(x, 25.8), (x, 16)])
    line(ax2, [(18, 39), (64, 39), (64, 16), (20, 16)], color=NE, lw=2, ls=":")
    line(ax2, [(20, 16), (56, 16)])
    ax2.text(38, 12, "star point floats", ha="center", fontsize=12)
    box(ax2, 2, -2, 76, 10, "Lightly loaded phase gets HIGH voltage (up to ~400 V) →\n"
        "lamps/appliances burn; heavily loaded phase gets LOW voltage.", fc=PALE, fs=12)
    ax2.set_ylim(-3, 70)


@diagram("Y1-D30", "Star and delta connected lamp loads with meters")
def d30(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    ys = [60, 53, 46]
    for k, kind in enumerate(["star", "delta"]):
        ax = canvas_ax(fig.add_subplot(g[k]), 80, 70, "Star (Y)" if kind == "star" else "Delta (Δ)")
        for y, c, n in zip(ys, [R_, Y_, B_], "RYB"):
            line(ax, [(4, y), (76, y)], color=c, lw=2.5)
            ax.text(1, y, n, color=c, fontsize=14, weight="bold", va="center")
        meter(ax, 12, 60, "A", fc="white")
        ax.text(12, 64, "IL", ha="center", fontsize=13)
        if kind == "star":
            xs = [30, 46, 62]
            for x, y, c in zip(xs, ys, [R_, Y_, B_]):
                line(ax, [(x, y), (x, 18)], color=c, lw=2.5)
                dot(ax, x, y)
                lamp(ax, x, 30)
            line(ax, [(30, 18), (62, 18)], lw=2.5)
            for x in xs:
                dot(ax, x, 18)
            ax.text(64, 15, "star point", fontsize=12)
            line(ax, [(46, 18), (46, 8), (4, 8)], color=NE, lw=2.5)
            ax.text(1, 8, "N", fontsize=14, weight="bold", va="center")
            line(ax, [(30, 40), (22, 40), (22, 32.2)], color="#555555", lw=1.8)
            meter(ax, 22, 30, "V", r=2.2, fc=PALE)
            line(ax, [(22, 27.8), (22, 18), (30, 18)], color="#555555", lw=1.8)
            dot(ax, 30, 40)
            ax.text(18.5, 30, "VP", ha="right", fontsize=13, va="center")
            box(ax, 54, 0, 25, 13, "VL = √3 × VP\nIL = IP", fc=PALE, fs=14)
        else:
            pairs = [("R–Y", 0, 1, 28), ("Y–B", 1, 2, 46), ("B–R", 2, 0, 64)]
            for t, a, b, x in pairs:
                line(ax, [(x - 3, ys[a]), (x - 3, 36), (x, 36)], color=[R_, Y_, B_][a], lw=2.5)
                dot(ax, x - 3, ys[a])
                lamp(ax, x, 30)
                line(ax, [(x, 36), (x, 32.2)])
                line(ax, [(x, 27.8), (x, 22), (x + 3, 22), (x + 3, ys[b])], color=[R_, Y_, B_][b], lw=2.5)
                dot(ax, x + 3, ys[b])
                ax.text(x, 17, t, ha="center", fontsize=13)
            meter(ax, 28, 41, "A", r=2, fc=LIGHT)
            ax.text(32, 41, "IP", fontsize=12, va="center")
            box(ax, 54, 0, 25, 13, "VL = VP\nIL = √3 × IP", fc=PALE, fs=14)
    footer(fig, "Same lamps: delta draws 3 times the power of star (each lamp gets full line voltage).")


@diagram("Y1-D31", "Cells in series, parallel and series-parallel")
def d31(fig):
    g = grid(fig, 1, 3, wspace=0.1, bottom=0.12)
    specs = [("Series: V adds", 4, 1, "4 × 1.5 V = 6 V\nsame Ah"),
             ("Parallel: Ah adds", 1, 4, "1.5 V\n4 × Ah"),
             ("Series-parallel", 2, 2, "2 × 1.5 V = 3 V\n2 × Ah")]
    for k, (ttl, ns, np_, res) in enumerate(specs):
        ax = fig.add_subplot(g[k])
        with circuit(ax, ttl, unit=2.5) as d:
            starts = []
            for j in range(np_):
                d += elm.Line().at((0, -j * 2.2)).right().length(1) if j else elm.Line().right().length(1)
                for i in range(ns):
                    d += elm.BatteryCell().right().length(2)
                d += elm.Line().right().length(1)
            if np_ > 1:
                d += elm.Line().at((0, 0)).down().length((np_ - 1) * 2.2)
                xe = 2 + ns * 2
                d += elm.Line().at((xe, 0)).down().length((np_ - 1) * 2.2)
            xe = 2 + ns * 2
            d += elm.Line().at((0, 0)).up().length(2.5)
            d += elm.Lamp2().right().length(xe).label("Lamp")
            d += elm.Line().down().length(2.5)
        ax.text(0.5, -0.04, res, transform=ax.transAxes, ha="center", va="top", fontsize=15,
                color=NAVY, weight="bold")
    footer(fig, "Use cells of the same voltage and capacity when grouping. Long plate = +.")


@diagram("Y1-D32", "Battery charging circuit and hydrometer readings")
def d32(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.06, bottom=0.08)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Constant-current charging", unit=3) as d:
        d += (s := elm.SourceSin().up().length(5).label("230 V\nAC", loc="top"))
        d += elm.Fuse().right().length(2.5)
        d += elm.Line().right().length(0.5)
        d += (t := elm.Transformer(t1=4, t2=4).anchor("p1").right())
        d += elm.Line().at(t.p2).left().tox(s.start)
        d += elm.Line().at(t.s1).right().length(1.5)
        d += (br := elm.Rectifier(w=1.8, h=1.8).anchor("N").right())
        d += elm.Line().at(t.s2).right().length(1.5)
        d += elm.Line().toy(br.S)
        d += elm.Line().tox(br.S)
        d += elm.Line().at(br.E).right().length(1.5).label("+", loc="top")
        d += elm.MeterA().right().label("A", loc="top", ofst=0.5)
        d += elm.ResistorVar().right().label("Rheostat")
        d += elm.Dot()
        d.push()
        d += (bt := elm.Battery().down().length(5).reverse().label("12 V battery\n(+ to +)", loc="bot"))
        d += elm.Dot()
        d.pop()
        d += elm.Line().right().length(3)
        d += elm.MeterV().down().length(5).label("V", loc="bot", ofst=0.5)
        d += elm.Line().left().length(3)
        d += elm.Line().left().tox(br.W)
        d += elm.Line().toy(br.W)
        d += elm.Line().tox(br.W)
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["Specific gravity", "State of charge"], ["1.260 – 1.280", "Fully charged"],
                ["1.220 – 1.240", "About 75 %"], ["1.190 – 1.200", "About 50 %"],
                ["1.150 – 1.160", "About 25 %"], ["1.110 – 1.120", "Discharged"]],
          [0.5, 0.5], fs=14, title="Hydrometer reading (lead-acid)", row_h=0.11)
    ax2.text(0, 0.26, "• Read at eye level, float free of the tube\n• Charge current ≈ 10 % of Ah rating\n"
             "• Gassing freely + SG steady 3 h = full\n• No flames near battery (hydrogen)",
             transform=ax2.transAxes, fontsize=13, va="top")


@diagram("Y1-D33", "Solar cells in series-parallel and a Li-ion pack with BMS")
def d33(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 80, 70, "Solar cells (0.5 V each)")
    for r in range(2):
        for c in range(4):
            x, y = 8 + c * 14, 44 - r * 22
            box(ax, x, y, 10, 14, "", fc="#1a237e", ec="#9fa8da", round_=False)
            for k in range(1, 3):
                line(ax, [(x, y + k * 4.7), (x + 10, y + k * 4.7)], color="#9fa8da", lw=1)
            if c < 3:
                line(ax, [(x + 10, y + 7), (x + 14, y + 7)], color=PH, lw=2.5)
        line(ax, [(8, 44 + 7 - r * 22), (4, 51 - r * 22)], color=PH, lw=2.5)
        line(ax, [(60, 51 - r * 22), (66, 51 - r * 22)], color=PH, lw=2.5)
    line(ax, [(4, 51), (4, 29)], color=NE, lw=2.5)
    line(ax, [(66, 51), (66, 29)], color=PH, lw=2.5)
    ax.text(4, 25, "−", fontsize=20, ha="center", weight="bold")
    ax.text(66, 25, "+", fontsize=20, ha="center", weight="bold", color=PH)
    box(ax, 6, 2, 68, 14, "4 cells in series → 4 × 0.5 = 2 V per string\n"
        "2 strings in parallel → current doubles", fc=PALE, fs=13)
    ax.text(34, 64, "String 1", ha="center", fontsize=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 80, 70, "Li-ion pack 4S with BMS")
    for i in range(4):
        y = 52 - i * 12
        box(ax2, 4, y, 18, 9, f"Cell {i+1}\n3.7 V", fc="#c8e6c9", fs=12, round_=False)
        line(ax2, [(22, y + 4.5), (38, y + 4.5)], color="#ef6c00", lw=1.8)
    line(ax2, [(22, 61), (38, 61)], color="#ef6c00", lw=1.8)
    ax2.text(30, 63, "balance leads", ha="center", fontsize=11, color="#ef6c00")
    box(ax2, 38, 10, 20, 54, "BMS\n\n• over-charge\n• over-discharge\n• over-current\n• short circuit"
        "\n• temperature\n• cell balancing", fc=LIGHT, fs=12)
    line(ax2, [(58, 50), (72, 50)], color=PH, lw=3)
    line(ax2, [(58, 22), (72, 22)], color=NE, lw=3)
    ax2.text(74, 50, "P+", fontsize=15, weight="bold", color=PH, va="center")
    ax2.text(74, 22, "P−", fontsize=15, weight="bold", va="center")
    box(ax2, 4, 0, 74, 7, "Pack = 4 × 3.7 V = 14.8 V nominal (16.8 V full)", fc=PALE, fs=12)
