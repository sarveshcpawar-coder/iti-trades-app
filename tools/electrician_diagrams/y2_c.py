"""Year 2 – electronics (Y2-D39 to Y2-D47)."""
import numpy as np
import matplotlib.pyplot as plt
import schemdraw.elements as elm
import schemdraw.logic as logic

from common import (resistor, capacitor, NAVY, SAFFRON, LIGHT, PALE, GREEN, PH, NE, B_, diagram, grid, panel_title, footer,
                    circuit, canvas_ax, box, arrow, line, dot, graph, table, flow, meter)

def diode(ax, p, q, size=1.5, color="black", text=None, toff=2.6, fs=12, fc="white", led=False):
    """Diode p→q (anode at p, cathode at q), symbol centred on the segment."""
    p, q = np.array(p, float), np.array(q, float)
    v = q - p
    L = np.hypot(*v)
    u, n = v / L, np.array([-v[1], v[0]]) / L
    m = (p + q) / 2
    a, b = m - u * size * 0.6, m + u * size * 0.6
    line(ax, [p, a], color=color)
    line(ax, [b, q], color=color)
    ax.add_patch(plt.Polygon([a + n * size * 0.7, a - n * size * 0.7, b], fc=fc, ec=color, lw=2, zorder=5))
    line(ax, [b + n * size * 0.7, b - n * size * 0.7], color=color, lw=2.6, z=6)
    if led:
        for k in (0, 0.6):
            arrow(ax, m + n * (size + k) + u * 0.2, m + n * (size + 1.6 + k) + u * 1.0, color=SAFFRON, lw=1.5)
    if text:
        t = m + n * toff
        ax.text(t[0], t[1], text, ha="center", va="center", fontsize=fs, zorder=6)


def bridge(ax, cx, cy, r=7, fs=11, names=True):
    """Diamond bridge. Returns dict of vertices: ac1 (top), ac2 (bottom), pos (right), neg (left)."""
    T, B, R, L = (cx, cy + r), (cx, cy - r), (cx + r, cy), (cx - r, cy)
    for k, (p, q) in enumerate([(T, R), (B, R), (L, T), (L, B)]):
        diode(ax, p, q, size=1.3, text=f"D{k + 1}" if names else None,
              toff=(-2.2 if k in (0, 3) else 2.2), fs=fs)
    for v in (T, B, R, L):
        dot(ax, *v)
    return dict(ac1=T, ac2=B, pos=R, neg=L)


def cell(ax, x, y0, y1, text=None, color=PH):
    """Battery (2 cells) vertical between y0 (−) and y1 (+)."""
    m = (y0 + y1) / 2
    line(ax, [(x, y0), (x, m - 1.6)])
    line(ax, [(x, m + 1.6), (x, y1)], color=color)
    for k, (w, lw) in enumerate([(2.8, 3), (1.4, 3), (2.8, 3), (1.4, 3)]):
        line(ax, [(x - w, m + 1.6 - k * 1.05), (x + w, m + 1.6 - k * 1.05)], lw=lw)
    ax.text(x - 3.6, m + 1.4, "+", fontsize=14, color=color, ha="center", va="center")
    if text:
        ax.text(x + 3.6, m, text, fontsize=12, va="center")


def ground(ax, x, y, color="black"):
    for k, w in enumerate([2.0, 1.3, 0.6]):
        line(ax, [(x - w, y - k * 0.7), (x + w, y - k * 0.7)], color=color, lw=2)


def npn(ax, x, y, r=3.2, text=None):
    """NPN transistor in a circle; returns base, collector, emitter points."""
    ax.add_patch(plt.Circle((x, y), r, fc="white", ec="black", lw=2, zorder=4))
    line(ax, [(x - 0.8, y - 1.6), (x - 0.8, y + 1.6)], lw=3, z=5)
    b = (x - r - 2.5, y)
    line(ax, [b, (x - 0.8, y)], z=5)
    c, e = (x + 1.2, y + r + 2), (x + 1.2, y - r - 2)
    line(ax, [(x - 0.8, y + 0.7), (x + 1.2, y + 2.0), c], z=5)
    line(ax, [(x - 0.8, y - 0.7), (x + 1.2, y - 2.0), e], z=5)
    ax.annotate("", (x + 1.0, y - 1.9), (x - 0.4, y - 1.0),
                arrowprops=dict(arrowstyle="-|>", color="black", lw=2, mutation_scale=16), zorder=6)
    if text:
        ax.text(x + r + 0.8, y, text, fontsize=12, va="center", zorder=6)
    return b, c, e


BANDS = [("Black", "#000000", "0", "×1", ""), ("Brown", "#795548", "1", "×10", "±1 %"),
         ("Red", "#d32f2f", "2", "×100", "±2 %"), ("Orange", "#fb8c00", "3", "×1 k", ""),
         ("Yellow", "#fdd835", "4", "×10 k", ""), ("Green", "#2e7d32", "5", "×100 k", "±0.5 %"),
         ("Blue", "#1565c0", "6", "×1 M", "±0.25 %"), ("Violet", "#7b1fa2", "7", "×10 M", "±0.1 %"),
         ("Grey", "#9e9e9e", "8", "", ""), ("White", "#ffffff", "9", "", ""),
         ("Gold", "#c9a227", "", "×0.1", "±5 %"), ("Silver", "#bdbdbd", "", "×0.01", "±10 %")]


def resistor_body(ax, x, y, w, h, colours, lead=8):
    line(ax, [(x - lead, y + h / 2), (x, y + h / 2)], lw=3, color="#757575")
    line(ax, [(x + w, y + h / 2), (x + w + lead, y + h / 2)], lw=3, color="#757575")
    from matplotlib.patches import FancyBboxPatch
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0,rounding_size=2.5", fc="#e6cfa3",
                                ec="#6d4c41", lw=2, zorder=3))
    pos = [0.18, 0.32, 0.46, 0.8] if len(colours) == 4 else [0.15, 0.27, 0.39, 0.51, 0.82]
    for f, c in zip(pos, colours):
        ax.add_patch(plt.Rectangle((x + f * w - 1, y), 2.2, h, fc=c, ec="none", zorder=4))
    return [x + f * w + 0.1 for f in pos]


@diagram("Y2-D39", "Resistor colour code – reading the value and checking with a multimeter")
def d39(fig):
    g = grid(fig, 1, 2, width_ratios=[1, 1.15], wspace=0.05, bottom=0.08)
    ax = fig.add_subplot(g[0])
    ax.axis("off")
    panel_title(ax, "Colour code (4-band)")
    rows = [("Colour", "Digit", "Multiplier", "Tolerance")] + [(n, d, m, t) for n, c, d, m, t in BANDS]
    col_x = [0.08, 0.40, 0.58, 0.82]
    rh = 0.072
    for i, r in enumerate(rows):
        yy = 0.95 - i * rh
        if i == 0:
            ax.add_patch(plt.Rectangle((0, yy - rh / 2), 1, rh, fc=NAVY, transform=ax.transAxes))
        else:
            c = BANDS[i - 1][1]
            ax.add_patch(plt.Rectangle((0.0, yy - rh / 2 + 0.006), 0.07, rh - 0.012, fc=c, ec="#616161",
                                       transform=ax.transAxes))
            if i % 2 == 0:
                ax.add_patch(plt.Rectangle((0.07, yy - rh / 2), 0.93, rh, fc="#f5f5f5", transform=ax.transAxes,
                                           zorder=0))
        for j, t in enumerate(r):
            ax.text(col_x[j] + (0.02 if j == 0 else 0.06), yy, t, transform=ax.transAxes, va="center",
                    ha="left" if j == 0 else "center", fontsize=13, color="white" if i == 0 else "black",
                    weight="bold" if i == 0 else "normal")
    a2 = canvas_ax(fig.add_subplot(g[1]), 80, 75, "Example")
    xs = resistor_body(a2, 22, 52, 36, 11, ["#795548", "#000000", "#d32f2f", "#c9a227"])
    for x in xs:
        line(a2, [(x, 52), (x, 47)], lw=1.2, color="#616161")
    for k, (x, t) in enumerate(zip(xs, ["1st digit\nBrown = 1", "2nd digit\nBlack = 0", "Multiplier\nRed = ×100",
                                        "Tolerance\nGold = ±5 %"])):
        a2.text(8 + k * 21, 44, t, ha="center", va="top", fontsize=11)
        line(a2, [(x, 47), (8 + k * 21, 45)], lw=1.2, color="#616161")
    box(a2, 6, 22, 68, 10, "1  0  × 100  = 1000 Ω = 1 kΩ ± 5 %\n(950 Ω – 1050 Ω acceptable)", fc=PALE, fs=13)
    box(a2, 6, 2, 68, 16, "Verify: multimeter on Ω range, circuit OFF,\none end of resistor disconnected,\n"
        "do not hold both leads with fingers.", fc=LIGHT, fs=12)
    a2.text(40, 68, "Gold band on the right; read from the left", ha="center", fontsize=12, color="#616161")


def _dmm(ax, x, y, reading, w=16, h=12):
    box(ax, x, y, w, h, "", fc="#ffd54f", ec="#5d4037", lw=2)
    ax.add_patch(plt.Rectangle((x + 2, y + h - 5.5), w - 4, 4, fc="#c5e1a5", ec="black", zorder=4))
    ax.text(x + w / 2, y + h - 3.5, reading, ha="center", va="center", fontsize=13, family="monospace",
            weight="bold", zorder=5)
    ax.text(x + w / 2, y + 2.5, "▶|  diode", ha="center", fontsize=9, zorder=5)
    return (x + 4, y), (x + w - 4, y)


@diagram("Y2-D40", "Testing active and passive components with a digital multimeter")
def d40(fig):
    g = grid(fig, 1, 3, width_ratios=[1, 1, 1.15], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 50, 75, "Diode test")
    for k, (rd, fwd, yy) in enumerate([("0.62", True, 42), ("OL", False, 4)]):
        com, vo = _dmm(ax, 17, yy + 14, rd)
        dx0, dx1 = 14, 36
        ax.add_patch(plt.Rectangle((dx0 + 6, yy + 2), 10, 4, fc="#424242", ec="black", zorder=3))
        ax.add_patch(plt.Rectangle((dx0 + (14 if fwd else 6.5), yy + 2), 1.5, 4, fc="#e0e0e0", zorder=4))
        line(ax, [(dx0, yy + 4), (dx0 + 6, yy + 4)], lw=2, color="#757575")
        line(ax, [(dx0 + 16, yy + 4), (dx1, yy + 4)], lw=2, color="#757575")
        line(ax, [vo, (vo[0], yy + 10), (dx0 + 2, yy + 10), (dx0 + 2, yy + 4.5)] if fwd else
             [vo, (vo[0], yy + 10), (dx1 - 2, yy + 10), (dx1 - 2, yy + 4.5)], color=PH, lw=2)
        line(ax, [com, (com[0], yy + 8), (dx1 - 2, yy + 8), (dx1 - 2, yy + 4.5)] if fwd else
             [com, (com[0], yy + 8), (dx0 + 2, yy + 8), (dx0 + 2, yy + 4.5)], color="black", lw=2)
        ax.text(25, yy - 1, ("Forward: red on anode → 0.5–0.7 V (Si)" if fwd else
                             "Reverse: red on cathode → OL (good)"), ha="center", fontsize=10, va="top")
    ax.text(25, 37, "band = cathode (K)", ha="center", fontsize=10, color="#616161")
    a2 = canvas_ax(fig.add_subplot(g[1]), 50, 75, "Transistor = two diodes")
    cx = 25
    ln = line
    a2.text(6, 40, "B", fontsize=16, weight="bold", va="center")
    ln(a2, [(9, 40), (25, 40)], lw=2.4)
    dot(a2, 25, 40)
    for yy, tag in [(60, "C"), (20, "E")]:
        y_m = (40 + yy) / 2
        ln(a2, [(25, 40), (25, y_m - 3 * np.sign(yy - 40))], lw=2.4)
        s = np.sign(yy - 40)
        a2.add_patch(plt.Polygon([(22, y_m - 2 * s), (28, y_m - 2 * s), (25, y_m + 2 * s)], fc=NAVY, zorder=4))
        ln(a2, [(22, y_m + 2 * s), (28, y_m + 2 * s)], lw=3)
        ln(a2, [(25, y_m + 2 * s), (25, yy)], lw=2.4)
        a2.text(25, yy + 3 * s, tag, ha="center", va="center", fontsize=16, weight="bold")
    a2.text(31, 50, "B–C diode", fontsize=11)
    a2.text(31, 30, "B–E diode", fontsize=11)
    a2.text(25, 8, "NPN shown. PNP: both diodes reversed.\nC–E must read OL both ways.", ha="center",
            fontsize=11)
    a3 = fig.add_subplot(g[2])
    table(a3, [["Component", "Meter / range", "Good reading"], ["Resistor", "Ω", "colour-code value ± tol."],
               ["Capacitor", "Ω (analog) / F", "kicks then rises to ∞"], ["Inductor / coil", "Ω", "low, continuous"],
               ["Diode", "▶| diode", "0.6 V fwd, OL rev"], ["LED", "▶| diode", "glows, 1.8–3 V fwd"],
               ["NPN transistor", "▶| diode", "B(+)→E, B(+)→C ≈ 0.6 V"], ["SCR", "Ω / lamp test",
                                                                          "latches after gate pulse"]],
          [0.3, 0.3, 0.4], fs=12, title="Expected readings", row_h=0.1)


@diagram("Y2-D41", "Diode V-I characteristic – forward and reverse bias")
def d41(fig):
    from y2_a import rheostat
    g = grid(fig, 1, 2, width_ratios=[1, 1.15], wspace=0.08, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 70, 75, "Forward-bias test circuit")
    line(ax, [(8, 22), (8, 34)], lw=2.2)
    for k, w in enumerate([3.0, 1.6]):
        line(ax, [(8 - w, 35.5 + k * 1.6), (8 + w, 35.5 + k * 1.6)], lw=3)
    line(ax, [(8, 38.5), (8, 56)], color=PH)
    ax.text(3, 37, "+", fontsize=15, color=PH); ax.text(11, 31, "0–12 V\nDC", fontsize=12, va="center")
    line(ax, [(8, 56), (16, 56)], color=PH)
    rheostat(ax, (16, 56), (30, 56), text="Rheostat")
    line(ax, [(30, 56), (34, 56)], color=PH)
    meter(ax, 36.6, 56, "mA", r=2.6, fs=11)
    line(ax, [(39.2, 56), (48, 56)], color=PH)
    dot(ax, 48, 56)
    diode(ax, (48, 56), (48, 22), size=2.2, text="D (Si)\n1N4007", toff=-6, fs=12)
    line(ax, [(48, 56), (60, 56), (60, 41.6)], lw=1.8)
    meter(ax, 60, 39, "V", r=2.6)
    line(ax, [(60, 36.4), (60, 22), (8, 22)], lw=1.8)
    dot(ax, 48, 22)
    ax.text(48, 60, "anode", ha="center", fontsize=11); ax.text(48, 18, "cathode", ha="center", fontsize=11)
    box(ax, 4, 1, 62, 13, "Reverse bias: turn the diode round,\nuse a µA meter and a higher DC voltage.",
        fc=PALE, fs=12)
    ax = graph(fig.add_subplot(g[1]), "Characteristic (Si diode)", "Voltage V (V)", "Current I")
    v = np.linspace(0, 0.82, 300)
    i = np.clip(0.02 * (np.exp((v - 0.45) / 0.06) - np.exp(-0.45 / 0.06)), 0, 10)
    ax.plot(v * 4, i, color=PH, lw=3)
    vr = np.linspace(-6, 0, 300)
    ir = np.where(vr > -5, -0.25, -0.25 - (np.abs(vr) - 5) ** 2 * 10)
    ax.plot(vr, np.clip(ir, -6, 0), color=B_, lw=3)
    ax.axhline(0, color="black", lw=1.2); ax.axvline(0, color="black", lw=1.2)
    ax.set_xlim(-6.4, 3.8); ax.set_ylim(-6.5, 10.5)
    ax.annotate("knee ≈ 0.7 V", (0.68 * 4, 0.8), (0.3, 6), fontsize=13, arrowprops=dict(arrowstyle="->"))
    ax.text(2.0, 9.6, "Forward (mA)", color=PH, fontsize=13, ha="center")
    ax.text(-3.2, -1.3, "Reverse leakage (µA)", color=B_, fontsize=12, ha="center")
    ax.annotate("breakdown", (-5.5, -3), (-4.3, -5.4), fontsize=13, arrowprops=dict(arrowstyle="->"))
    ax.set_xticks([-5, 0, 0.7 * 4]); ax.set_xticklabels(["−VR", "0", "0.7"])
    ax.set_yticks([])
    ax.text(3.6, -0.6, "+V", fontsize=12, ha="right", va="top")


def _wave(ax, x0, y0, w, h, kind, title, color=NAVY):
    t = np.linspace(0, 2, 400)
    s = np.sin(2 * np.pi * t)
    if kind == "hw":
        s = np.clip(s, 0, None)
    elif kind == "fw":
        s = np.abs(s)
    elif kind == "filt":
        tt = (t * 2) % 1
        s = 1 - 0.12 * tt
    elif kind == "dc":
        s = np.ones_like(t) * 0.8
    line(ax, [(x0, y0), (x0 + w, y0)], lw=1, color="#9e9e9e")
    line(ax, [(x0, y0 - h * 0.6), (x0, y0 + h)], lw=1, color="#9e9e9e")
    ax.plot(x0 + t / 2 * w, y0 + s * h, color=color, lw=2.4)
    ax.text(x0 + w / 2, y0 + h + 2, title, ha="center", fontsize=11, weight="bold")


@diagram("Y2-D42", "Half-wave, full-wave and bridge rectifiers – with and without filter")
def d42(fig):
    from y1_c import transformer
    g = grid(fig, 2, 3, height_ratios=[1.35, 1], wspace=0.06, hspace=0.12, bottom=0.03)
    ax = canvas_ax(fig.add_subplot(g[0, 0]), 50, 42, "Half-wave (1 diode)")
    pt, pb, st, sb = transformer(ax, 8, 22, h=18, gap=5)
    line(ax, [st, (24, 31)]); diode(ax, (24, 31), (34, 31), text="D", toff=2.5)
    line(ax, [(34, 31), (40, 31)])
    resistor(ax, (40, 31), (40, 13), text="RL", toff=-3.5)
    line(ax, [(40, 13), sb])
    ax.text(2, 22, "AC", fontsize=12, va="center", ha="center")
    ax = canvas_ax(fig.add_subplot(g[0, 1]), 50, 42, "Full-wave (centre-tap, 2 diodes)")
    pt, pb, st, sb = transformer(ax, 8, 22, h=24, gap=5, turns=(6, 6))
    ct = (13, 22)
    line(ax, [ct, (18, 22)]); dot(ax, 18, 22); ax.text(16, 24, "CT", fontsize=11)
    line(ax, [st, (24, 34)]); diode(ax, (24, 34), (34, 34), text="D1", toff=2.5)
    line(ax, [sb, (24, 10)]); diode(ax, (24, 10), (34, 10), text="D2", toff=-2.5)
    line(ax, [(34, 34), (38, 34), (38, 10), (34, 10)]); dot(ax, 38, 22)
    line(ax, [(38, 22), (42, 22)]); dot(ax, 38, 34); dot(ax, 38, 10)
    resistor(ax, (42, 22), (42, 4), text="RL", toff=-3.5)
    line(ax, [(42, 4), (18, 4), (18, 22)])
    ax.text(2, 22, "AC", fontsize=12, va="center", ha="center")
    ax = canvas_ax(fig.add_subplot(g[0, 2]), 50, 42, "Bridge (4 diodes) + capacitor filter")
    pt, pb, st, sb = transformer(ax, 4, 22, h=18, gap=5)
    br = bridge(ax, 20, 22, r=8, fs=9)
    line(ax, [st, (9, 34), (20, 34), br["ac1"]])
    line(ax, [sb, (9, 10), (20, 10), br["ac2"]])
    line(ax, [br["pos"], (34, 22), (34, 36), (46, 36)], color=PH)
    dot(ax, 38, 36); dot(ax, 46, 36)
    capacitor(ax, (38, 36), (38, 4), plate=3, text="C\n+", toff=-2.6)
    resistor(ax, (46, 36), (46, 4), text="RL", toff=-3.2)
    line(ax, [(46, 4), (12, 4), (12, 22), br["neg"]])
    dot(ax, 38, 4)
    ax.text(34.5, 38, "+", fontsize=13, color=PH, weight="bold")
    a = canvas_ax(fig.add_subplot(g[1, :]), 150, 34, None)
    for k, (kind, t, c) in enumerate([("ac", "AC input", "#616161"), ("hw", "Half-wave output", PH),
                                      ("fw", "Full-wave / bridge", B_), ("filt", "With capacitor (ripple)", GREEN)]):
        _wave(a, 4 + k * 37, 14, 30, 11, kind, t, c)
    a.text(75, 0, "CRO: observe each output across RL; ripple falls as C or load resistance increases.",
           ha="center", fontsize=12, style="italic", color=NAVY)


@diagram("Y2-D43", "Transistor as a switch and as an amplifier (common emitter)")
def d43(fig):
    g = grid(fig, 1, 3, width_ratios=[1, 1.2, 0.8], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 50, 75, "Switch – relay driver")
    from y1_c import winding
    ax.text(30, 70, "+12 V", ha="center", fontsize=13, weight="bold", color=PH)
    line(ax, [(30, 68), (30, 64)], color=PH)
    dot(ax, 30, 64)
    winding(ax, (30, 64), (30, 44), turns=5, amp=1.4)
    ax.text(25, 54, "Relay\ncoil", ha="right", fontsize=12, va="center")
    line(ax, [(30, 64), (41, 64)]); line(ax, [(30, 44), (41, 44)])
    dot(ax, 30, 44)
    diode(ax, (41, 44), (41, 64), size=1.6, text="flyback\n1N4007", toff=-6.5, fs=11)
    b_, c_, e_ = npn(ax, 28.8, 34, text="BC547")
    line(ax, [c_, (30, 44)])
    line(ax, [e_, (30, 25)]); ground(ax, 30, 25)
    resistor(ax, (8, 34), b_, text="RB 4.7 kΩ", toff=2.8, fs=11)
    ax.add_patch(plt.Circle((6, 34), 1, fc="white", ec="black", lw=2, zorder=5))
    ax.text(6, 30, "Input\n0 V / 5 V", ha="center", va="top", fontsize=11)
    box(ax, 2, 2, 46, 13, "Input 5 V → Q ON (saturated) → relay ON\nDiode absorbs back-emf when Q turns OFF",
        fc=PALE, fs=10)
    ax = fig.add_subplot(g[1])
    with circuit(ax, "CE amplifier (voltage-divider bias)", unit=3) as d:
        d += (q := elm.BjtNpn(circle=True).label("Q", loc="right"))
        d += elm.Line().left().at(q.base).length(1.5)
        d += (jb := elm.Dot())
        d += elm.Capacitor().left().label("Cin", loc="top")
        d += (vin := elm.SourceSin().down().length(3))
        d += elm.Ground()
        d += elm.Resistor().up().at(jb.center).length(4).label("R1", loc="bot")
        d += (vt := elm.Dot())
        d += elm.Resistor().down().at(jb.center).length(3.2).label("R2", loc="bot")
        d += elm.Ground()
        d += elm.Resistor().up().at(q.collector).toy(vt.center).label("RC", loc="bot")
        d += elm.Dot()
        d += elm.Line().left().tox(vt.center)
        d += elm.Vdd().at((q.collector[0], vt.center[1])).label("+VCC 12 V")
        d += elm.Line().right().at(q.collector).length(1.2)
        d += elm.Capacitor().right().label("Cout", loc="top")
        d += elm.Dot(open=True).label("vout", loc="right")
        d += elm.Line().down().at(q.emitter).length(0.6)
        d += (je := elm.Dot())
        d += elm.Resistor().down().length(3).label("RE", loc="bot")
        d += (jg := elm.Ground())
        d += elm.Line().right().at(je.center).length(2.2)
        d += elm.Capacitor(polar=True).down().length(3).label("CE", loc="bot")
        d += elm.Line().left().tox(je.center)
    ax.text(vin.center[0] - 1.0, vin.center[1], "vin", ha="right", va="center", fontsize=15)
    x0, x1 = ax.get_xlim(); ax.set_xlim(x0 - 1.5, x1)
    a = canvas_ax(fig.add_subplot(g[2]), 40, 75, "Waveforms")
    t = np.linspace(0, 2, 300)
    a.plot(4 + t * 16, 58 + 2.5 * np.sin(2 * np.pi * t), color=GREEN, lw=2.4)
    a.text(20, 64, "vin (small)", ha="center", fontsize=12)
    a.plot(4 + t * 16, 34 - 9 * np.sin(2 * np.pi * t), color=PH, lw=2.4)
    a.text(20, 46, "vout (amplified,\n180° phase shift)", ha="center", fontsize=12)
    box(a, 1, 2, 38, 18, "Switch: Q in cutoff (OFF)\nor saturation (ON)\nAmplifier: Q in active\nregion",
        fc=PALE, fs=11)


@diagram("Y2-D45", "IC regulated power supply (7812) – circuit and fault finding")
def d45(fig):
    g = grid(fig, 2, 2, height_ratios=[1.3, 1], width_ratios=[1.6, 1], wspace=0.06, hspace=0.1, bottom=0.04)
    from y1_c import transformer
    ax = canvas_ax(fig.add_subplot(g[0, :]), 150, 52)
    pt, pb, st, sb = transformer(ax, 18, 30, h=20, gap=5, turns=(6, 4))
    line(ax, [(4, 40), (7, 40)], color=PH); box(ax, 7, 38.5, 6, 3, "", fc="white", lw=1.5, z=6)
    ax.text(10, 43.5, "Fuse", ha="center", fontsize=11)
    line(ax, [(13, 40), pt], color=PH); line(ax, [(4, 20), pb], color=NE)
    ax.text(2, 30, "230 V\nAC", ha="center", va="center", fontsize=12)
    ax.text(20.5, 46, "230 / 15 V", ha="center", fontsize=11)
    br = bridge(ax, 37, 30, r=9, fs=9)
    line(ax, [st, (23, 44), (37, 44), br["ac1"]])
    line(ax, [sb, (23, 16), (37, 16), br["ac2"]])
    line(ax, [br["pos"], (50, 30), (50, 40), (67, 40)], color=PH)
    line(ax, [br["neg"], (28, 8)])
    line(ax, [(28, 8), (116, 8)])
    dot(ax, 56, 40); capacitor(ax, (56, 40), (56, 8), plate=3.5, text="C1 +\n1000 µF\n25 V", toff=-5.5, fs=10)
    dot(ax, 56, 8)
    box(ax, 67, 34, 14, 12, "7812", fc="#e3f2fd", fs=14, weight="bold", z=6)
    ax.text(68, 37, "IN", fontsize=9, zorder=8); ax.text(80, 37, "OUT", fontsize=9, ha="right", zorder=8)
    ax.text(74, 35, "GND", fontsize=9, ha="center", zorder=8)
    line(ax, [(74, 34), (74, 8)]); dot(ax, 74, 8)
    line(ax, [(81, 40), (116, 40)], color=PH)
    dot(ax, 90, 40); capacitor(ax, (90, 40), (90, 8), plate=3.5, text="C2\n0.1 µF", toff=-4.5, fs=10)
    dot(ax, 90, 8)
    dot(ax, 102, 40); resistor(ax, (102, 40), (102, 26), text="1 kΩ", toff=-3.5, fs=10)
    diode(ax, (102, 26), (102, 8), size=1.5, led=True, text="LED", toff=4.5, fs=10)
    dot(ax, 102, 8)
    for y, t in [(40, "+12 V DC"), (8, "0 V")]:
        ax.add_patch(plt.Circle((117, y), 1, fc="white", ec="black", lw=2, zorder=5))
        ax.text(119.5, y, t, fontsize=13, va="center", weight="bold")
    ax.text(74, 49, "1 = IN   2 = GND   3 = OUT (front view)", ha="center", fontsize=11, color="#616161")
    a2 = canvas_ax(fig.add_subplot(g[1, 0]), 100, 36, None)
    flow(a2, ["230 V\nAC", "Step-down\ntransformer", "Bridge\nrectifier", "Filter\n(C1)", "Regulator\n7812",
              "12 V\nDC"], y=14, h=14, fs=12)
    a3 = fig.add_subplot(g[1, 1])
    table(a3, [["Fault", "Check"], ["No output", "fuse, transformer sec. AC"],
               ["Low / humming DC", "open diode, dry C1"], ["Output = input", "7812 shorted"],
               ["IC very hot", "add heat sink, check load"]], [0.4, 0.6], fs=12, row_h=0.17)


@diagram("Y2-D46", "SCR / TRIAC test and TRIAC light dimmer / fan regulator")
def d46(fig):
    g = grid(fig, 1, 3, width_ratios=[1, 1.3, 1], wspace=0.06, bottom=0.08)
    ax = canvas_ax(fig.add_subplot(g[0]), 50, 75, "SCR test (lamp method)")
    from common import lamp, switch
    cell(ax, 6, 20, 56, text="12 V\nDC")
    line(ax, [(6, 56), (16, 56)], color=PH); lamp(ax, 18.4, 56); line(ax, [(20.8, 56), (40, 56)], color=PH)
    ax.text(18.4, 60, "12 V lamp", ha="center", fontsize=11)
    diode(ax, (40, 56), (40, 20), size=2.2, text="SCR", toff=-5)
    ax.text(41.5, 52, "A", fontsize=13, weight="bold"); ax.text(41.5, 22, "K", fontsize=13, weight="bold")
    yb = 38 - 2.2 * 0.6
    line(ax, [(40, yb), (36, yb - 4), (30, yb - 4)])
    ax.text(35, yb - 7, "G", fontsize=13, weight="bold")
    dot(ax, 30, 56)
    resistor(ax, (30, 56), (30, 46), text="1 kΩ", toff=-3.5, fs=11)
    switch(ax, (30, 46), (30, yb - 4))
    ax.text(26, 40, "PB", fontsize=11, ha="right")
    line(ax, [(40, 20), (6, 20)])
    ax.text(25, 12, "Press PB → lamp ON and stays ON\n(latching). Remove supply to turn OFF.",
            ha="center", va="top", fontsize=11)
    _dimmer(fig.add_subplot(g[1]))
    a3 = canvas_ax(fig.add_subplot(g[2]), 50, 75, "Phase control")
    t = np.linspace(0, 2, 600)
    s = np.sin(2 * np.pi * t)
    a3.plot(4 + t * 20, 54 + 9 * s, color="#bdbdbd", lw=1.5)
    alpha = 0.3
    ph = (t % 0.5) / 0.5
    o = np.where(ph > alpha, s, 0)
    a3.plot(4 + t * 20, 54 + 9 * o, color=PH, lw=2.6)
    a3.text(25, 67, "Load voltage (firing angle α)", ha="center", fontsize=11)
    line(a3, [(4, 54), (44, 54)], lw=0.8, color="#9e9e9e")
    box(a3, 2, 4, 46, 34, "Turn the pot:\nR ↑ → C charges slower →\nDIAC fires later (α ↑) →\nless power, lamp dimmer\n\n"
        "TRIAC conducts in both\nhalf cycles", fc=PALE, fs=11)


def _dimmer(ax):
    """Dimmer: VR + C timing network, DIAC trigger, TRIAC drawn by hand for clear MT1/MT2/G."""
    with circuit(ax, "TRIAC dimmer / fan regulator", unit=3) as d:
        d += (src := elm.SourceSin().up().length(8).label("230 V\nAC", loc="bot"))
        d += elm.Lamp().right().length(4).label("Lamp / fan", loc="top")
        d += (j2 := elm.Dot())
        d += elm.Line().right().length(6)
        d += (j3 := elm.Dot())
        d += elm.ResistorVar().down().at(j2.center).length(3.5).label("VR\n470 kΩ", loc="top")
        d += (jc := elm.Dot())
        d += elm.Capacitor().down().length(4.5).label("C\n0.1 µF\n400 V", loc="top")
        d += (jg := elm.Dot())
        d += elm.Line().left().tox(src.start)
        d += elm.Diac().right().at(jc.center).length(3.5).label("DIAC", loc="bot")
        d += (jgate := elm.Dot(radius=0.01))
        d += elm.Line().at(j3.center).to((j3.center[0], jg.center[1]))
        d += elm.Line().at((j3.center[0], jg.center[1])).tox(jg.center)
    x3 = j3.center[0]
    yt, yb = j3.center[1], jg.center[1]
    ym = jc.center[1] + 0.3
    ax.add_patch(plt.Rectangle((x3 - 0.3, ym - 0.8), 0.6, 1.6, fc="white", ec="none", zorder=7))
    ax.add_patch(plt.Polygon([(x3 - 1.2, ym + 0.7), (x3, ym + 0.7), (x3 - 0.6, ym - 0.7)], fc="white",
                             ec="black", lw=2, zorder=8))
    ax.add_patch(plt.Polygon([(x3, ym - 0.7), (x3 + 1.2, ym - 0.7), (x3 + 0.6, ym + 0.7)], fc="white",
                             ec="black", lw=2, zorder=8))
    ax.plot([x3 - 1.3, x3 + 1.3], [ym + 0.7, ym + 0.7], color="black", lw=2, zorder=9)
    ax.plot([x3 - 1.3, x3 + 1.3], [ym - 0.7, ym - 0.7], color="black", lw=2, zorder=9)
    gx, gy = jgate.center
    ax.plot([gx, x3 - 1.0, x3 - 0.4], [gy, gy, ym - 0.7], color="black", lw=2, zorder=9)
    ax.text(x3 + 1.6, ym, "TRIAC\nBT136", fontsize=13, va="center", zorder=9)
    x0, x1 = ax.get_xlim(); ax.set_xlim(x0, x1 + 4)
    ax.text(x3 + 0.4, ym + 1.4, "MT2", fontsize=10, zorder=9)
    ax.text(x3 + 0.4, ym - 1.6, "MT1", fontsize=10, va="top", zorder=9)
    ax.text(x3 - 1.0, gy + 0.3, "G", fontsize=11, zorder=9)


GATES = [("AND", logic.And, lambda a, b: a & b), ("OR", logic.Or, lambda a, b: a | b),
         ("NAND", logic.Nand, lambda a, b: 1 - (a & b)), ("NOR", logic.Nor, lambda a, b: 1 - (a | b)),
         ("XOR", logic.Xor, lambda a, b: a ^ b)]


@diagram("Y2-D47", "Logic gates – symbols, truth tables and half adder")
def d47(fig):
    g = grid(fig, 3, 3, width_ratios=[1, 1, 1.1], wspace=0.1, hspace=0.3, bottom=0.06)
    cells = [g[0, 0], g[0, 1], g[1, 0], g[1, 1], g[2, 0], g[2, 1]]
    for (name, G, f), cell_ in zip(GATES + [("NOT", logic.Not, None)], cells):
        sub = cell_.subgridspec(1, 2, width_ratios=[1.2, 1], wspace=0.08)
        ax = fig.add_subplot(sub[0])
        with circuit(ax, None, unit=2, pad=0.3) as d:
            d += (gt := G().right())
            d += logic.Line().left().at(gt.in1).length(0.8).label("A", loc="left")
            if f:
                d += logic.Line().left().at(gt.in2).length(0.8).label("B", loc="left")
            d += logic.Line().right().at(gt.out).length(0.8).label("Y", loc="right")
        ax.set_title(name, fontsize=15, weight="bold", color=NAVY)
        at = fig.add_subplot(sub[1])
        rows = ([["A", "B", "Y"]] + [[str(a), str(b), str(f(a, b))] for a in (0, 1) for b in (0, 1)]) if f else \
            [["A", "Y"], ["0", "1"], ["1", "0"]]
        table(at, rows, [1 / len(rows[0])] * len(rows[0]), fs=12, row_h=0.19)
    sub = g[:, 2].subgridspec(2, 1, height_ratios=[1.2, 1], hspace=0.15)
    ax = fig.add_subplot(sub[0])
    with circuit(ax, None, unit=2, pad=0.4) as d:
        d += (x := logic.Xor().right())
        d += logic.Line().right().at(x.out).length(1).label("S (sum)", loc="right")
        d += (a := logic.And().right().at((x.in1[0], x.in1[1] - 3)).anchor("in1"))
        d += logic.Line().right().at(a.out).length(1).label("C (carry)", loc="right")
        d += logic.Line().left().at(x.in1).length(2.4)
        d += (ja := logic.Dot())
        d += logic.Line().left().length(0.6).label("A", loc="left")
        d += logic.Line().left().at(x.in2).length(1.4)
        d += (jb := logic.Dot())
        d += logic.Line().left().length(1.6).label("B", loc="left")
        d += logic.Line().at(ja.center).toy(a.in1)
        d += logic.Line().right().tox(a.in1)
        d += logic.Line().at(jb.center).toy(a.in2)
        d += logic.Line().right().tox(a.in2)
    ax.set_title("Half adder", fontsize=15, weight="bold", color=NAVY)
    at = fig.add_subplot(sub[1])
    table(at, [["A", "B", "S", "C"], ["0", "0", "0", "0"], ["0", "1", "1", "0"], ["1", "0", "1", "0"],
               ["1", "1", "0", "1"]], [0.25] * 4, fs=12, row_h=0.15)
    footer(fig, "Verify with IC 7408 (AND), 7432 (OR), 7404 (NOT), 7400 (NAND), 7402 (NOR), 7486 (XOR); "
                "Vcc = pin 14 (+5 V), GND = pin 7.")
