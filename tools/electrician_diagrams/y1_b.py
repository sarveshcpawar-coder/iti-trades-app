"""Year 1 – wiring, earthing, lighting and measurement (D35–D58)."""
import numpy as np
import matplotlib.pyplot as plt
import schemdraw.elements as elm

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram,
                    grid, circuit, canvas_ax, box, arrow, line, dot, label, graph, footer,
                    panel_title, lamp, meter, coil, resistor, capacitor, switch, cross, table,
                    flow)


def terminal(ax, x, y, r=0.7, fc="white"):
    ax.add_patch(plt.Circle((x, y), r, fc=fc, ec="black", lw=1.8, zorder=7))


def socket_sym(ax, x, y, r=2.6, text=None):
    """Socket outlet: half circle with earth bar (IEC style)."""
    from matplotlib.patches import Arc
    ax.add_patch(Arc((x, y), 2 * r, 2 * r, theta1=0, theta2=180, lw=2.2, zorder=6))
    line(ax, [(x - r, y), (x + r, y)])
    line(ax, [(x, y + r), (x, y + r + 1.5)])
    if text:
        ax.text(x, y - 2.2, text, ha="center", va="top", fontsize=12)


def fan_sym(ax, x, y, r=2.6):
    ax.add_patch(plt.Circle((x, y), r, fc="white", ec="black", lw=2, zorder=6))
    for a in (90, 210, 330):
        t = np.radians(a)
        line(ax, [(x, y), (x + r * 0.8 * np.cos(t), y + r * 0.8 * np.sin(t))], lw=2.5, z=7)


def two_way(ax, x, y, up=True, flip=False, name=None):
    """2-way switch: common on one side, two fixed contacts on the other.
    up=True puts the blade on the upper contact."""
    s = -1 if flip else 1
    c = (x, y)
    t1, t2 = (x + s * 5, y + 2.5), (x + s * 5, y - 2.5)
    for p in (c, t1, t2):
        terminal(ax, *p)
    line(ax, [c, (x + s * 4.6, y + (2.3 if up else -2.3))], lw=2.6)
    if name:
        ax.text(x + s * 2.5, y + 5.5, name, ha="center", fontsize=13, weight="bold")
    return c, t1, t2


@diagram("Y1-D35", "Test board / extension board – circuit and layout")
def d35(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit")
    line(ax, [(4, 60), (20, 60)], color=PH, lw=2.5)
    line(ax, [(4, 12), (96, 12)], color=NE, lw=2.5)
    line(ax, [(4, 6), (96, 6)], color=EA, lw=2.5, ls="--")
    for y, t, c in [(60, "L", PH), (12, "N", NE), (6, "E", EA)]:
        ax.text(1, y, t, fontsize=15, weight="bold", color=c, va="center")
    box(ax, 20, 57, 10, 6, "Fuse\n6 A", fc="white", fs=11)
    line(ax, [(30, 60), (92, 60)], color=PH, lw=2.5)
    xs = [40, 60, 80]
    labels = ["Indicator", "Socket 1 (6 A)", "Socket 2 (16 A)"]
    lamp(ax, 40, 36, on=True)
    line(ax, [(40, 60), (40, 38.2)], color=PH)
    line(ax, [(40, 33.8), (40, 12)])
    dot(ax, 40, 60); dot(ax, 40, 12)
    ax.text(40, 28, "Neon / LED\nindicator", ha="center", fontsize=12, va="top")
    for x, t in zip([60, 80], labels[1:]):
        dot(ax, x, 60)
        switch(ax, (x, 60), (x, 46))
        line(ax, [(x, 46), (x, 38)], color=PH)
        socket_sym(ax, x, 34)
        line(ax, [(x - 1.5, 34), (x - 1.5, 12)])
        line(ax, [(x + 1.5, 34), (x + 4, 34), (x + 4, 6)], color=EA)
        dot(ax, x - 1.5, 12); dot(ax, x + 4, 6)
        ax.text(x + 4, 50, "S", fontsize=12)
        ax.text(x, 26, t, ha="center", fontsize=12, va="top")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70, "Front layout (wooden / PVC box)")
    box(ax2, 4, 10, 52, 48, "", fc="#f5e6c8", ec="#8d6e63", lw=3, round_=False)
    ax2.add_patch(plt.Circle((12, 48), 2.2, fc="#ff7043", ec="black", lw=1.5))
    ax2.text(12, 43, "Indicator", ha="center", fontsize=11)
    box(ax2, 20, 45, 12, 7, "6 A\nfuse", fc="white", fs=10)
    for i, x in enumerate([14, 40]):
        box(ax2, x - 6, 18, 12, 14, "", fc="white")
        for dx in (-2.2, 2.2):
            ax2.add_patch(plt.Circle((x + dx, 22), 0.9, color="black"))
        ax2.add_patch(plt.Circle((x, 27), 1.2, color="black"))
        box(ax2, x - 3, 34, 6, 7, "", fc="white")
        ax2.text(x, 15.5, ["6 A socket", "16 A socket"][i], ha="center", fontsize=11, va="top")
    ax2.add_patch(plt.Rectangle((26, 0), 8, 10, fc="#bdbdbd", ec="black"))
    ax2.text(36, 3, "3-core flexible\nwith 3-pin plug", fontsize=11, va="center")
    footer(fig, "Switch in PHASE; socket earth pin to earth wire; test IR and polarity before use.")


@diagram("Y1-D36", "Casing-capping and conduit wiring – layout on wall")
def d36(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 110, 75, "Wall elevation (typical heights)")
    box(ax, 0, 2, 110, 70, "", fc="#fafafa", ec="#9e9e9e", round_=False, lw=1.5)
    line(ax, [(0, 2), (110, 2)], color="#795548", lw=4)
    ax.text(55, -1.5, "Floor", ha="center", fontsize=12)
    run_y = 60
    box(ax, 6, 48, 12, 14, "DB", fc="#cfd8dc", fs=14)
    line(ax, [(18, run_y), (100, run_y)], color="#8d6e63", lw=7)
    ax.text(60, run_y + 2.5, "Horizontal run (casing-capping / conduit) at 2.5–3 m", ha="center",
            fontsize=12)
    line(ax, [(45, run_y), (45, 34)], color="#8d6e63", lw=7)
    box(ax, 40, 26, 10, 8, "SB", fc="white", fs=12)
    lamp(ax, 75, 68, r=2.2)
    line(ax, [(75, run_y), (75, 65.8)], color="#8d6e63", lw=4)
    fan_sym(ax, 92, 68)
    line(ax, [(92, run_y), (92, 65.4)], color="#8d6e63", lw=4)
    line(ax, [(45, 26), (45, 12), (60, 12)], color="#8d6e63", lw=6)
    box(ax, 60, 9, 7, 6, "", fc="white")
    ax.text(63.5, 6, "Socket", ha="center", fontsize=11, va="top")
    for (x, y0, y1, t) in [(30, 2, 30, "1.2–1.3 m\nswitch board"), (104, 2, run_y, "2.5–3 m"),
                           (54, 2, 12, "0.25–0.3 m\n(or 1.3 m)")]:
        arrow(ax, (x, y0), (x, y1), both=True, color=SAFFRON, lw=1.8)
        ax.text(x + 1.5, (y0 + y1) / 2, t, fontsize=11, color=SAFFRON, va="center")
    ax.text(75, 72.5, "Light", ha="center", fontsize=11)
    ax.text(92, 72.5, "Fan", ha="center", fontsize=11)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 75, "Sections & fixing")
    box(ax2, 6, 52, 48, 8, "", fc="#e0e0e0", round_=False)
    for x in (16, 36):
        box(ax2, x, 54, 8, 6, "", fc="white", round_=False)
        ax2.add_patch(plt.Circle((x + 2.5, 57), 1, color=PH))
        ax2.add_patch(plt.Circle((x + 5.5, 57), 1, color=NE))
    box(ax2, 4, 60, 52, 3, "", fc="#bdbdbd", round_=False)
    ax2.text(30, 66, "PVC casing (base) + capping (cover)", ha="center", fontsize=12)
    ax2.text(30, 48, "Wires laid in grooves; base screwed\nto wall every 60 cm", ha="center",
             fontsize=11, va="top")
    ax2.add_patch(plt.Circle((30, 28), 6, fc="white", ec="black", lw=3))
    for dx, c in [(-2, PH), (2, NE), (0, EA)]:
        ax2.add_patch(plt.Circle((30 + dx, 28 + (2 if c == EA else -1)), 1.3, color=c))
    ax2.text(30, 19, "PVC conduit (20/25 mm)\nfixed with saddles every 60 cm;\n"
             "max 40 % fill of conduit area", ha="center", fontsize=11, va="top")


@diagram("Y1-D37", "Two-way and intermediate switch circuit (control from 3 places)")
def d37(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.12)[0]), 140, 70)
    line(ax, [(4, 40), (18, 40)], color=PH, lw=2.5)
    ax.text(1, 40, "L", fontsize=16, weight="bold", color=PH, va="center")
    c1, a1, b1 = two_way(ax, 18, 40, up=True, name="2-way S1")
    # intermediate
    ix = 60
    pts = [(ix, 47.5), (ix, 32.5), (ix + 16, 47.5), (ix + 16, 32.5)]
    for p in pts:
        terminal(ax, *p)
    box(ax, ix - 3, 28, 22, 24, "", fc="none", ec="#9e9e9e", lw=1.5)
    line(ax, [pts[0], pts[2]], lw=2.6)
    line(ax, [pts[1], pts[3]], lw=2.6)
    line(ax, [pts[0], pts[3]], lw=1.5, ls=":", color="#777777")
    line(ax, [pts[1], pts[2]], lw=1.5, ls=":", color="#777777")
    ax.text(ix + 8, 55, "Intermediate S2", ha="center", fontsize=13, weight="bold")
    ax.text(ix + 8, 24, "straight (——) or crossed (····)", ha="center", fontsize=11, color="#555")
    line(ax, [a1, (40, 42.5), (40, 47.5), pts[0]], color="#ef6c00", lw=2.2)
    line(ax, [b1, (40, 37.5), (40, 32.5), pts[1]], color="#6a1b9a", lw=2.2)
    ax.text(36, 50, "strappers", fontsize=12, color="#ef6c00")
    c3, a3, b3 = two_way(ax, 112, 40, up=False, flip=True, name="2-way S3")
    line(ax, [pts[2], (98, 47.5), (98, 42.5), a3], color="#ef6c00", lw=2.2)
    line(ax, [pts[3], (98, 32.5), (98, 37.5), b3], color="#6a1b9a", lw=2.2)
    line(ax, [c3, (122, 40)], color=PH, lw=2.5)
    lamp(ax, 126, 40, on=False)
    line(ax, [(128.2, 40), (134, 40), (134, 12), (4, 12)], color=NE, lw=2.5)
    ax.text(1, 12, "N", fontsize=16, weight="bold", va="center")
    ax.text(126, 46, "Lamp", ha="center", fontsize=13)
    box(ax, 20, 0, 100, 8, "Any one switch changes the lamp state. Staircase / long corridor / "
        "bedroom with 3 doors.", fc=PALE, fs=13)
    footer(fig, "Phase to common of first 2-way switch; lamp from common of last 2-way switch; "
                "neutral direct to lamp.")


@diagram("Y1-D38", "Switching combinations – lamps in series and parallel")
def d38(fig):
    g = grid(fig, 1, 3, wspace=0.08, bottom=0.14)
    cases = [("One switch – two lamps\nin parallel (full bright)", "par1"),
             ("One switch – two lamps\nin series (dim)", "ser"),
             ("Each lamp with its\nown switch", "par2")]
    for k, (ttl, kind) in enumerate(cases):
        ax = canvas_ax(fig.add_subplot(g[k]), 50, 60, ttl)
        line(ax, [(3, 50), (10, 50)], color=PH, lw=2.5)
        line(ax, [(3, 8), (47, 8)], color=NE, lw=2.5)
        ax.text(1, 50, "L", fontsize=14, weight="bold", color=PH, va="center")
        ax.text(1, 8, "N", fontsize=14, weight="bold", va="center")
        if kind == "par1":
            switch(ax, (10, 50), (22, 50), closed=True)
            line(ax, [(22, 50), (40, 50)], color=PH)
            for x in (26, 40):
                dot(ax, x, 50) if x == 26 else None
                line(ax, [(x, 50), (x, 32.2)], color=PH)
                lamp(ax, x, 30)
                line(ax, [(x, 27.8), (x, 8)])
                dot(ax, x, 8)
            res = "Both lamps 230 V each"
        elif kind == "ser":
            switch(ax, (10, 50), (22, 50), closed=True)
            line(ax, [(22, 50), (32, 50), (32, 42.2)], color=PH)
            lamp(ax, 32, 40, on=False)
            lamp(ax, 32, 26, on=False)
            for c in [(32, 40), (32, 26)]:
                ax.add_patch(plt.Circle(c, 3, color="#ffe082", alpha=0.35, zorder=3))
            line(ax, [(32, 37.8), (32, 28.2)])
            line(ax, [(32, 23.8), (32, 8)])
            dot(ax, 32, 8)
            res = "≈115 V each – dim"
        else:
            line(ax, [(10, 50), (40, 50)], color=PH)
            for x in (20, 38):
                dot(ax, x, 50)
                switch(ax, (x, 50), (x, 38), closed=(x == 20))
                lamp(ax, x, 26, on=(x == 20))
                line(ax, [(x, 38), (x, 28.2)], color=PH)
                line(ax, [(x, 23.8), (x, 8)])
                dot(ax, x, 8)
                ax.text(x + 3, 44, "S1" if x == 20 else "S2", fontsize=12)
            res = "Independent control"
        box(ax, 4, -4, 42, 7, res, fc=PALE, fs=13)
        ax.set_ylim(-5, 60)
    footer(fig, "Series lamps share the supply voltage; parallel lamps each get full voltage.")


@diagram("Y1-D39", "Consumer main board – meter, main switch, RCCB and distribution board")
def d39(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.08)[0]), 150, 80)
    items = ["Service line\n(from pole)", "Cut-out /\nservice fuse", "Energy\nmeter (kWh)",
             "Main switch\n(DP isolator)", "RCCB\n30 mA", "Distribution\nboard (DB)"]
    fcs = ["#eceff1", "#ffe0b2", "#e3f2fd", "#e8f5e9", "#fce4ec", LIGHT]
    cs, w = flow(ax, items, y=58, x0=2, x1=120, h=16, fs=13, fc=fcs)
    ax.text(cs[1], 47, "Supply company\n(sealed)", ha="center", fontsize=11, va="top", color="#555")
    ax.text(cs[2], 47, "Supply company\n(sealed)", ha="center", fontsize=11, va="top", color="#555")
    ax.text(cs[3], 47, "Consumer", ha="center", fontsize=11, va="top", color="#555")
    outs = [("MCB 6 A", "Lighting"), ("MCB 10 A", "Fans / lights"), ("MCB 16 A", "Power sockets"),
            ("MCB 20 A", "AC / geyser")]
    x0 = 112
    line(ax, [(cs[5] + w / 2, 58), (128, 58), (128, 10)], color=PH, lw=2.2)
    for i, (m, t) in enumerate(outs):
        y = 66 - i * 14 if False else 70 - i * 15
        y = 46 - i * 11
        line(ax, [(128, y), (132, y)], color=PH, lw=2.2)
        box(ax, 132, y - 4, 16, 8, f"{m}\n{t}", fc="white", fs=10)
    box(ax, 20, 4, 70, 14, "Earth bar in DB → earth electrode (pipe/plate).\n"
        "All socket earth pins and metal bodies to earth bar.", fc=PALE, fs=13)
    line(ax, [(cs[5], 50), (cs[5], 18)], color=EA, lw=2.5, ls="--")
    ax.text(cs[5] + 1, 30, "Earth", color=EA, fontsize=12)
    footer(fig, "Order: cut-out → meter → main switch → RCCB → DB (MCB per circuit).")


@diagram("Y1-D40", "Sample bill of material (BOM) with room layout")
def d40(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.25], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 60, "Room 4 m × 3 m – plan")
    box(ax, 4, 6, 52, 40, "", fc="#fafafa", ec="black", lw=3, round_=False)
    line(ax, [(4, 18), (4, 26)], color="white", lw=6)
    ax.text(1, 22, "Door", rotation=90, va="center", fontsize=11)
    lamp(ax, 20, 33, r=2)
    lamp(ax, 40, 33, r=2)
    fan_sym(ax, 30, 24)
    box(ax, 6, 14, 6, 8, "SB", fc="white", fs=11)
    box(ax, 46, 8, 6, 4, "", fc="white")
    box(ax, 48, 40, 6, 4, "", fc="white")
    ax.text(49, 14.5, "Socket", fontsize=10, ha="center")
    ax.text(51, 37, "Socket", fontsize=10, ha="center")
    box(ax, 6, 38, 8, 7, "DB", fc="#cfd8dc", fs=11)
    for p in [(20, 33), (40, 33), (30, 24), (49, 10), (51, 42)]:
        line(ax, [(9, 22), p], color="#8d6e63", lw=1.2, ls="--")
    ax.text(30, 50, "4 m", ha="center", fontsize=12)
    ax.text(58, 26, "3 m", rotation=90, va="center", fontsize=12)
    ax2 = fig.add_subplot(g[1])
    rows = [["#", "Item & specification", "Qty", "Unit"],
            ["1", "PVC conduit 20 mm, ISI", "15", "m"],
            ["2", "1.5 mm² Cu PVC wire (R, B)", "60", "m"],
            ["3", "2.5 mm² Cu PVC wire (sockets)", "20", "m"],
            ["4", "1.5 mm² green earth wire", "25", "m"],
            ["5", "Switch 6 A, 1-way", "4", "no."],
            ["6", "Socket 6 A 3-pin + switch", "2", "set"],
            ["7", "Batten holder / LED fitting", "2", "no."],
            ["8", "Ceiling rose + fan regulator", "1", "set"],
            ["9", "Switch board 8\" × 10\" with sheet", "1", "no."],
            ["10", "Junction box, saddles, screws", "1", "lot"]]
    table(ax2, rows, [0.07, 0.63, 0.12, 0.13], fs=13, title="Bill of material", row_h=0.085)
    footer(fig, "Measure each run on the plan, add 10 % for bends and joints.")


@diagram("Y1-D41", "Hostel room wiring layout with two-way switching in the corridor")
def d41(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.08)[0]), 150, 80)
    for i in range(4):
        x = 6 + i * 35
        box(ax, x, 36, 33, 38, "", fc="#fafafa", ec="black", lw=2.5, round_=False)
        ax.text(x + 16.5, 70, f"Room {i+1}", ha="center", fontsize=13, weight="bold")
        lamp(ax, x + 10, 58, r=1.8)
        fan_sym(ax, x + 22, 52, r=2.2)
        box(ax, x + 2, 40, 5, 6, "SB", fc="white", fs=9)
        box(ax, x + 25, 38, 5, 3, "", fc="white")
        ax.text(x + 27.5, 42.5, "socket", fontsize=9, ha="center")
        line(ax, [(x + 13, 36), (x + 19, 36)], color="white", lw=6)
    box(ax, 6, 14, 140, 20, "", fc="#f1f8e9", ec="black", lw=2, round_=False)
    ax.text(76, 30, "Corridor", ha="center", fontsize=13, weight="bold")
    for x in (40, 76, 112):
        lamp(ax, x, 24, r=1.8)
    s1, s2 = (10, 20), (140, 20)
    box(ax, s1[0], s1[1] - 3, 5, 6, "2W", fc="#ffe0b2", fs=10)
    box(ax, s2[0], s2[1] - 3, 5, 6, "2W", fc="#ffe0b2", fs=10)
    line(ax, [(15, 20), (38, 22)], color="#ef6c00", lw=1.5, ls="--")
    line(ax, [(42, 24), (74, 24)], color="#ef6c00", lw=1.5, ls="--")
    line(ax, [(78, 24), (110, 24)], color="#ef6c00", lw=1.5, ls="--")
    line(ax, [(114, 22), (140, 20)], color="#ef6c00", lw=1.5, ls="--")
    box(ax, 6, 2, 22, 10, "DB (MCB per\n2 rooms)", fc="#cfd8dc", fs=11)
    box(ax, 32, 2, 114, 10, "Each room: 1 light, 1 fan, 1 socket, own switch board.  "
        "Corridor lights controlled by 2-way switches (2W) at both ends.", fc=PALE, fs=12)


@diagram("Y1-D42", "Workshop 3-phase conduit wiring – single line diagram")
def d42(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.08)[0]), 150, 80)
    def three(x, y):
        for d in (-1.2, 0, 1.2):
            line(ax, [(x - 1.2 + d, y - 1.5), (x + 1.2 + d, y + 1.5)], lw=1.5)
    line(ax, [(8, 74), (8, 60)], lw=3)
    three(8, 68)
    ax.text(10, 74, "3-ph, 4-wire 415 V supply", fontsize=13, va="center")
    box(ax, 2, 50, 12, 10, "MCCB /\nTPN switch", fc="#e8f5e9", fs=11, z=6)
    line(ax, [(8, 50), (8, 44)], lw=3)
    line(ax, [(8, 44), (142, 44)], lw=6, color=NAVY)
    ax.text(146, 44, "TPN DB\nbusbar", fontsize=12, va="center")
    feeders = [(22, "TP MCB 16 A", "Starter (DOL)", "Lathe motor\n5 HP", "M"),
               (46, "TP MCB 16 A", "Starter\n(star-delta)", "Grinder\n7.5 HP", "M"),
               (70, "TP MCB 10 A", "Starter (DOL)", "Drill\n2 HP", "M"),
               (94, "SP MCB 6 A (R)", "", "Lights\nbay 1", "L"),
               (112, "SP MCB 6 A (Y)", "", "Lights\nbay 2", "L"),
               (130, "SP MCB 16 A (B)", "", "Socket\ncircuit", "S")]
    for x, mcb, st, load, kind in feeders:
        line(ax, [(x, 44), (x, 6)], lw=2.2)
        if kind == "M":
            three(x, 40)
        box(ax, x - 8, 30, 16, 7, mcb, fc="white", fs=10, z=6)
        if st:
            box(ax, x - 8, 19, 16, 8, st, fc="#fff3e0", fs=10, z=6)
        if kind == "M":
            ax.add_patch(plt.Circle((x, 8), 4.5, fc=LIGHT, ec="black", lw=2, zorder=6))
            ax.text(x, 8, "M\n3~", ha="center", va="center", fontsize=11, weight="bold", zorder=7)
        elif kind == "L":
            lamp(ax, x, 8, r=3)
        else:
            box(ax, x - 4, 4, 8, 8, "", fc="white")
        ax.text(x, 0.5, load, ha="center", va="top", fontsize=11)
    ax.set_ylim(-6, 80)
    footer(fig, "Slashes = number of wires (3 for 3-phase). Spread 1-phase loads equally on R, Y, B.")


@diagram("Y1-D43", "Insulation resistance and polarity tests on an installation")
def d43(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 70, "Insulation test (megger)")
    for y, c, t in [(54, PH, "L"), (44, NE, "N"), (34, EA, "E")]:
        line(ax, [(30, y), (66, y)], color=c, lw=2.5)
        ax.text(67, y, t, fontsize=14, weight="bold", color=c, va="center")
    for x in (42, 56):
        line(ax, [(x, 54), (x, 49)], color=PH)
        terminal(ax, x, 49)
        ax.text(x + 1.5, 49, "lamp\nremoved", fontsize=10, va="center")
    box(ax, 2, 40, 18, 20, "MEGGER\n500 V", fc="#fff8e1", fs=12)
    terminal(ax, 6, 40)
    terminal(ax, 16, 40)
    ax.text(6, 37, "L", ha="center", fontsize=12, weight="bold")
    ax.text(16, 37, "E", ha="center", fontsize=12, weight="bold")
    line(ax, [(6, 39.3), (6, 30), (26, 30), (26, 54), (30, 54)], color=NAVY, lw=2)
    line(ax, [(26, 44), (30, 44)], color=NAVY, lw=2)
    dot(ax, 26, 44)
    line(ax, [(16, 39.3), (16, 26), (34, 26), (34, 34)], color=EA, lw=2)
    box(ax, 2, 2, 66, 18, "Main switch OFF, lamps removed, all switches ON.\n"
        "L + N bunched → E:  ≥ 1 MΩ\nL → N (between conductors):  ≥ 1 MΩ", fc=PALE, fs=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 70, 70, "Polarity test (test lamp)")
    line(ax2, [(4, 56), (40, 56)], color=PH, lw=2.5)
    line(ax2, [(4, 30), (66, 30)], color=NE, lw=2.5)
    line(ax2, [(4, 24), (66, 24)], color=EA, lw=2.5, ls="--")
    for y, t, c in [(56, "L", PH), (30, "N", NE), (24, "E", EA)]:
        ax2.text(1, y, t, fontsize=14, weight="bold", color=c, va="center")
    switch(ax2, (30, 56), (44, 56), closed=True)
    ax2.text(37, 61, "switch ON", ha="center", fontsize=12)
    line(ax2, [(44, 56), (62, 56), (62, 46)], color=PH)
    lamp(ax2, 62, 43, on=True)
    line(ax2, [(62, 40.8), (62, 30)])
    dot(ax2, 62, 30)
    ax2.text(65, 43, "load", fontsize=12, va="center")
    dot(ax2, 50, 56)
    line(ax2, [(50, 56), (50, 45.2)], color=SAFFRON, lw=2)
    lamp(ax2, 50, 43, on=True)
    line(ax2, [(50, 40.8), (50, 24)], color=SAFFRON, lw=2)
    dot(ax2, 50, 24)
    ax2.text(46, 43, "Test lamp\n(switched\nwire → E)", fontsize=12, va="center", ha="right")
    box(ax2, 2, 2, 66, 16, "Switch must break the PHASE wire.\nTest lamp across switch "
        "outgoing → E: glows only when switch ON.", fc=PALE, fs=12)


@diagram("Y1-D44", "Smart switch / Wi-Fi relay module wiring with app control")
def d44(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.08)[0]), 150, 80)
    ax.text(1, 60, "L", fontsize=16, weight="bold", color=PH, va="center")
    ax.text(1, 40, "N", fontsize=16, weight="bold", va="center")
    line(ax, [(4, 60), (14, 60)], color=PH, lw=3)
    box(ax, 14, 56, 14, 8, "MCB 6 A", fc="white", fs=12, z=6)
    line(ax, [(28, 60), (50, 60)], color=PH, lw=3)
    line(ax, [(4, 40), (50, 40)], color=NE, lw=3)
    box(ax, 50, 30, 36, 40, "", fc="#e3f2fd")
    ax.text(68, 67, "Smart relay module (Wi-Fi)", ha="center", fontsize=14, weight="bold", va="top")
    terminal(ax, 50, 60); ax.text(52, 60, "L in", fontsize=12, va="center")
    terminal(ax, 50, 40); ax.text(52, 40, "N", fontsize=12, va="center")
    terminal(ax, 86, 52); ax.text(84, 52, "L out", fontsize=12, va="center", ha="right")
    box(ax, 56, 43, 22, 6.5, "relay + MCU + Wi-Fi", fc="white", fs=11)
    terminal(ax, 60, 30); terminal(ax, 72, 30)
    ax.text(66, 33, "S1      S2", ha="center", fontsize=11)
    line(ax, [(60, 29.3), (60, 20), (62, 20)], lw=1.8)
    switch(ax, (62, 20), (70, 20))
    line(ax, [(70, 20), (72, 20), (72, 29.3)], lw=1.8)
    ax.text(66, 16, "manual wall switch (optional)", ha="center", fontsize=11, va="top")
    line(ax, [(86, 52), (112, 52), (112, 56.8)], color=PH, lw=3)
    lamp(ax, 112, 60, r=3, on=True)
    ax.text(117, 60, "Lamp /\nfan", fontsize=12, va="center")
    line(ax, [(112, 63.2), (112, 72), (142, 72), (142, 8), (40, 8), (40, 40)], color=NE, lw=3)
    dot(ax, 40, 40)
    box(ax, 96, 20, 18, 12, "Wi-Fi\nrouter", fc="#ede7f6", fs=12)
    box(ax, 120, 20, 18, 12, "Mobile\napp", fc="#fff3e0", fs=13)
    arrow(ax, (86, 35), (97, 31), both=True, color="#6a1b9a", ls="--")
    arrow(ax, (114, 26), (120, 26), both=True, color="#6a1b9a", ls="--")
    ax.text(92, 37, "2.4 GHz", fontsize=11, color="#6a1b9a")
    footer(fig, "Module needs neutral. Relay switches the PHASE to the load; manual switch still works.")


def ground_section(ax, x0, x1, top, bottom):
    ax.add_patch(plt.Rectangle((x0, bottom), x1 - x0, top - bottom, fc="#d7ccc8", ec="none", zorder=0))
    line(ax, [(x0, top), (x1, top)], color="#5d4037", lw=3)


@diagram("Y1-D45", "Pipe earthing (with dimensions) and earth tester E-P-C layout")
def d45(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.25], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 80, "Pipe earth electrode – section")
    ground_section(ax, 2, 58, 70, 2)
    ax.add_patch(plt.Rectangle((18, 8), 24, 56, fc="#424242", ec="none", alpha=0.25, zorder=1))
    for i in range(7):
        y = 10 + i * 7.5
        ax.add_patch(plt.Rectangle((18, y), 24, 3.5, fc="#212121" if i % 2 else "#eeeeee",
                                   ec="none", zorder=1, alpha=0.6))
    ax.add_patch(plt.Rectangle((28, 8), 4, 62, fc="#90a4ae", ec="black", lw=1.5, zorder=3))
    for y in range(12, 60, 6):
        ax.add_patch(plt.Circle((30, y), 0.6, color="black", zorder=4))
    box(ax, 22, 70, 16, 6, "", fc="#9e9e9e", round_=False)
    ax.text(30, 77.5, "Concrete chamber + cover", ha="center", fontsize=11)
    ax.add_patch(plt.Polygon([(26, 76), (34, 76), (31, 72), (29, 72)], fc="#b0bec5", ec="black", zorder=5))
    ax.text(36, 74, "funnel\n(water)", fontsize=10)
    line(ax, [(32, 68), (50, 68), (50, 76)], color=EA, lw=2.5)
    ax.text(51, 72, "Earth lead\n(GI/Cu)", fontsize=10, color=EA)
    arrow(ax, (8, 70), (8, 8), both=True, color=SAFFRON, lw=1.8)
    ax.text(9, 40, "≈ 2.5–3 m", fontsize=12, color=SAFFRON, rotation=90, va="center")
    ax.text(44, 40, "GI pipe 40 mm dia,\n2.5 m long,\nholes 12 mm\n(drilled)", fontsize=11, va="center")
    ax.text(44, 16, "Alternate layers of\ncharcoal & salt\n(~15 cm each)", fontsize=11, va="center")
    arrow(ax, (18, 5), (42, 5), both=True, color=SAFFRON, lw=1.5)
    ax.text(30, 2.5, "pit ≈ 0.6 m dia", fontsize=10, ha="center", color=SAFFRON, va="top")
    ax.set_ylim(-1, 80)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 90, 80, "Earth resistance test (3-point / fall of potential)")
    ground_section(ax2, 2, 88, 40, 20)
    box(ax2, 30, 56, 26, 14, "EARTH\nTESTER", fc="#fff8e1", fs=13)
    pos = {"E": 10, "P": 50, "C": 80}
    for i, (t, x) in enumerate(pos.items()):
        xt = 34 + i * 9
        terminal(ax2, xt, 56)
        ax2.text(xt, 52.5, t, ha="center", fontsize=13, weight="bold")
        line(ax2, [(xt, 55.3), (xt, 48 - i * 2), (x, 48 - i * 2), (x, 40)],
             color=[EA, B_, PH][i], lw=2)
        ax2.add_patch(plt.Polygon([(x - 1.2, 40), (x + 1.2, 40), (x, 26 if t != "E" else 22)],
                                  fc="#78909c", ec="black", zorder=4))
        ax2.text(x, 18, {"E": "Electrode\nunder test", "P": "Potential\nspike", "C": "Current\nspike"}[t],
                 ha="center", fontsize=11, va="top")
    arrow(ax2, (10, 9), (80, 9), both=True, color=SAFFRON, lw=1.5)
    ax2.text(45, 6, "E–C ≈ 25–30 m", ha="center", fontsize=12, color=SAFFRON, va="top")
    arrow(ax2, (10, 13), (50, 13), both=True, color=SAFFRON, lw=1.5)
    ax2.text(30, 14, "E–P ≈ 62 % of E–C", ha="center", fontsize=12, color=SAFFRON)
    box(ax2, 2, 66, 26, 12, "Max earth\nresistance ≈ 1–5 Ω\n(see IS 3043)", fc=PALE, fs=11)
    ax2.set_ylim(-2, 80)


@diagram("Y1-D46", "Plate earthing pit – section with dimensions")
def d46(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 85)
    ground_section(ax, 20, 130, 76, 2)
    ax.add_patch(plt.Rectangle((60, 6), 30, 26, fc="#424242", alpha=0.35, ec="none", zorder=1))
    ax.add_patch(plt.Rectangle((73, 9), 4, 20, fc="#b87333", ec="black", lw=2, zorder=3))
    ax.text(92, 19, "Copper plate 600 × 600 × 3 mm\n(or GI 600 × 600 × 6 mm),\nkept vertical",
            fontsize=13, va="center")
    ax.text(30, 19, "Charcoal + salt\nlayer ≈ 15 cm\naround plate", fontsize=13, va="center")
    line(ax, [(75, 29), (75, 74)], color=EA, lw=3)
    ax.add_patch(plt.Rectangle((79, 30), 3, 46, fc="#90a4ae", ec="black", lw=1.5, zorder=3))
    ax.text(84, 50, "GI pipe 20 mm\n(watering)", fontsize=12)
    ax.add_patch(plt.Polygon([(76, 82), (85, 82), (82, 78), (79, 78)], fc="#b0bec5", ec="black", zorder=5))
    ax.text(87, 80, "funnel + wire mesh", fontsize=12, va="center")
    ax.text(58, 56, "Earth lead (GI strip /\nCu wire) bolted to plate,\nin 12 mm GI pipe", fontsize=12,
            ha="right")
    box(ax, 66, 74, 24, 6, "", fc="#9e9e9e", round_=False, z=4)
    ax.text(50, 79, "Masonry chamber\n30 × 30 cm with cover", fontsize=12, ha="right", va="center")
    arrow(ax, (140, 76), (140, 6), both=True, color=SAFFRON, lw=2)
    ax.text(141, 40, "≥ 3 m to top of plate", fontsize=13, color=SAFFRON, rotation=90, va="center")
    arrow(ax, (60, 3.5), (90, 3.5), both=True, color=SAFFRON, lw=1.5)
    ax.text(75, 1, "pit ≈ 1.2 × 1.2 m", ha="center", fontsize=11, color=SAFFRON, va="top")
    ax.set_ylim(-3, 85)
    footer(fig, "Pour water through the funnel regularly; test earth resistance yearly (dry season).")


@diagram("Y1-D47", "RCCB – connection and leakage (trip) test")
def d47(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 80, "2-pole RCCB 30 mA")
    line(ax, [(4, 72), (38, 72)], color=PH, lw=3)
    line(ax, [(4, 64), (52, 64)], color=NE, lw=3)
    ax.text(1, 72, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 64, "N", fontsize=15, weight="bold", va="center")
    box(ax, 30, 18, 36, 58, "", fc="#fce4ec", ec=NAVY, lw=2.5)
    ax.text(48, 73, "RCCB", ha="center", fontsize=15, weight="bold")
    from matplotlib.patches import Ellipse
    ax.add_patch(Ellipse((45, 44), 18, 8, fill=False, ec="#6d4c41", lw=5, zorder=5))
    line(ax, [(38, 72), (38, 18)], color=PH, lw=3)
    line(ax, [(52, 64), (52, 18)], color=NE, lw=3)
    ax.text(57, 44, "toroid\n(CT)", fontsize=11, va="center")
    coil(ax, (45, 39.5), (45, 32), turns=3, amp=1, color="#6d4c41")
    box(ax, 41, 26, 8, 5, "trip", fc="white", fs=10)
    for x in (38, 52):
        line(ax, [(x, 58), (x + 3, 55)], lw=3)
        ax.add_patch(plt.Rectangle((x - 1.5, 57.5), 3, 1, color="white", zorder=6))
    line(ax, [(38, 18), (38, 8), (70, 8), (70, 22)], color=PH, lw=3)
    line(ax, [(52, 18), (52, 12), (86, 12), (86, 22)], color=NE, lw=3)
    box(ax, 66, 22, 24, 16, "LOAD", fc=LIGHT, fs=14)
    dot(ax, 70, 8)
    resistor(ax, (74, 8), (94, 8), text="R ≈ 7.6 kΩ", toff=-2.2)
    line(ax, [(70, 8), (74, 8)], color=PH)
    line(ax, [(94, 8), (97, 8), (97, 2)], color=EA, lw=2.5)
    line(ax, [(92, 1), (100, 1)], color=EA, lw=3)
    ax.text(84, 3, "test leakage to earth", fontsize=11, ha="center", va="top", color=EA)
    ax.set_ylim(-3, 80)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 80)
    box(ax2, 2, 44, 56, 32, "Principle\nNormal: I(L) = I(N) → no flux\n→ no trip\n\nLeakage: I(L) ≠ I(N) →\n"
        "toroid flux → trip coil opens\nboth poles", fc=LIGHT, fs=13)
    box(ax2, 2, 6, 56, 32, "Tests\n• Press T (test) button monthly\n• Leakage 230 V / 7.6 kΩ ≈ 30 mA\n"
        "  must trip within 30 ms\n• Line & neutral BOTH pass\n  through RCCB", fc=PALE, fs=13)


def tube(ax, x0, x1, y, h=4):
    ax.add_patch(plt.Rectangle((x0, y - h / 2), x1 - x0, h, fc="#f5f5f5", ec="black", lw=2, zorder=4))
    for x in (x0 + 1.5, x1 - 1.5):
        coil(ax, (x, y - 1.4), (x, y + 1.4), turns=3, amp=0.6)
    ax.text((x0 + x1) / 2, y, "Fluorescent tube", ha="center", va="center", fontsize=12, zorder=5)


@diagram("Y1-D48", "Fluorescent tube light circuit and luminaire types")
def d48(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Choke–starter circuit")
    line(ax, [(4, 58), (16, 58)], color=PH, lw=2.5)
    ax.text(1, 58, "L", fontsize=15, weight="bold", color=PH, va="center")
    line(ax, [(4, 10), (90, 10)], color=NE, lw=2.5)
    ax.text(1, 10, "N", fontsize=15, weight="bold", va="center")
    switch(ax, (16, 58), (28, 58), closed=True)
    box(ax, 32, 55, 18, 6, "", fc="#424242")
    coil(ax, (33, 58), (49, 58), turns=6, amp=1.6, color="white")
    ax.text(41, 64, "Choke (ballast)", ha="center", fontsize=12)
    line(ax, [(28, 58), (32, 58)], color=PH)
    line(ax, [(50, 58), (60, 58), (60, 34)], color=PH)
    tube(ax, 58, 92, 32, h=6)
    line(ax, [(58, 34), (60, 34)])
    line(ax, [(62, 29), (62, 22), (75, 22)])
    line(ax, [(88, 29), (88, 22), (81, 22)])
    ax.add_patch(plt.Circle((78, 22), 3, fc="#e1f5fe", ec="black", lw=2, zorder=5))
    ax.text(78, 22, "S", ha="center", va="center", fontsize=12, weight="bold", zorder=6)
    ax.text(78, 17, "Starter", ha="center", fontsize=12, va="top")
    line(ax, [(90, 34), (94, 34), (94, 10), (90, 10)])
    dot(ax, 24, 10)
    capacitor(ax, (24, 58 - 0.01), (24, 10), plate=3, text="PF capacitor\n(2.5–4 µF)", toff=-9)
    dot(ax, 24, 58)
    box(ax, 4, -3, 92, 9, "Starter preheats filaments then opens → choke gives high voltage kick → tube strikes.",
        fc=PALE, fs=11)
    ax.set_ylim(-4, 70)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70, "Luminaire light distribution")
    kinds = [("Direct", 90, 10, 14), ("Semi-direct", 65, 35, 32), ("Indirect", 10, 90, 50)]
    for t, down, up, x in [(k[0], k[1], k[2], k[3]) for k in kinds]:
        line(ax2, [(x - 5, 64), (x + 5, 64)], color="#9e9e9e", lw=1.5)
        box(ax2, x - 5, 40, 10, 3, "", fc="#ffe082", round_=False)
        for a in np.linspace(-60, 60, 5):
            r = np.radians(a - 90)
            L = 18 * down / 100 + 2
            arrow(ax2, (x, 40), (x + L * np.cos(r), 40 + L * np.sin(r)), color=SAFFRON, lw=1.4)
            r2 = np.radians(a + 90)
            L2 = 18 * up / 100 + 2
            arrow(ax2, (x, 43), (x + L2 * np.cos(r2), 43 + L2 * np.sin(r2)), color="#90a4ae", lw=1.2)
        ax2.text(x, 14, f"{t}\n{down}% down\n{up}% up", ha="center", fontsize=11, va="top")
    footer(fig, "Phase through switch → choke → tube; capacitor across supply improves power factor.")


@diagram("Y1-D49", "Lamps of different wattage in series – voltage sharing")
def d49(fig):
    g = grid(fig, 1, 2, width_ratios=[1.3, 1], wspace=0.05, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "40 W and 100 W lamps in series on 230 V", unit=3.5) as d:
        d += (s := elm.SourceSin().up().length(6).label("230 V\nAC", loc="top"))
        d += elm.MeterA().right().label("A", loc="bot", ofst=0.5)
        d += (l1 := elm.Lamp2().right().label("40 W", loc="bot"))
        d += (l2 := elm.Lamp2().right().label("100 W", loc="bot"))
        d += elm.Line().down().length(6)
        d += elm.Line().left().tox(s.start)
        for e, v in [(l1, "V1"), (l2, "V2")]:
            d += elm.Line().up().at(e.start).length(2)
            d += elm.MeterV().right().length(3.5).label(v, loc="top", ofst=0.5)
            d += elm.Line().down().toy(e.end)
    ax2 = fig.add_subplot(g[1])
    table(ax2, [["", "40 W lamp", "100 W lamp"], ["Hot resistance", "≈ 1320 Ω", "≈ 530 Ω"],
                ["Voltage share", "≈ 164 V", "≈ 66 V"], ["Brightness", "BRIGHTER", "dim"]],
          [0.36, 0.32, 0.32], fs=14, title="Result", row_h=0.12)
    ax2.text(0, 0.42, "Same current in series → larger R gets\nlarger voltage (V = I R).\n"
             "The LOWER wattage lamp glows brighter.\nV1 + V2 ≈ 230 V.", transform=ax2.transAxes,
             fontsize=14, va="top")
    footer(fig, "Do not leave unequal lamps in series on full voltage for long – the small lamp may fuse.")


@diagram("Y1-D50", "High pressure sodium vapour (HPSV) lamp circuit")
def d50(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Ballast – ignitor – capacitor")
    line(ax, [(4, 58), (14, 58)], color=PH, lw=2.5)
    line(ax, [(4, 10), (92, 10)], color=NE, lw=2.5)
    ax.text(1, 58, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 10, "N", fontsize=15, weight="bold", va="center")
    box(ax, 9, 55.5, 10, 5, "Fuse", fc="white", fs=11, z=6)
    line(ax, [(14, 58), (34, 58)], color=PH)
    box(ax, 34, 55, 20, 6, "", fc="#424242")
    coil(ax, (35, 58), (53, 58), turns=6, amp=1.6, color="white")
    ax.text(44, 64, "Ballast (choke)", ha="center", fontsize=12)
    line(ax, [(54, 58), (60, 58), (60, 40.7)], color=PH)
    from matplotlib.patches import Ellipse
    ax.add_patch(Ellipse((80, 36), 10, 20, fc="#ffcc80", ec="black", lw=2, zorder=5))
    ax.text(80, 36, "HPSV\nlamp", ha="center", va="center", fontsize=12, zorder=6)
    line(ax, [(80, 26), (80, 10)])
    box(ax, 58, 26, 14, 14, "Ignitor", fc="#e1f5fe", fs=12)
    for (x, y, t) in [(60, 40, "B"), (65, 40, "Lp"), (70, 26, "N")]:
        terminal(ax, x, y)
        ax.text(x, y + (2.5 if y == 40 else -2.5), t, ha="center", fontsize=11, weight="bold")
    line(ax, [(65, 40.7), (65, 50), (80, 50), (80, 46)], color=PH)
    line(ax, [(70, 25.3), (70, 10)])
    dot(ax, 70, 10)
    capacitor(ax, (24, 58), (24, 10), plate=3, text="PF capacitor", toff=-8)
    dot(ax, 24, 58); dot(ax, 24, 10)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 6, 56, 60, "Working\n\n• Current path: ballast → B →\n  ignitor → Lp → lamp\n• Ignitor gives 2–4 kV pulses\n  to strike the arc\n"
        "• Ballast limits lamp current\n• Run-up time 3–5 min\n  (golden-yellow light)\n"
        "• Re-strike after cooling\n  (1–2 min)\n• Capacitor raises PF to ≈ 0.9", fc=PALE, fs=14)


@diagram("Y1-D51", "Serial lamp set with flasher and 3-channel running light")
def d51(fig):
    g = grid(fig, 2, 1, height_ratios=[1, 1.2], hspace=0.25)
    ax = canvas_ax(fig.add_subplot(g[0]), 150, 32, "Serial set with flasher (series string)")
    line(ax, [(4, 24), (16, 24)], color=PH, lw=2.5)
    ax.text(1, 24, "L", fontsize=14, weight="bold", color=PH, va="center")
    box(ax, 16, 20, 16, 8, "Flasher", fc="#fff3e0", fs=12)
    line(ax, [(32, 24), (144, 24), (144, 6), (4, 6)])
    ax.text(1, 6, "N", fontsize=14, weight="bold", va="center")
    for i in range(10):
        lamp(ax, 40 + i * 10.5, 24, r=1.8, on=True)
    ax.text(90, 29, "e.g. 20 lamps × 12 V = 240 V (one fails → whole string off)", ha="center",
            fontsize=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 150, 40, "3-channel running (chaser) light")
    box(ax2, 4, 8, 26, 26, "3-channel\ncontroller\n(IC 4017 / µC\n+ triacs)", fc=LIGHT, fs=12)
    cols = [R_, GREEN, B_]
    for k in range(3):
        y = 30 - k * 8
        line(ax2, [(30, y), (146, y)], color=cols[k], lw=2)
        ax2.text(31, y + 1.2, f"CH{k+1}", fontsize=11, color=cols[k])
    line(ax2, [(30, 4), (146, 4)], color=NE, lw=2.5)
    ax2.text(31, 5.2, "Common N", fontsize=11)
    for i in range(12):
        x = 44 + i * 8.5
        k = i % 3
        y = 30 - k * 8
        dot(ax2, x, y, color=cols[k])
        line(ax2, [(x, y), (x, 12)], color=cols[k], lw=1.5)
        lamp(ax2, x, 10, r=1.6, on=(k == 0))
        line(ax2, [(x, 8.4), (x, 4)], lw=1.5)
    ax2.text(98, 37, "Lamps connected 1-2-3-1-2-3 … → light appears to run", ha="center", fontsize=12)


@diagram("Y1-D52", "Show-case lighting – LED strips and spotlights layout")
def d52(fig):
    g = grid(fig, 1, 2, width_ratios=[1.2, 1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 80, "Show-case front view")
    box(ax, 8, 4, 54, 70, "", fc="#eceff1", ec="#5d4037", lw=4, round_=False)
    for i, y in enumerate([20, 38, 56]):
        box(ax, 10, y, 50, 1.6, "", fc="#8d6e63", round_=False)
        line(ax, [(11, y - 0.6), (59, y - 0.6)], color="#ffd54f", lw=4)
        for x in np.linspace(14, 56, 8):
            ax.add_patch(plt.Polygon([(x - 2, y - 1), (x + 2, y - 1), (x + 4, y - 9), (x - 4, y - 9)],
                                     fc="#fff9c4", alpha=0.5, ec="none"))
    for x in (20, 35, 50):
        ax.add_patch(plt.Polygon([(x - 2, 72), (x + 2, 72), (x + 7, 58), (x - 7, 58)],
                                 fc="#fff59d", alpha=0.6, ec="none"))
        box(ax, x - 2, 70, 4, 3, "", fc="#424242", round_=False)
    ax.text(35, 77, "LED spotlights (3 W) in top", ha="center", fontsize=12)
    ax.text(63, 38, "LED strip\nunder each\nshelf", fontsize=11, va="center")
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 80, "Wiring")
    items = ["230 V AC\n(MCB + switch)", "LED driver\n230 V → 12 V DC", "Strip 1 (+/−)",
             "Strip 2 (+/−)", "Strip 3 (+/−)"]
    box(ax2, 4, 66, 24, 10, items[0], fc="#ffebee", fs=11)
    box(ax2, 4, 46, 24, 12, items[1], fc=LIGHT, fs=11)
    arrow(ax2, (16, 66), (16, 58))
    for i in range(3):
        y = 34 - i * 12
        box(ax2, 34, y, 22, 8, items[2 + i], fc="#fffde7", fs=11)
        line(ax2, [(28, 52), (31, 52), (31, y + 4), (34, y + 4)], color=PH, lw=2)
    box(ax2, 4, 22, 24, 10, "Spotlights:\n230 V direct\n(own switch)", fc="#fffde7", fs=10)
    ax2.text(30, 3, "Connect strips in PARALLEL from the driver.\nDriver watts ≥ 1.2 × total strip watts.",
             ha="center", fontsize=11)


@diagram("Y1-D53", "Multi-function meter (MFM) with CT connection")
def d53(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.08)[0]), 150, 80)
    ys = [70, 62, 54]
    for y, c, n in zip(ys, [R_, Y_, B_], "RYB"):
        line(ax, [(4, y), (146, y)], color=c, lw=3)
        ax.text(1, y, n, color=c, fontsize=15, weight="bold", va="center")
    line(ax, [(4, 46), (146, 46)], color=NE, lw=3)
    ax.text(1, 46, "N", fontsize=15, weight="bold", va="center")
    ax.text(148, 58, "to\nload", fontsize=12, va="center")
    from matplotlib.patches import Ellipse
    for i, (y, c) in enumerate(zip(ys, [R_, Y_, B_])):
        x = 30 + i * 14
        ax.add_patch(Ellipse((x, y), 3, 7, fill=False, ec="#6d4c41", lw=4, zorder=6))
        ax.text(x, y + 4.5, f"CT{i+1}", ha="center", fontsize=11)
        line(ax, [(x - 1, y - 3.5), (x - 1, 30 - i * 0)], color=c, lw=1.6)
        line(ax, [(x + 1, y - 3.5), (x + 1, 30)], color="#555555", lw=1.6)
    box(ax, 82, 8, 60, 26, "", fc="#e3f2fd", ec=NAVY, lw=2.5)
    ax.text(112, 30, "MULTI-FUNCTION METER", ha="center", fontsize=14, weight="bold")
    ax.text(112, 20, "V, A, kW, kVAR, PF, Hz, kWh", ha="center", fontsize=12)
    terms = ["I1 S1", "I1 S2", "I2 S1", "I2 S2", "I3 S1", "I3 S2", "V1", "V2", "V3", "VN"]
    for k, t in enumerate(terms):
        x = 85 + k * 5.6
        terminal(ax, x, 8)
        ax.text(x, 5.5, t.replace(" ", "\n"), ha="center", fontsize=8, va="top")
    for i in range(3):
        x = 30 + i * 14
        tx1, tx2 = 85 + 2 * i * 5.6, 85 + (2 * i + 1) * 5.6
        line(ax, [(x - 1, 30), (x - 1, 14 - i * 2), (tx1, 14 - i * 2), (tx1, 8.7)], color=[R_, Y_, B_][i], lw=1.6)
        line(ax, [(x + 1, 30), (x + 1, 16 - i * 2 + 0.8 + 3), (tx2, 19 - i * 2), (tx2, 8.7)] if False else
             [(x + 1, 30), (x + 1, 24 - i * 2), (tx2, 24 - i * 2), (tx2, 8.7)], color="#555555", lw=1.6)
    for i, (y, c) in enumerate(zip(ys + [46], [R_, Y_, B_, NE])):
        x = 120 + i * 6
        tx = 85 + (6 + i) * 5.6
        dot(ax, x, y, color=c)
        line(ax, [(x, y), (x, 40)], color=c, lw=1.6)
        if i < 3:
            box(ax, x - 1.5, 38, 3, 4, "", fc="white", round_=False, lw=1.2, z=7)
        line(ax, [(x, 38), (x, 36), (tx, 36), (tx, 34)], color=c, lw=1.6)
    ax.text(129, 44, "fuses 2 A", fontsize=11)
    footer(fig, "CT secondary (S1–S2) must NEVER be open while primary carries current – short it first.")


@diagram("Y1-D54", "Two-wattmeter method – 3-phase power measurement")
def d54(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 110, 70, "Connection")
    ys = {"R": 58, "Y": 36, "B": 14}
    for (n, y), c in zip(ys.items(), [R_, Y_, B_]):
        line(ax, [(4, y), (100, y)], color=c, lw=3)
        ax.text(1, y, n, color=c, fontsize=15, weight="bold", va="center")
    for name, y in [("W1", 58), ("W2", 14)]:
        box(ax, 24, y - 6, 26, 12, "", fc="#fffaf0", ec=NAVY)
        coil(ax, (27, y), (47, y), turns=5, amp=1.6, color=PH, lw=3)
        ax.text(37, y + (8 if y > 30 else -9), f"{name}: CC in {'R' if y > 30 else 'B'}",
                ha="center", fontsize=13, weight="bold")
        px = 46
        yy = y - 6 if y > 30 else y + 6
        line(ax, [(42, y), (42, yy)], color="#555555", lw=1)
        coil(ax, (px + 8, y), (px + 8, 36 + (4 if y > 30 else -4)), turns=6, amp=1, color=B_)
        line(ax, [(47, y), (54, y)], color=B_, lw=1.5)
        dot(ax, 54, 36 + (4 if y > 30 else -4))
        line(ax, [(54, 36 + (4 if y > 30 else -4)), (54, 36)], color=B_, lw=1.5)
        dot(ax, 54, 36)
    ax.text(57, 47, "PC of W1\nR → Y", fontsize=11, color=B_)
    ax.text(57, 22, "PC of W2\nB → Y", fontsize=11, color=B_)
    box(ax, 80, 8, 18, 56, "3-phase\nLOAD\n(balanced\nor\nunbalanced)", fc=LIGHT, fs=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 34, 56, 32, "Total power\n\nP = W1 + W2", fc=PALE, fs=18)
    box(ax2, 2, 2, 56, 28, "Power factor (balanced)\ntan φ = √3 (W1 − W2)/(W1 + W2)\n\n"
        "If one meter reads backward\n(PF < 0.5), reverse its PC\nand take it as negative.", fc=LIGHT, fs=12)
    footer(fig, "Current coils in two lines; pressure coils from those lines to the third line (Y).")


@diagram("Y1-D56", "Smart energy meter – block diagram")
def d56(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    box(ax, 2, 56, 24, 12, "Voltage sensing\n(divider)", fc="#ffebee", fs=12)
    box(ax, 2, 34, 24, 12, "Current sensing\n(shunt / CT)", fc="#ffebee", fs=12)
    box(ax, 36, 40, 26, 22, "Metering IC\n(ADC, energy\ncalculation)", fc=LIGHT, fs=13)
    box(ax, 74, 36, 28, 30, "Microcontroller\n(MCU)", fc="#e8eaf6", fs=15, weight="bold")
    arrow(ax, (26, 62), (36, 56))
    arrow(ax, (26, 40), (36, 46))
    arrow(ax, (62, 51), (74, 51))
    outs = [(112, 70, "LCD display", "#e0f7fa"), (112, 58, "Memory (EEPROM)\n+ RTC", "#f1f8e9"),
            (112, 46, "Load relay\n(connect / disconnect)", "#fce4ec"),
            (112, 34, "Comm module\nRF / GPRS / NB-IoT", "#fff3e0")]
    for x, y, t, c in outs:
        box(ax, x, y - 5, 34, 10, t, fc=c, fs=11)
        arrow(ax, (102, 51), (112, y), both=t.startswith(("Memory", "Comm")))
    box(ax, 74, 14, 28, 12, "Power supply\n(SMPS) + battery", fc="#eceff1", fs=11)
    arrow(ax, (88, 26), (88, 36))
    box(ax, 36, 14, 26, 12, "Optical port /\nLED pulse output", fc="#eceff1", fs=11)
    arrow(ax, (74, 40), (62, 22))
    box(ax, 112, 6, 34, 10, "Utility head-end\n(billing, prepaid)", fc=PALE, fs=11)
    arrow(ax, (129, 29), (129, 16), both=True, ls="--", color="#6a1b9a")
    footer(fig, "Two-way communication lets the utility read, prepay, and switch supply remotely.")


@diagram("Y1-D57", "Extending meter range – ammeter shunt and voltmeter multiplier")
def d57(fig):
    g = grid(fig, 1, 2, wspace=0.08, bottom=0.1)
    ax = fig.add_subplot(g[0])
    with circuit(ax, "Ammeter: shunt in PARALLEL", unit=3) as d:
        d += elm.Line().right().length(2).label("I", loc="top")
        d += elm.Dot()
        d.push()
        d += elm.Line().up().length(2.5)
        d += elm.MeterArrow().right().length(5).label("G (Rm, Ig)", loc="top", ofst=0.5)
        d += elm.Line().down().length(2.5)
        d.pop()
        d += elm.Resistor().right().length(5).label("Rsh (shunt)", loc="bot")
        d += elm.Dot()
        d += elm.Line().right().length(2)
    fig.text(0.27, 0.2, "Rsh = Ig·Rm / (I − Ig)", ha="center", fontsize=20, color=NAVY, weight="bold")
    ax2 = fig.add_subplot(g[1])
    with circuit(ax2, "Voltmeter: multiplier in SERIES", unit=3) as d:
        d += elm.Dot(open=True).label("+", loc="left")
        d += elm.Resistor().right().length(5).label("Rs (multiplier)")
        d += elm.MeterArrow().right().length(4).label("G (Rm, Ig)")
        d += elm.Dot(open=True).label("−", loc="right")
    fig.text(0.75, 0.2, "Rs = V / Ig − Rm", ha="center", fontsize=20, color=NAVY, weight="bold")
    footer(fig, "Example: Rm = 100 Ω, Ig = 1 mA → 1 A range needs Rsh ≈ 0.1 Ω; 10 V range needs Rs = 9.9 kΩ.")


@diagram("Y1-D58", "Energy meter testing with a standard wattmeter")
def d58(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.1)
    ax = canvas_ax(fig.add_subplot(g[0]), 110, 70, "Test set-up")
    line(ax, [(4, 52), (100, 52)], color=PH, lw=2.5)
    line(ax, [(4, 18), (100, 18)], color=NE, lw=2.5)
    ax.text(1, 52, "L", fontsize=15, weight="bold", color=PH, va="center")
    ax.text(1, 18, "N", fontsize=15, weight="bold", va="center")
    for x, w, t, fc in [(10, 14, "DP\nswitch", "white"), (30, 20, "Wattmeter\n(standard)", "#fffaf0"),
                        (56, 22, "Energy meter\nunder test\n(kWh)", "#e3f2fd")]:
        box(ax, x, 26, w, 32, t, fc=fc, fs=12, z=6)
    box(ax, 84, 26, 16, 32, "Lamp\nbank /\nheater\nload", fc=PALE, fs=12, z=6)
    ax.text(42, 8, "Stopwatch: time t for N revolutions / impulses", ha="center", fontsize=12)
    ax2 = canvas_ax(fig.add_subplot(g[1]), 60, 70)
    box(ax2, 2, 4, 56, 62, "Calculation\n\nTrue energy\nE₁ = W × t / 3600 (Wh)\n\n"
        "Meter reading\nE₂ = N / K (kWh)\nK = rev or imp per kWh\n\n"
        "% error = (E₂ − E₁) / E₁ × 100\n\nAllowed: ±1 % (class 1)", fc=PALE, fs=13)
