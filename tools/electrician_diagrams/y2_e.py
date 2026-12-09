"""Year 2 – stabiliser/UPS/inverter, renewables, T&D, EV (Y2-D59 to Y2-D79)."""
import numpy as np
import matplotlib.pyplot as plt

from common import (NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, EA, R_, Y_, B_, diagram, grid, footer, canvas_ax,
                    box, arrow, line, dot, table, flow, meter, lamp, graph)
from y1_c import winding

DC = "#c62828"


def chain(ax, items, y, x0=4, gap=4, h=12, fs=11, colors=None, widths=None):
    """Boxes left→right joined by arrows. Returns centres list of (x, y)."""
    n = len(items)
    widths = widths or [None] * n
    x = x0
    out = []
    for k, t in enumerate(items):
        w = widths[k] or 14
        box(ax, x, y - h / 2, w, h, t, fc=(colors[k] if colors else LIGHT), fs=fs, z=4)
        out.append((x, x + w))
        if k:
            arrow(ax, (out[k - 1][1], y), (x, y), color=NAVY, lw=2)
        x += w + gap
    return out


@diagram("Y2-D59", "Automatic voltage stabiliser and UPS – block diagrams")
def d59(fig):
    g = grid(fig, 2, 1, hspace=0.18, bottom=0.04)
    ax = canvas_ax(fig.add_subplot(g[0]), 150, 44, "Automatic voltage stabiliser (relay type)")
    line(ax, [(4, 30), (18, 30)], color=PH, lw=2.4); ax.text(2, 30, "IN", fontsize=11, ha="right", va="center")
    winding(ax, (24, 40), (24, 10), turns=7, amp=1.6)
    ax.text(24, 42, "Auto-transformer", ha="center", fontsize=11)
    for k, y in enumerate([34, 28, 22, 16]):
        line(ax, [(25.5, y), (40, y)], lw=1.4)
        ax.text(31, y + 0.6, ["270", "230", "200", "170 V tap"][k], fontsize=9)
    line(ax, [(18, 30), (18, 34), (22.5, 34)], color=PH, lw=2)
    box(ax, 40, 12, 18, 26, "Relays\nRL1–RL3\n(tap\nselection)", fc="#fff3e0", fs=10, z=5)
    line(ax, [(58, 25), (100, 25)], color=PH, lw=2.4)
    ax.text(102, 25, "OUT ≈ 220–240 V", fontsize=12, va="center", weight="bold")
    box(ax, 66, 4, 30, 12, "Control card: senses output,\ndrives relays, time delay", fc=LIGHT, fs=10, z=5)
    arrow(ax, (80, 25), (80, 16), color=SAFFRON, lw=2)
    arrow(ax, (66, 10), (58, 16), color=SAFFRON, lw=2)
    box(ax, 104, 4, 42, 14, "Display: input / output volts;\nHigh / Low cut-off; delay 3 min\n(protects fridge, AC compressor)",
        fc=PALE, fs=10)
    a2 = canvas_ax(fig.add_subplot(g[1]), 150, 44, "UPS (on-line, double conversion)")
    cs = chain(a2, ["AC\nmains", "Rectifier /\ncharger", "DC bus", "Inverter\n(IGBT/MOSFET)", "Static\nswitch",
                    "Load\n(computer)"], 26, x0=4, gap=8, h=13, fs=11,
               colors=[LIGHT, "#e3f2fd", "#fff8e1", "#e8f5e9", "#fff3e0", PALE], widths=[14, 18, 14, 20, 16, 16])
    bx = (cs[2][0] + cs[2][1]) / 2
    box(a2, bx - 9, 2, 18, 10, "Battery\nbank", fc="#ffcdd2", fs=11)
    arrow(a2, (bx, 19.5), (bx, 12), both=True, color=DC, lw=2)
    line(a2, [((cs[0][0] + cs[0][1]) / 2, 32.5), ((cs[0][0] + cs[0][1]) / 2, 40),
              ((cs[4][0] + cs[4][1]) / 2, 40), ((cs[4][0] + cs[4][1]) / 2, 32.5)], ls="--", lw=1.6)
    a2.text(70, 41, "bypass (on inverter fault)", ha="center", fontsize=10)
    a2.text(140, 8, "Off-line UPS: load fed\nfrom mains; inverter\nstarts on mains failure\n(2–10 ms).",
            fontsize=10, ha="center", va="center")


@diagram("Y2-D60", "Emergency light – circuit blocks and changeover")
def d60(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Circuit (LED emergency light)")
    from y2_c import bridge, diode
    from common import resistor, capacitor
    from y1_c import transformer
    line(ax, [(2, 50), (8, 50)], color=PH); line(ax, [(2, 30), (8, 30)], color=NE)
    ax.text(1, 40, "230 V\nAC", ha="right", va="center", fontsize=11)
    pt, pb, st, sb = transformer(ax, 8, 40, h=20, gap=5, turns=(6, 4))
    br = bridge(ax, 26, 40, r=7, fs=8, names=False)
    line(ax, [st, (18, 50), (26, 50), br["ac1"]]); line(ax, [sb, (18, 30), (26, 30), br["ac2"]])
    line(ax, [br["pos"], (38, 40), (38, 56), (46, 56)], color=DC)
    resistor(ax, (46, 56), (56, 56), text="R (charge\nlimit)", toff=3.2, fs=9)
    diode(ax, (56, 56), (64, 56), size=1.4, text="D", toff=2.2, fs=10)
    line(ax, [(64, 56), (70, 56), (70, 48)], color=DC)
    ax.text(73, 42, "6 V / 4.5 Ah\nSMF battery", fontsize=10, va="center")
    for k, w in enumerate([3, 1.6, 3, 1.6]):
        line(ax, [(70 - w, 47 - k * 1.2), (70 + w, 47 - k * 1.2)], lw=3)
    line(ax, [(70, 43.4), (70, 14)])
    line(ax, [br["neg"], (19, 40), (19, 14), (96, 14)])
    box(ax, 40, 20, 22, 14, "AC-sense\nchangeover\n(relay / transistor)", fc="#fff3e0", fs=9, z=5)
    line(ax, [(38, 40), (51, 40), (51, 34)], lw=1.2, ls="--")
    ax.text(44, 41, "AC present?", fontsize=8)
    line(ax, [(70, 50), (84, 50), (84, 36)], color=DC, lw=1.6)
    line(ax, [(62, 27), (80, 27)], lw=1.2, ls="--")
    box(ax, 80, 26, 16, 10, "LED panel\n(6 V)", fc="#fffde7", fs=10, z=6)
    line(ax, [(88, 26), (88, 14)])
    box(ax, 2, 0, 96, 8, "Mains ON: battery charges, light OFF.  Mains FAIL: changeover connects battery to LEDs.",
        fc=PALE, fs=10)
    a2 = fig.add_subplot(g[1])
    table(a2, [["Test", "Result"], ["Mains ON", "charging LED glows"], ["Battery volts (charged)", "6.8–7.2 V"],
               ["Unplug mains", "light ON in < 1 s"], ["Backup time", "≥ 3 h (as rated)"],
               ["Deep-discharge cut", "OFF at ≈ 5.4 V"]], [0.55, 0.45], fs=12, title="Testing", row_h=0.12)


@diagram("Y2-D61", "Battery charger and inverter – connection blocks")
def d61(fig):
    g = grid(fig, 2, 1, hspace=0.18, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 150, 40, "Battery charger (mains present)")
    chain(ax, ["230 V\nAC", "Step-down\ntransformer", "Rectifier\n(SCR / diodes)", "Charge control\n(CC → CV, float)",
               "12 V\nbattery"], 20, x0=4, gap=10, h=14, fs=11,
          colors=[LIGHT, "#e3f2fd", "#fff8e1", "#fff3e0", "#ffcdd2"], widths=[16, 22, 22, 26, 18])
    ax.text(140, 20, "14.4 V boost\n13.6 V float", fontsize=10, ha="center", va="center")
    a2 = canvas_ax(fig.add_subplot(g[1]), 150, 40, "Inverter (mains failed)")
    chain(a2, ["12 V\nbattery", "Oscillator\n50 Hz (PWM IC)", "Driver", "MOSFET bank\n(push-pull / H-bridge)",
               "Step-up\ntransformer", "230 V AC\nload"], 20, x0=2, gap=5, h=14, fs=10,
          colors=["#ffcdd2", "#e3f2fd", LIGHT, "#e8f5e9", "#e3f2fd", PALE], widths=[15, 22, 12, 27, 19, 17])
    footer(fig, "In a home inverter the same transformer works backwards as the charger; a relay changes over "
                "between MAINS and INVERTER mode.")


@diagram("Y2-D62", "Fault finding – stabiliser, emergency light, UPS / inverter")
def d62(fig):
    g = grid(fig, 1, 3, wspace=0.05, bottom=0.06)
    data = [("Voltage stabiliser", [["Symptom", "Check"], ["No output", "input fuse, relay coil, card supply"],
                                    ["Output not corrected", "relay contacts, tap wires"],
                                    ["Relays chatter", "control card, preset adjust"],
                                    ["Always 'High cut'", "sensing transformer / preset"]]),
            ("Emergency light", [["Symptom", "Check"], ["Not charging", "adapter, diode, charge resistor"],
                                 ["Short backup", "battery aged (< 6 V on load)"],
                                 ["No light on mains fail", "changeover transistor / relay"],
                                 ["LEDs dim", "LED string, driver resistor"]]),
            ("UPS / inverter", [["Symptom", "Check"], ["Beeps, no output", "overload / low battery"],
                                ["No backup", "battery terminals, fuse, cells"],
                                ["Mains not charging", "charger SCR / MOSFET, fuse"],
                                ["Output low / hum", "MOSFET short, transformer"]])]
    for k, (ttl, rows) in enumerate(data):
        table(fig.add_subplot(g[k]), rows, [0.42, 0.58], fs=12, title=ttl, row_h=0.15)
    footer(fig, "Always disconnect mains AND battery before opening; discharge capacitors; use a dim-bulb series lamp "
                "when first powering a repaired unit.")


@diagram("Y2-D63", "Inverter battery maintenance – lead-acid")
def d63(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 80, "Battery and hydrometer")
    box(ax, 6, 8, 40, 36, "", fc="#37474f", ec="black", lw=2, round_=False)
    for k in range(6):
        ax.add_patch(plt.Circle((10.5 + k * 6.2, 40), 1.4, fc="#ffeb3b", ec="black", zorder=5))
    ax.add_patch(plt.Rectangle((9, 44), 4, 3, fc=DC, ec="black")); ax.add_patch(plt.Rectangle((39, 44), 4, 3, fc="black"))
    ax.text(11, 49, "+", fontsize=15, color=DC, weight="bold", ha="center")
    ax.text(41, 49, "−", fontsize=15, weight="bold", ha="center")
    ax.text(26, 24, "12 V, 150 Ah\ntubular", color="white", ha="center", fontsize=12)
    ax.text(26, 36, "vent plugs (6 cells)", color="white", ha="center", fontsize=9)
    ax.add_patch(plt.Rectangle((50, 30), 4, 40, fc="#e1f5fe", ec="black", lw=1.5))
    ax.add_patch(plt.Circle((52, 72), 2.5, fc="#424242"))
    ax.add_patch(plt.Rectangle((51.2, 40), 1.6, 16, fc="white", ec="black"))
    ax.text(52, 26, "hydrometer", ha="center", fontsize=10, va="top")
    a2 = fig.add_subplot(g[1])
    table(a2, [["Check (monthly)", "Correct value / action"], ["Electrolyte level", "between MIN–MAX; top up DISTILLED water"],
               ["Specific gravity (charged)", "1.240 – 1.260"], ["Specific gravity (discharged)", "≈ 1.100 – 1.150"],
               ["Open-circuit voltage", "12.6–12.8 V (full)"], ["Terminals", "clean, tight, petroleum jelly"],
               ["Float indicator", "red/green ball visible"], ["Ventilation", "well-ventilated, no sparks"],
               ["Equalising charge", "every 3–6 months"]], [0.48, 0.52], fs=12, title="Maintenance checklist",
          row_h=0.1)


@diagram("Y2-D64", "Installing an inverter in house wiring")
def d64(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    box(ax, 2, 46, 16, 14, "Energy\nmeter", fc=LIGHT, fs=11)
    box(ax, 24, 46, 20, 14, "Main DB\n(MCB / RCCB)", fc=LIGHT, fs=11)
    arrow(ax, (18, 53), (24, 53), color=NAVY)
    box(ax, 62, 42, 26, 22, "INVERTER\n\nMains IN    Output", fc="#e8f5e9", fs=12, z=5)
    line(ax, [(44, 57), (62, 57)], color=PH, lw=2.4); ax.text(48, 58.5, "dedicated MCB", fontsize=10)
    box(ax, 100, 40, 22, 26, "Inverter DB\n(separate\nMCBs)", fc="#fff3e0", fs=11)
    line(ax, [(88, 53), (100, 53)], color=GREEN, lw=2.4)
    for k, t in enumerate(["Lights", "Fans", "TV / router"]):
        line(ax, [(122, 60 - k * 7), (132, 60 - k * 7)], lw=2)
        ax.text(133, 60 - k * 7, t, fontsize=11, va="center")
    line(ax, [(44, 50), (54, 50), (54, 30), (100, 30)], color=PH, lw=2)
    box(ax, 100, 24, 22, 12, "Normal DB\n(AC, geyser,\nmotor)", fc=LIGHT, fs=10)
    ax.text(56, 24, "heavy loads\nNOT on inverter", fontsize=9, va="top")
    box(ax, 62, 6, 26, 12, "Battery 12 V\n150 Ah", fc="#ffcdd2", fs=11)
    line(ax, [(70, 18), (70, 42)], color=DC, lw=3); line(ax, [(80, 18), (80, 42)], lw=3)
    box(ax, 66.5, 26, 7, 5, "fuse", fc="white", fs=9, z=6)
    ax.text(84, 28, "short, thick\ncables (16–25 mm²)", fontsize=10)
    box(ax, 2, 4, 54, 30, "Steps\n1. Select inverter VA ≥ 1.25 × load\n2. Separate inverter circuits in DB\n"
        "3. Battery on stand, ventilated\n4. + to + first, then −\n5. Earth inverter body\n6. Test changeover time",
        fc=PALE, fs=11)
    footer(fig, "Never connect inverter output back to the main supply (back-feed danger to line staff).")


@diagram("Y2-D65", "Rooftop solar power system – layout and components")
def d65(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    for r in range(2):
        for c in range(4):
            x, y = 4 + c * 9, 56 + r * 9
            ax.add_patch(plt.Polygon([(x, y), (x + 8, y), (x + 10, y + 7.5), (x + 2, y + 7.5)], fc="#1a237e",
                                     ec="#90caf9", lw=1.5))
    ax.text(24, 75, "PV array (modules in series string)", ha="center", fontsize=11)
    line(ax, [(24, 56), (24, 48), (40, 48)], color=DC, lw=2.4)
    chain(ax, ["DCDB\n(DC fuse,\nSPD, isolator)", "Inverter\n(grid-tie /\nhybrid)", "ACDB\n(MCB, SPD)",
               "Net / bi-dir.\nmeter", "Grid\n(DISCOM)"], 48, x0=40, gap=5, h=14, fs=10,
          colors=["#ffcdd2", "#e8f5e9", "#fff3e0", LIGHT, "#e0e0e0"], widths=[18, 17, 15, 18, 14])
    line(ax, [(92.5, 41), (92.5, 26), (112, 26)], lw=2.4, color=PH)
    box(ax, 112, 20, 24, 12, "House loads\n(main DB)", fc=PALE, fs=11)
    box(ax, 62.5, 12, 18, 12, "Battery\n(hybrid only)", fc="#ffcdd2", fs=10)
    arrow(ax, (71.5, 24), (71.5, 41), both=True, color=DC, lw=1.8)
    for k, (x, t) in enumerate([(12, "Earthing pits:\nDC, AC, LA"), (32, "Lightning\narrestor")]):
        line(ax, [(x, 26), (x, 18)], color=EA, lw=2)
        for j, w in enumerate([2.5, 1.6, 0.7]):
            line(ax, [(x - w, 18 - j * 0.8), (x + w, 18 - j * 0.8)], color=EA)
        ax.text(x, 14, t, ha="center", va="top", fontsize=10)
    footer(fig, "1 kWp ≈ 4 kWh/day (≈ 10 m² shade-free roof). Face modules south, tilt ≈ latitude (15–20° in Maharashtra).")


@diagram("Y2-D66", "Wind power system – layout and components")
def d66(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.3], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 84, "Wind turbine")
    ax.add_patch(plt.Polygon([(28, 4), (32, 4), (31, 52), (29, 52)], fc="#cfd8dc", ec="black"))
    box(ax, 24, 52, 22, 8, "", fc="#eceff1", ec="black", round_=False, z=4)
    ax.add_patch(plt.Circle((22, 56), 2.5, fc="#90a4ae", ec="black", zorder=5))
    for a in (90, 210, 330):
        t = np.radians(a)
        ax.add_patch(plt.Polygon([(22, 56), (22 + 12 * np.cos(t) - 2.8 * np.sin(t), 56 + 12 * np.sin(t) + 2.8 * np.cos(t)),
                                  (22 + 22 * np.cos(t), 56 + 22 * np.sin(t))], fc="white", ec="black", zorder=3))
    for x, y, t in [(46, 62, "Nacelle: gearbox,\ngenerator, brake"), (33, 30, "Tower"),
                    (1, 78, "Blades"), (1, 49, "Hub")]:
        ax.text(x, y, t, fontsize=10)
    ax.text(48, 56, "yaw drive\n& wind vane", fontsize=9)
    a2 = canvas_ax(fig.add_subplot(g[1]), 90, 84, "Electrical layout")
    for k, (t, c) in enumerate([("Generator\n(AC, variable f)", "#e3f2fd"), ("Rectifier /\ncharge controller", "#fff8e1"),
                                ("Battery bank\n(stand-alone)", "#ffcdd2"), ("Inverter\n230 V 50 Hz", "#e8f5e9"),
                                ("Loads / grid\n(via meter)", PALE)]):
        y = 72 - k * 15
        box(a2, 20, y - 5.5, 40, 11, t, fc=c, fs=11)
        if k:
            arrow(a2, (40, y + 9.5), (40, y + 5.5), color=NAVY, lw=2.2)
    a2.text(64, 46, "dump load\n(over-speed\nprotection)", fontsize=10)
    arrow(a2, (60, 57), (64, 50), color=SAFFRON)
    box(a2, 2, 0, 86, 7, "Power ∝ (wind speed)³; cut-in ≈ 3 m/s, rated ≈ 12 m/s, cut-out ≈ 25 m/s.", fc=LIGHT, fs=10)


@diagram("Y2-D67", "Solar panel for lighting – charge controller connections")
def d67(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Stand-alone solar lighting")
    ax.add_patch(plt.Polygon([(4, 50), (24, 50), (28, 64), (8, 64)], fc="#1a237e", ec="#90caf9", lw=2))
    ax.text(16, 47, "PV module\n12 V, 100 Wp", ha="center", fontsize=10, va="top")
    box(ax, 38, 30, 26, 22, "CHARGE\nCONTROLLER\n(PWM / MPPT)", fc="#e8f5e9", fs=11, z=4)
    for k, t in enumerate(["PV", "BAT", "LOAD"]):
        ax.text(41 + k * 8.5, 31.5, t, fontsize=9, weight="bold", zorder=6)
        for j, (dx, c) in enumerate([(0, DC), (3.5, "black")]):
            ax.add_patch(plt.Circle((41.5 + k * 8.5 + dx, 29), 0.8, fc=c, zorder=6))
    line(ax, [(14, 50), (14, 20), (41.5, 20), (41.5, 28.2)], color=DC, lw=2.2)
    line(ax, [(20, 50), (20, 23), (45, 23), (45, 28.2)], lw=2.2)
    box(ax, 40, 2, 18, 10, "Battery\n12 V 100 Ah", fc="#ffcdd2", fs=10)
    line(ax, [(50, 28.2), (50, 12)], color=DC, lw=2.2); line(ax, [(53.5, 28.2), (53.5, 12)], lw=2.2)
    line(ax, [(58.5, 28.2), (58.5, 16), (80, 16), (80, 40)], color=DC, lw=2)
    line(ax, [(62, 28.2), (62, 19), (90, 19), (90, 40)], lw=2)
    for k, x in enumerate([80, 85, 90]):
        line(ax, [(80, 40 + k * 7), (90, 40 + k * 7)], lw=1.2)
        lamp(ax, 85, 40 + k * 7, r=2)
    ax.text(85, 62, "12 V DC LED lights", ha="center", fontsize=10)
    ax.text(70, 6, "Connect BATTERY first, then PV,\nthen LOAD (remove in reverse).", fontsize=10, va="center")
    a2 = canvas_ax(fig.add_subplot(g[1]), 60, 70, "Series / parallel")
    for k, (ttl, ser) in enumerate([("Series: V adds (24 V)", True), ("Parallel: I adds (12 V)", False)]):
        y = 50 - k * 30
        for j in range(2):
            x = 10 + j * 24
            box(a2, x, y, 14, 9, "12 V", fc="#c5cae9", fs=11)
            a2.text(x + 2, y + 10, "+", color=DC, fontsize=13, weight="bold")
            a2.text(x + 10, y + 10, "−", fontsize=13, weight="bold")
        if ser:
            line(a2, [(22, y + 9), (22, y + 13), (36, y + 13), (36, y + 9)], lw=2)
        else:
            line(a2, [(12, y + 9), (12, y + 14), (36, y + 14), (36, y + 9)], color=DC, lw=2)
            line(a2, [(22, y + 9), (22, y + 12), (46, y + 12), (46, y + 9)], lw=2)
        a2.text(30, y - 3, ttl, ha="center", fontsize=11, va="top")


@diagram("Y2-D69", "Power system single-line diagram and 33/11 kV substation layout")
def d69(fig):
    g = grid(fig, 2, 1, height_ratios=[1, 1.2], hspace=0.16, bottom=0.04)
    ax = canvas_ax(fig.add_subplot(g[0]), 150, 36, "Generation → transmission → distribution")
    items = [("Generating\nstation\n11–21 kV", "#e3f2fd"), ("Step-up\nTF\n→ 220/400 kV", "#fff8e1"),
             ("Transmission\nline\n220/400 kV", LIGHT), ("Receiving\nS/S\n220/33 kV", "#fff8e1"),
             ("Sub-trans.\n33 kV", LIGHT), ("Distribution\nS/S\n33/11 kV", "#fff8e1"),
             ("DTC\n11 kV/433 V", "#e8f5e9"), ("Consumer\n415/230 V", PALE)]
    chain(ax, [t for t, _ in items], 18, x0=1, gap=3, h=18, fs=9, colors=[c for _, c in items],
          widths=[15.5] * 8)
    a2 = canvas_ax(fig.add_subplot(g[1]), 150, 44, "33/11 kV substation (single line)")
    y = 36
    seq = [("LA", "lightning\narrestor"), ("Isolator", ""), ("CT", ""), ("VCB", "33 kV breaker"),
           ("Power TF\n33/11 kV\n5 MVA", ""), ("VCB", "11 kV incomer")]
    x = 4
    a2.text(2, y + 3, "33 kV line in", fontsize=10)
    xs = []
    for k, (t, sub) in enumerate(seq):
        w = 16 if "TF" in t else 11
        box(a2, x, y - 6, w, 12 if "TF" in t else 9, t, fc="#fff3e0" if "TF" in t else "white", fs=9, z=5)
        if sub:
            a2.text(x + w / 2, y - 8, sub, ha="center", va="top", fontsize=8)
        if k:
            line(a2, [(xs[-1], y - 1.5), (x, y - 1.5)], lw=2)
        xs.append(x + w)
        x += w + 7
    line(a2, [(xs[-1], y - 1.5), (xs[-1] + 4, y - 1.5)], lw=2)
    bx = xs[-1] + 4
    line(a2, [(bx, 6), (bx, 42)], lw=6, color=NAVY)
    a2.text(bx, 43, "11 kV bus", ha="center", fontsize=10)
    for k in range(4):
        yy = 36 - k * 9
        line(a2, [(bx, yy), (bx + 8, yy)], lw=2)
        box(a2, bx + 8, yy - 3, 8, 6, "VCB", fc="white", fs=8, z=5)
        line(a2, [(bx + 16, yy), (bx + 26, yy)], lw=2)
        a2.text(bx + 27, yy, f"11 kV feeder {k + 1}", fontsize=9, va="center")
    box(a2, 4, 2, 70, 10, "Also: PT for metering, station transformer, control & relay panel, battery charger, "
        "earth mat", fc=PALE, fs=9)


@diagram("Y2-D70", "Overhead conductors – ACSR construction and current-carrying capacity")
def d70(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.4], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 60, 80, "ACSR cross-section (6/1)")
    cx, cy, r = 30, 46, 5
    ax.add_patch(plt.Circle((cx, cy), r, fc="#90a4ae", ec="black", lw=1.5, zorder=4))
    for k in range(6):
        t = np.radians(k * 60)
        ax.add_patch(plt.Circle((cx + 2 * r * np.cos(t), cy + 2 * r * np.sin(t)), r, fc="#e0e0e0", ec="black",
                                lw=1.5, zorder=4))
    ax.text(cx, cy, "Steel", ha="center", va="center", fontsize=10, zorder=6)
    ax.text(cx, cy + 19, "Aluminium strands (conductivity)", ha="center", fontsize=11)
    ax.text(cx, cy - 20, "Galvanised steel core (strength)", ha="center", fontsize=11)
    box(ax, 4, 4, 52, 14, "6/1/3.35 = 6 Al + 1 steel strand,\neach 3.35 mm dia (Rabbit)", fc=PALE, fs=11)
    a2 = fig.add_subplot(g[1])
    table(a2, [["Code", "Al/St/mm", "Al mm²", "≈ Amps", "Typical use"],
               ["Squirrel", "6/1/2.11", "21", "≈ 105", "LT / 11 kV rural"],
               ["Weasel", "6/1/2.59", "32", "≈ 140", "LT, 11 kV"],
               ["Rabbit", "6/1/3.35", "53", "≈ 190", "11 kV feeders"],
               ["Raccoon", "6/1/4.09", "79", "≈ 240", "11/33 kV"],
               ["Dog", "6/4.72 + 7/1.57", "105", "≈ 300", "33 kV"]],
          [0.17, 0.25, 0.15, 0.2, 0.23], fs=12, title="Common ACSR sizes (IS 398)", row_h=0.11)
    a2.text(0, 0.24, "Current rating depends on ambient (40 °C) and max conductor temperature (75 °C);\n"
            "use the manufacturer's / IS table for design. Also check voltage drop and sag.",
            transform=a2.transAxes, fontsize=11, va="top")


@diagram("Y2-D72", "LT pole erection and stay (guy) set")
def d72(fig):
    g = grid(fig, 1, 2, width_ratios=[1.4, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 80, "Pole with stay")
    gy = 18
    ax.add_patch(plt.Rectangle((0, 0), 100, gy, fc="#d7ccc8", ec="none"))
    line(ax, [(0, gy), (100, gy)], color="#5d4037", lw=2)
    ax.add_patch(plt.Polygon([(28, 4), (32, 4), (31.2, 76), (28.8, 76)], fc="#9e9e9e", ec="black", lw=1.5, zorder=4))
    line(ax, [(22, 70), (38, 70)], lw=4, color="#616161")
    for x in (23, 37):
        ax.add_patch(plt.Rectangle((x - 0.8, 70), 1.6, 3, fc="white", ec="black", zorder=5))
    ax.text(40, 70, "cross-arm with\npin insulators", fontsize=10, va="center")
    ax.annotate("", (34, gy), (34, 4), arrowprops=dict(arrowstyle="<->", lw=1.5))
    ax.text(35, 10, "depth ≈ 1/6 of\npole length\n(concrete muff)", fontsize=9, va="center")
    sx, sy = 31, 66
    ax_, ay = 70, 8
    line(ax, [(sx, sy), (60, 26)], lw=2, color="#455a64")
    ax.add_patch(plt.Polygon([(52.6, 36.6), (55.4, 38.6), (54.0, 34.2)], fc="#f5f5f5", ec="black"))
    box(ax, 51, 34, 6, 4, "", fc="white", ec="black", z=6)
    ax.text(58, 37, "stay (egg) insulator\n≥ 3 m above ground", fontsize=10)
    box(ax, 58.5, 23, 4, 4, "", fc="#ffcc80", ec="black", z=6)
    ax.text(64, 25, "turnbuckle", fontsize=10)
    line(ax, [(60, 26), (ax_, ay)], lw=3, color="#5d4037")
    ax.add_patch(plt.Rectangle((ax_ - 3, ay - 3), 6, 2, fc="#424242", angle=-30))
    ax.text(74, 6, "stay rod + anchor plate", fontsize=10)
    ax.text(48, 52, "stay wire 7/4.0 GI", fontsize=10, rotation=-52)
    ax.text(36, 30, "30°–45°", fontsize=11, color=SAFFRON)
    a2 = canvas_ax(fig.add_subplot(g[1]), 60, 80, "Steps")
    box(a2, 2, 6, 56, 68, "1. Mark position; dig pit (≈ 1.5 m)\n2. Place base plate / padding\n"
        "3. Raise pole with derrick / crane\n4. Plumb (vertical) both ways\n5. Concrete muff, cure 7 days\n"
        "6. Stay: opposite to the line pull;\n   at angle / dead-end poles\n7. Fit stay insulator above the\n"
        "   height a person can reach\n8. Tighten turnbuckle; earth the\n   pole and stay rod", fc=PALE, fs=12)


@diagram("Y2-D73", "Domestic overhead service connection")
def d73(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    ax.add_patch(plt.Rectangle((0, 0), 150, 8, fc="#d7ccc8"))
    ax.add_patch(plt.Polygon([(14, 8), (17, 8), (16.4, 74), (14.6, 74)], fc="#9e9e9e", ec="black", zorder=4))
    line(ax, [(9, 70), (22, 70)], lw=4, color="#616161")
    ax.text(15.5, 76, "LT pole", ha="center", fontsize=11)
    box(ax, 100, 8, 44, 50, "", fc="#fff8e1", ec="#5d4037", lw=2.5, round_=False)
    ax.add_patch(plt.Polygon([(96, 58), (122, 72), (148, 58)], fc="#bcaaa4", ec="#5d4037"))
    xs = np.linspace(20, 100, 60)
    sag = 52 + 16 * ((xs - 20) / 80) - 6 * np.sin(np.pi * (xs - 20) / 80)
    ax.plot(xs, sag + 0.8, color="#455a64", lw=1.4)
    ax.plot(xs, sag, color="black", lw=2.4)
    ax.text(58, 60, "service cable (PVC / XLPE Al 2-core)\nsupported on GI bearer wire", ha="center", fontsize=10)
    box(ax, 98, 66, 5, 4, "", fc="white", ec="black", z=6)
    ax.text(104, 72, "D-bracket +\nshackle insulator", fontsize=10)
    line(ax, [(100, 68), (104, 62), (106, 66), (106, 52)], lw=2.4)
    ax.text(108, 62, "drip loop", fontsize=10)
    line(ax, [(106, 52), (106, 40)], lw=6, color="#9e9e9e")
    ax.text(108, 46, "GI / PVC pipe", fontsize=10)
    box(ax, 102, 26, 12, 12, "Energy\nmeter", fc="white", fs=9, z=5)
    box(ax, 116, 26, 12, 12, "Main\nswitch\n/ MCB", fc="white", fs=9, z=5)
    box(ax, 130, 26, 12, 12, "DB", fc="white", fs=10, z=5)
    arrow(ax, (114, 32), (116, 32), color=NAVY, lw=1.6); arrow(ax, (128, 32), (130, 32), color=NAVY, lw=1.6)
    line(ax, [(108, 26), (108, 14)], color=EA, lw=2)
    ax.text(110, 12, "earthing", fontsize=10, color=EA)
    ax.annotate("", (60, 8), (60, 58), arrowprops=dict(arrowstyle="<->", lw=1.5))
    ax.text(62, 30, "ground clearance\nacross road ≥ 5.8 m\nalong road ≥ 5.5 m", fontsize=10)
    footer(fig, "Service length normally ≤ 30 m without an intermediate support; use bearer wire; seal pipe end; "
                "meter at accessible height.")


@diagram("Y2-D74", "LT busbar with bus coupler – single line diagram")
def d74(fig):
    g = grid(fig, 1, 2, width_ratios=[1.6, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 72, "Single line")
    for k, (x, t) in enumerate([(18, "Transformer\n11 kV/433 V"), (72, "DG set\n415 V")]):
        box(ax, x - 9, 58, 18, 10, t, fc="#fff3e0" if k == 0 else "#e8f5e9", fs=10)
        line(ax, [(x, 58), (x, 52)], lw=2.4)
        box(ax, x - 5, 44, 10, 8, "ACB\nincomer", fc="white", fs=8, z=5)
        line(ax, [(x, 44), (x, 38)], lw=2.4)
    line(ax, [(4, 38), (44, 38)], lw=7, color=NAVY)
    line(ax, [(56, 38), (96, 38)], lw=7, color=NAVY)
    ax.text(24, 40.5, "Bus section A", ha="center", fontsize=11)
    ax.text(76, 40.5, "Bus section B", ha="center", fontsize=11)
    line(ax, [(44, 38), (46, 38), (46, 32)], lw=2.4); line(ax, [(56, 38), (54, 38), (54, 32)], lw=2.4)
    box(ax, 44, 26, 12, 6, "Bus\ncoupler", fc="#ffcdd2", fs=8, z=5)
    for k, x in enumerate([8, 18, 28, 38, 62, 72, 82, 92]):
        line(ax, [(x, 38), (x, 28)], lw=2)
        box(ax, x - 3, 20, 6, 8, "MC\nCB", fc="white", fs=7, z=5)
        line(ax, [(x, 20), (x, 12)], lw=2)
        ax.text(x, 10, f"F{k + 1}", ha="center", fontsize=9, va="top")
    box(ax, 4, 0, 92, 6, "Bus coupler joins A and B; incomers interlocked so DG and transformer never run in parallel.",
        fc=PALE, fs=9)
    a2 = canvas_ax(fig.add_subplot(g[1]), 60, 72, "Busbar chamber (front)")
    for k, (c, t) in enumerate([(R_, "R"), (Y_, "Y"), (B_, "B"), ("black", "N")]):
        y = 56 - k * 9
        a2.add_patch(plt.Rectangle((8, y), 44, 3, fc=c, ec="black"))
        a2.text(5, y + 1.5, t, fontsize=13, weight="bold", va="center", ha="right")
        for x in (14, 30, 46):
            a2.add_patch(plt.Rectangle((x - 1, y - 2), 2, 7, fc="#bdbdbd", ec="black", zorder=0))
    a2.text(30, 64, "Cu / Al bars on insulator supports", ha="center", fontsize=10)
    box(a2, 2, 4, 56, 18, "Phase sequence R-Y-B top→bottom (or\nleft→right); clearance ≥ 25 mm ph–ph;\n"
        "tighten with torque wrench; heat-shrink\nsleeves in colour", fc=LIGHT, fs=10)


@diagram("Y2-D78", "Public EV charging station – layout and components")
def d78(fig):
    ax = canvas_ax(fig.add_subplot(grid(fig, 1, 1, bottom=0.06)[0]), 150, 80)
    chain(ax, ["11 kV\nsupply", "Transformer\n11 kV/433 V", "LT panel\n(ACB, MCCB,\nmeters)"], 66, x0=4,
          gap=7, h=14, fs=10, colors=["#e0e0e0", "#fff3e0", LIGHT], widths=[14, 22, 20])
    bus_y = 52
    line(ax, [(64, 59), (64, bus_y)], lw=3)
    line(ax, [(14, bus_y), (140, bus_y)], lw=3)
    chg = [("DC fast\n60 kW\nCCS2 + CHAdeMO", "#e3f2fd"), ("DC fast\n30 kW\nCCS2", "#e3f2fd"),
           ("AC Type 2\n22 kW", "#e8f5e9"), ("AC Type 2\n7.4 kW", "#e8f5e9"), ("LEV / 2-3 W\n15 A socket", PALE)]
    for k, (t, c) in enumerate(chg):
        x = 14 + k * 26
        line(ax, [(x + 9, bus_y), (x + 9, 46)], lw=2)
        box(ax, x, 30, 18, 16, t, fc=c, fs=9)
        ax.add_patch(plt.Rectangle((x + 1, 6), 16, 18, fc="none", ec="#9e9e9e", ls="--", lw=1.5))
        ax.text(x + 9, 15, f"Bay {k + 1}", ha="center", fontsize=10, color="#757575")
        line(ax, [(x + 9, 30), (x + 9, 24)], lw=2, color="#212121")
    ax.text(70, 2, "Parking bays (EV symbol painted), canopy, lighting, CCTV, fire extinguisher",
            ha="center", fontsize=10)
    box(ax, 84, 58, 62, 16, "Each charger: MCCB/MCB + RCD, energy meter,\nOCPP network link to central "
        "management\n& payment app; separate earth pit", fc=PALE, fs=10)


@diagram("Y2-D79", "Home EV charger (wall box) – installation and testing")
def d79(fig):
    g = grid(fig, 1, 2, width_ratios=[1.5, 1], wspace=0.05, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 100, 70, "Wiring")
    chain(ax, ["Energy\nmeter", "Main DB", "Dedicated\n40 A MCB +\nRCD 30 mA\n(Type A/B)"], 50, x0=2, gap=6,
          h=18, fs=10, colors=[LIGHT, LIGHT, "#fff3e0"], widths=[14, 14, 20])
    line(ax, [(62, 50), (70, 50)], color=PH, lw=3)
    ax.text(66, 47, "6 mm² Cu\n3-core", fontsize=9, ha="center", va="top")
    box(ax, 70, 38, 18, 26, "Wall box\n7.4 kW\n32 A\n1-phase", fc="#e8f5e9", fs=11, z=5)
    line(ax, [(79, 38), (79, 26), (88, 20)], lw=4, color="#212121")
    ax.add_patch(plt.Circle((90, 19), 2.4, fc="#424242", zorder=5))
    ax.text(90, 14, "Type 2\nconnector", ha="center", fontsize=9, va="top")
    line(ax, [(74, 38), (74, 12)], color=EA, lw=2)
    for j, w in enumerate([2.5, 1.6, 0.7]):
        line(ax, [(74 - w, 12 - j * 0.8), (74 + w, 12 - j * 0.8)], color=EA)
    ax.text(70, 8, "dedicated\nearth pit", fontsize=9, ha="right", va="center")
    box(ax, 2, 2, 52, 26, "Check sanctioned load (add ≈ 7.5 kW);\ncable size for ≤ 3 % volt drop;\n"
        "mount 0.9–1.2 m high, covered;\nRCD Type B or 6 mA DC detection\nin charger.", fc=PALE, fs=10)
    a2 = fig.add_subplot(g[1])
    table(a2, [["Test before handing over", "Expected"], ["Earth resistance", "< 1 Ω (pit)"],
               ["Insulation (500 V)", "≥ 1 MΩ"], ["RCD trip test (30 mA)", "trips < 300 ms"],
               ["Polarity / N–E voltage", "correct / < 2 V"], ["Test charge with EV", "charging starts, current OK"]],
          [0.55, 0.45], fs=12, title="Testing", row_h=0.12)
