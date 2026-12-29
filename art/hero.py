"""Wick: a small candle in a cloak. Parts, bones and moves."""
from paint import *

D = 215
WAX = [hexc(c) for c in ("#8d7f8f", "#cdbcb4", "#f3e6cf", "#fff8e6")]
CLOAK = [hexc(c) for c in ("#140f22", "#241a3a", "#3b2b5c", "#5f4a86", "#9a83bd")]
DARK = [hexc(c) for c in ("#0c0a16", "#191427", "#2b2240", "#463a5e")]
STEEL = [hexc(c) for c in ("#3a4256", "#7f8ea6", "#c9d6e2", "#ffffff")]


BARE = {}


def head():
    s = Sheet(170, 190)
    yy, xx = np.mgrid[0:s.h, 0:s.w]
    o = curve([(80, 18), (114, 30), (138, 72), (143, 118), (122, 153), (88, 164), (54, 156), (31, 126), (30, 82), (48, 38)])
    s.solid(o, [hexc(c) for c in ("#8a7390", "#c9b0ae", "#ecd9c0", "#fff6e2", "#fffdf4")], light=(-0.35, -0.85), stuff="flesh", round_=60, rough=0, grain=60, seed=3, up=0.30, tone=0.06)
    body = s.a.copy()
    s.shaded("#8d74a8", 0.86, (-20, -15), 1.6)
    s.shaded("#b79ab8", 0.45, (-34, -24), 4.0)
    glow_ = np.exp(-(((xx - 84) / 58) ** 2 + ((yy - 24) / 46) ** 2)) * s.a
    s.tint(hexc("#ffb45e"), 0.62, glow_)
    # wax that has run down from the flame and set: a heavy rim and long drips, each with its shade
    drips = Sheet(170, 190)
    rim = [(44, 40), (52, 22), (84, 12), (116, 22), (126, 42)]
    runs = [(48, 78, 13), (62, 58, 11), (76, 96, 14), (92, 54, 11), (106, 74, 13), (120, 60, 11)]
    path = [(44, 36)]
    for (x, deep, wd) in runs:
        path += [(x - wd * 0.62, 44), (x - wd * 0.50, deep - 7), (x, deep + 3), (x + wd * 0.50, deep - 7), (x + wd * 0.62, 44)]
    outline = np.concatenate([curve([(40, 40), (50, 22), (84, 11), (118, 21), (130, 42)], False, 8), np.array(path[::-1], float)])
    drips.solid(curve([tuple(v) for v in outline[::1]], True, 3), [hexc(c) for c in ("#b58e86", "#ecd2b0", "#fff0d2", "#fffaf0")], light=(-0.4, -0.8), stuff="flesh", round_=9, rough=0, seed=5, up=0.35, tone=0.12)
    under = nd.shift(drips.a, (5, 4), order=1) * (1 - drips.a) * body
    s.rgb = s.rgb * (1 - (under * 0.55)[..., None]) + hexc("#7d5a72") * (under * 0.55)[..., None]
    drips.shaded("#b58aa0", 0.6, (-3.5, -3), 0.8)
    for (x, deep, wd) in runs:
        strokes(drips, [stroke([(x - wd * 0.18, 34), (x - wd * 0.2, (deep + 34) / 2), (x - wd * 0.12, deep - 7)], 2.6, (0.5, 1))], [hexc("#fffdf4")], 1)
    s.put(drips, 0, 0)
    s.solid(curve([(85 + 27 * math.cos(a), 21 + 9 * math.sin(a)) for a in np.linspace(0, 6.28, 10)[:-1]]), [hexc(c) for c in ("#c4783a", "#ffb45a", "#ffe6a8")], stuff="flesh", round_=8, rough=0, tone=0.1)
    s.glow = np.maximum(s.glow, fill(s.h, s.w, curve([(85 + 24 * math.cos(a), 21 + 7 * math.sin(a)) for a in np.linspace(0, 6.28, 10)[:-1]])) * 0.8)
    strokes(s, [stroke([(85, 24), (82, 12), (88, 2)], 8, (1, 0.7))], [hexc("#1c0f14")], 6)
    for x in (58, 136):
        s.tint(hexc("#ee8a72"), 0.34, np.exp(-(((xx - x) / 11) ** 2 + ((yy - 138) / 6) ** 2)) * (s.a > 0.5))
    BARE["wax"] = s.rgb.copy()
    # eyes: two tall dark almonds, close together, a little to the front
    for x, w, sd in ((82, 15.5, -1), (119, 13.5, 1)):
        e = curve([(x + w * math.cos(a) + sd * 1.5 * math.sin(a), 110 + 25 * math.sin(a)) for a in np.linspace(0, 6.28, 14)[:-1]])
        s.lay(nd.gaussian_filter(fill(s.h, s.w, e), 2.5) * 0.35, hexc("#7d5a72"), s.z)
        s.lay(fill(s.h, s.w, e), hexc("#0f0a18"), s.z - 2)
        s.lay(fill(s.h, s.w, curve([(x + w * 0.55 * math.cos(a), 124 + 7 * math.sin(a)) for a in np.linspace(0, 6.28, 9)[:-1]])) * 0.30, hexc("#7a5a9a"))
        s.lay(fill(s.h, s.w, curve([(x - 4 + 4.6 * math.cos(a), 98 + 6.6 * math.sin(a)) for a in np.linspace(0, 6.28, 9)[:-1]])), hexc("#fff2d0"), None, 0.7)
    s.glow = np.maximum(s.glow, glow_ * 0.35)
    s.save("hero/head", glow=True)


def blink():
    s = Sheet(170, 190)
    for x, w in ((82, 15), (119, 13)):
        m = fill(s.h, s.w, curve([(x + (w + 2) * math.cos(a), 108 + 26 * math.sin(a)) for a in np.linspace(0, 6.28, 14)[:-1]]))
        s.lay(nd.gaussian_filter(m, 1.0), BARE["wax"], 4.0)
        strokes(s, [stroke([(x - w, 110), (x, 116), (x + w, 110)], 5, (0.8, 0.8))], [hexc("#120d1c")], 4)
    s.save("hero/blink", normal=False)


def faces():
    """Other looks of his eyes, laid over the ones he has: set, struck, startled, at ease."""
    dark = hexc("#0f0a18")
    for name in ("set", "hurt", "wide", "calm"):
        s = Sheet(170, 190)
        for x, w, sd in ((82, 15, -1), (119, 13, 1)):
            cover = fill(s.h, s.w, curve([(x + (w + 3) * math.cos(a), 110 + 28 * math.sin(a)) for a in np.linspace(0, 6.28, 14)[:-1]]))
            s.lay(nd.gaussian_filter(cover, 1.0), BARE["wax"], 4.0)
            if name == "set":
                m = fill(s.h, s.w, curve([(x + w * math.cos(a), 111 + 19 * math.sin(a)) for a in np.linspace(0, 6.28, 14)[:-1]]))
                yy, xx = np.mgrid[0:s.h, 0:s.w]
                s.lay(m * smooth(-1, 1, yy - (101 - sd * 0.34 * (xx - x))), dark, 2.0)
                s.lay(fill(s.h, s.w, curve([(x + 1 + 3 * math.cos(a), 112 + 4 * math.sin(a)) for a in np.linspace(0, 6.28, 9)[:-1]])), hexc("#ffe9c0"), None, 0.7)
                strokes(s, [stroke([(x - w - 3, 101 + sd * 5.5), (x + w + 3, 101 - sd * 5.5)], 6, (0.7, 0.7))], [dark], 5)
            elif name == "hurt":
                strokes(s, [stroke([(x + sd * w, 97), (x - sd * w * 0.6, 109), (x + sd * w, 121)], 7, (0.8, 0.8))], [dark], 5)
            elif name == "wide":
                s.lay(fill(s.h, s.w, curve([(x + (w + 1.5) * math.cos(a), 106 + 26 * math.sin(a)) for a in np.linspace(0, 6.28, 14)[:-1]])), dark, 2.0)
                s.lay(fill(s.h, s.w, curve([(x - 3 + 5.5 * math.cos(a), 94 + 8 * math.sin(a)) for a in np.linspace(0, 6.28, 9)[:-1]])), hexc("#fff2d8"), None, 0.8)
            else:
                strokes(s, [stroke([(x - w, 108), (x, 117), (x + w, 108)], 6, (0.8, 0.8))], [dark], 4)
        s.save(f"hero/{name}", normal=False)


def cloak():
    """The cloak hangs from the neck; three bones bend it."""
    w, h = 230, 250
    s = Sheet(w, h)
    hem = [(24, 214), (44, 232), (60, 212), (78, 238), (98, 216), (118, 242), (138, 218), (158, 236), (174, 212), (206, 218)]
    o = np.concatenate([curve([(96, 12), (72, 40), (50, 100), (30, 170), hem[0]], False, 8), np.array(hem[1:-1]), curve([hem[-1], (196, 160), (176, 100), (152, 40), (128, 12)], False, 8)])
    s.solid(o, CLOAK, stuff="cloth", light=(-0.6, -0.6), round_=40, rough=0.10, grain=50, seed=9, brush=2, up=0.5)
    for (x0, x1, t) in [(104, 66, 0.5), (112, 104, 0.4), (120, 150, 0.45), (98, 44, 0.4), (128, 184, 0.35)]:
        strokes(s, [stroke([(x0, 40), ((x0 + x1) / 2, 120), (x1, 222)], 9, lambda v: math.sin(math.pi * min(1, v + 0.05)))], [mix(CLOAK[1], CLOAK[0], 0.5)], 3)
        strokes(s, [stroke([(x0 - 7, 46), ((x0 + x1) / 2 - 8, 120), (x1 - 9, 216)], 5, lambda v: math.sin(math.pi * min(1, v + 0.05)))], [mix(CLOAK[2], CLOAK[3], t)], 5)
    s.shaded("#5a4a86", 0.75, (-16, -7), 2.0)
    band = [(26, 200), (45, 217), (61, 198), (79, 223), (98, 202), (118, 227), (138, 204), (157, 221), (173, 198), (202, 204)]
    for a_, b_ in zip(band, band[1:]):
        strokes(s, [stroke([a_, ((a_[0] + b_[0]) / 2, (a_[1] + b_[1]) / 2 + 1), b_], 5, (0.9, 0.9))], [hexc("#d9a45c")], 2)
    s.light_rim(CLOAK[4], 0.7, (-0.7, -0.7), 2.4)
    s.light_rim(hexc("#ffb878"), 0.55, (0.5, -0.9), 2.4)
    s.save("hero/cloak")
    # the collar, a ruff of wax-spotted cloth
    c = Sheet(150, 74)
    for n in range(7):
        x = 20 + n * 18
        c.solid(curve([(x - 16, 24), (x, 12), (x + 16, 24), (x + 9, 52 + 7 * (n % 2)), (x - 9, 50 + 7 * (n % 2))]), CLOAK[1:], stuff="cloth", round_=10, rough=0.05, seed=n, brush=1, up=0.4)
    c.light_rim(CLOAK[4], 0.5, (-0.6, -0.8), 1.5)
    c.save("hero/collar")


def limbs():
    s = Sheet(44, 78)
    s.solid(stroke([(22, 6), (22, 38), (20, 66)], 17, (1.0, 0.72)), DARK, stuff="flesh", round_=8, rough=0, brush=1)
    s.solid(curve([(10, 62), (26, 58), (40, 70), (34, 77), (10, 77)]), DARK, stuff="flesh", round_=7, rough=0, brush=1, tone=0.1)
    s.light_rim(CLOAK[3], 0.6, (-0.8, -0.4), 1.4)
    s.save("hero/leg")
    s = Sheet(84, 74)
    s.solid(curve([(42, 6), (68, 18), (74, 44), (58, 66), (26, 66), (10, 44), (16, 18)]), DARK, stuff="flesh", round_=20, rough=0, brush=1)
    s.light_rim(CLOAK[3], 0.5, (-0.7, -0.6), 1.6)
    s.save("hero/hips")
    s = Sheet(40, 84)
    s.solid(stroke([(20, 8), (21, 44), (19, 74)], 14, (1.0, 0.8)), CLOAK[1:], stuff="cloth", round_=7, rough=0, brush=1, tone=0.12)
    s.solid(curve([(19 + 8.5 * math.cos(a), 74 + 8 * math.sin(a)) for a in np.linspace(0, 6.28, 9)[:-1]]), WAX, stuff="flesh", round_=7, rough=0, brush=1)
    s.light_rim(CLOAK[4], 0.7, (-0.7, -0.5), 1.6)
    s.save("hero/arm")
    # the needle: a long pin with a ring for a head
    s = Sheet(260, 40)
    s.solid(np.array([(56, 15), (180, 13), (256, 20), (180, 26), (56, 25)]), STEEL, stuff="metal", light=(-0.2, -1), round_=6, rough=0, brush=0, up=0.8)
    s.solid(np.array([(8, 16), (58, 15), (58, 25), (8, 24)]), [hexc(c) for c in ("#2a1a22", "#59323a", "#8d5548")], round_=5, rough=0, brush=0)
    for k in range(5):
        strokes(s, [stroke([(14 + k * 9, 15), (18 + k * 9, 25)], 2.4, (1, 1))], [hexc("#1c1018")], 4)
    s.solid(np.array([(54, 8), (62, 8), (62, 32), (54, 32)]), STEEL, stuff="metal", round_=4, rough=0, brush=0, tone=-0.1)
    s.light_rim([1, 1, 1], 0.5, (-0.1, -1), 1.2)
    s.save("hero/needle")


def flame(frames=12, n=160, tall=220):
    """A flame that burns round and round, for a sheet."""
    out = Sheet(n * frames, tall)
    noise_ = noise(tall * 2, n, 46, 21, 3, wrap=True)
    yy, xx = np.mgrid[0:tall, 0:n]
    v = 1 - yy / tall
    for f in range(frames):
        shift = int(f / frames * tall * 2)
        nz = np.roll(noise_, -shift, 0)[:tall]
        nz2 = np.roll(np.roll(noise_, -shift, 0), n // 3, 1)[tall:]
        sway = np.sin(v * 4.2 - f / frames * 2 * math.pi) * 9 * v
        x = (xx - n / 2 - sway - nz * 15 * v) / (n * 0.5)
        prof = 0.40 * np.sqrt(np.clip(v / 0.20, 0, 1)) * np.clip(1 - v, 0, 1) ** 0.62 * (1 + 0.24 * nz2 * v)
        d = np.abs(x) / np.maximum(prof, 1e-3)
        body = smooth(1.05, 0.72, d) * (v > 0.02)
        heat = np.clip(1.15 - d * 0.55 - v * 0.62, 0, 1)
        col = ramp(heat, [hexc("#ff5a1c"), hexc("#ff8a24"), hexc("#ffc14a"), hexc("#fff0b0"), hexc("#ffffff")])
        blue = smooth(0.16, 0.02, v) * 0.6
        col = col * (1 - blue[..., None]) + hexc("#5a8cff") * blue[..., None]
        a = body * smooth(0.0, 0.05, v) * smooth(1.0, 0.86, v)
        out.rgb[:, f * n:(f + 1) * n] = col
        out.a[:, f * n:(f + 1) * n] = np.clip(a, 0, 1)
    out.save("hero/flame", normal=False)
    open(os.path.join(OUT, "hero/flame.sheet"), "w").write(f'format = 1\ncells = [{frames}, 1]\ndots = {D}\npivot = [0.5, 0.03]\n\n[[clip]]\nname = "burn"\nframes = {list(range(frames))}\ntime = 0.055\n')


def cloak_mesh():
    """A grid over the cloak, tied to the chest and three bones that hang from it."""
    w, h = 230, 250
    cols, rows = 5, 6
    spots, binds, corners = [], [], []
    # bones: chest at the neck (112, 12 from the top); hem bones at 70, 140, 205 down, in puppet space
    neck = (112, 14)
    downs = [0, 32, 64]
    for j in range(rows):
        for i in range(cols):
            u, v = i / (cols - 1), j / (rows - 1)
            spots += [round(u, 4), round(v, 4)]
            x, y = (u * w - neck[0]) * 0.90, -(v * h - neck[1]) * 0.55
            t = max(0, min(2, v * 2.6 - 0.35))
            k = int(min(1, t))
            f = t - k
            row = []
            for b, share in ((k, 1 - f), (k + 1, f)):
                if share > 0.001:
                    row += [CAPE[b], round(x, 1), round(y + downs[b], 1), round(share, 3)]
            binds.append(row)
    for j in range(rows - 1):
        for i in range(cols - 1):
            a = j * cols + i
            corners += [a, a + 1, a + cols, a + cols, a + 1, a + cols + 1]
    return spots, corners, binds


BONES = [
    ("root", "", 0, 0, 0),
    ("hips", "root", 0, 66, 0),
    ("chest", "hips", 0, 50, 0),
    ("head", "chest", 2, 14, 0),
    ("fire", "head", 2, 137, 0),
    ("cape1", "chest", 0, 4, 0),
    ("cape2", "cape1", 0, -32, 0),
    ("cape3", "cape2", 0, -32, 0),
    ("leg_l", "hips", -14, 2, 0),
    ("leg_r", "hips", 12, 2, 0),
    ("arm", "chest", 10, -8, 0),
    ("needle", "arm", 0, -62, 0),
]
CAPE = [5, 6, 7]


EASES = {"smooth": "both", "linear": "linear", "hold": "hold"}


def fmt(rows):
    return "[" + ", ".join("[" + ", ".join(f"{v:g}" for v in r) + "]" for r in rows) + "]"


CLIPS = {
    "idle": dict(time=2.4, turn=dict(chest=[(0, 0), (1.2, 1.5)], head=[(0, 0), (1.3, -2.5)], arm=[(0, 14), (1.2, 18)], needle=[(0, 58)], cape1=[(0, 0), (1.2, 2)], cape2=[(0, 0), (1.4, 3)]), move=dict(hips=[(0, 0, 0), (1.2, 0, -3)], head=[(0, 0, 0), (1.3, 0, -2)])),
    "run": dict(time=0.46, turn=dict(hips=[(0, -17)], chest=[(0, -7), (0.115, -4), (0.23, -7), (0.345, -4)], head=[(0, 17), (0.115, 13), (0.23, 17), (0.345, 13)], leg_l=[(0, 60), (0.115, 14), (0.23, -52), (0.345, 4)], leg_r=[(0, -52), (0.115, 4), (0.23, 60), (0.345, 14)], arm=[(0, -46), (0.23, -28)], needle=[(0, -104), (0.23, -112)], cape1=[(0, -26), (0.115, -20), (0.23, -26), (0.345, -20)], cape2=[(0, -16), (0.115, -26), (0.23, -16), (0.345, -26)], cape3=[(0, -14), (0.115, -26), (0.23, -14), (0.345, -26)]), move=dict(hips=[(0, 0, -6), (0.115, 0, 6), (0.23, 0, -6), (0.345, 0, 6)], leg_l=[(0, 0, 0), (0.115, 0, 0), (0.23, 0, 0), (0.345, 0, 13)], leg_r=[(0, 0, 0), (0.115, 0, 13), (0.23, 0, 0), (0.345, 0, 0)]), marks=dict(step=[0.05, 0.28])),
    "rise": dict(time=0.4, loop=False, turn=dict(cape3=[(0, 0), (0.15, -26)], hips=[(0, -10), (0.12, -24)], head=[(0, 8), (0.12, 24)], leg_l=[(0, 20), (0.12, 88)], leg_r=[(0, -20), (0.12, -54)], arm=[(0, 20), (0.12, -58)], needle=[(0, -60), (0.12, -92)], cape1=[(0, -6), (0.15, -30)], cape2=[(0, 4), (0.15, -22)]), size=dict(root=[(0, 0.80, 1.24), (0.16, 0.92, 1.10), (0.4, 0.95, 1.06)])),
    "fall": dict(time=0.5, turn=dict(hips=[(0, 8), (0.25, 10)], head=[(0, -8), (0.25, -6)], leg_l=[(0, 58), (0.25, 66)], leg_r=[(0, -34), (0.25, -44)], arm=[(0, 112), (0.25, 126)], needle=[(0, -40), (0.25, -34)], cape1=[(0, -30), (0.25, -38)], cape2=[(0, -44), (0.25, -34)], cape3=[(0, -34), (0.25, -50)]), size=dict(root=[(0, 0.95, 1.05)])),
    "land": dict(time=0.2, loop=False, ease="smooth", turn=dict(head=[(0, 6), (0.2, 0)], leg_l=[(0, -22), (0.2, 0)], leg_r=[(0, 22), (0.2, 0)], arm=[(0, 40), (0.2, 14)], needle=[(0, 50), (0.2, 58)]), move=dict(hips=[(0, 0, -22), (0.09, 0, -12), (0.2, 0, 0)]), size=dict(root=[(0, 1.24, 0.76), (0.09, 0.95, 1.07), (0.2, 1, 1)])),
    "dash": dict(time=0.3, loop=False, turn=dict(hips=[(0, -52), (0.3, -46)], chest=[(0, -10)], head=[(0, 42), (0.3, 40)], leg_l=[(0, -34)], leg_r=[(0, -20)], arm=[(0, -70)], needle=[(0, 96)], cape1=[(0, -20)], cape2=[(0, -8), (0.15, -16)], cape3=[(0, 6), (0.15, -10)]), size=dict(root=[(0, 1.32, 0.80), (0.12, 1.2, 0.88), (0.3, 1.0, 1.0)])),
    "strike_a": dict(time=0.28, loop=False, ease="smooth", turn=dict(hips=[(0, 8), (0.05, -18), (0.16, -16), (0.28, -4)], chest=[(0, 10), (0.05, -18), (0.28, -2)], head=[(0, -8), (0.05, 16), (0.28, 2)], arm=[(0, 178), (0.05, 100), (0.09, 70), (0.16, 60), (0.28, 24)], needle=[(0, 74), (0.05, -30), (0.09, -52), (0.16, -54), (0.28, 46)], leg_l=[(0, 0), (0.05, 46), (0.16, 42), (0.28, 6)], leg_r=[(0, 0), (0.05, -44), (0.16, -40), (0.28, -4)], cape1=[(0, 8), (0.06, -28), (0.28, -6)], cape2=[(0, 6), (0.06, -30), (0.28, -6)])),
    "strike_b": dict(time=0.28, loop=False, ease="smooth", turn=dict(hips=[(0, -18), (0.05, -6), (0.17, -4), (0.28, 0)], chest=[(0, -16), (0.05, 8), (0.28, 2)], head=[(0, 12), (0.05, -6), (0.28, 0)], arm=[(0, 16), (0.05, 84), (0.1, 104), (0.17, 108), (0.28, 30)], needle=[(0, -74), (0.05, -92), (0.1, -82), (0.17, -74), (0.28, 46)], leg_l=[(0, 34), (0.05, 42), (0.17, 38), (0.28, 0)], leg_r=[(0, -34), (0.05, -42), (0.17, -38), (0.28, 0)], cape1=[(0, -20), (0.06, 14), (0.28, 0)], cape2=[(0, -16), (0.06, 20), (0.28, 0)])),
    "strike_up": dict(time=0.28, loop=False, ease="smooth", turn=dict(hips=[(0, 4), (0.05, -4), (0.28, 0)], head=[(0, 0), (0.05, 20), (0.28, 4)], arm=[(0, 70), (0.05, 150), (0.1, 176), (0.17, 180), (0.28, 60)], needle=[(0, -80), (0.05, -62), (0.1, -62), (0.17, -58), (0.28, 40)], cape1=[(0, 0), (0.08, -10), (0.28, 0)]), size=dict(root=[(0, 1.06, 0.92), (0.06, 0.92, 1.1), (0.28, 1, 1)])),
    "strike_down": dict(time=0.30, loop=False, ease="smooth", turn=dict(hips=[(0, 10), (0.06, 24), (0.30, 6)], head=[(0, -10), (0.06, -28), (0.30, -8)], arm=[(0, 80), (0.05, 14), (0.1, -6), (0.18, -10), (0.3, 30)], needle=[(0, -30), (0.05, -124), (0.1, -114), (0.18, -108), (0.3, 40)], leg_l=[(0, 40), (0.30, 26)], leg_r=[(0, 30), (0.30, -10)], cape1=[(0, -40), (0.30, -20)], cape2=[(0, -40), (0.30, -20)])),
    "cling": dict(time=1.0, turn=dict(hips=[(0, 14)], head=[(0, -20), (0.5, -16)], leg_l=[(0, 88)], leg_r=[(0, 46)], arm=[(0, 118), (0.5, 114)], needle=[(0, -206)], cape1=[(0, -10), (0.5, -14)], cape2=[(0, -14), (0.5, -20)])),
    "hurt": dict(time=0.36, loop=False, turn=dict(hips=[(0, 34), (0.36, 8)], chest=[(0, 14), (0.36, 0)], head=[(0, 30), (0.36, 0)], leg_l=[(0, 70), (0.36, 0)], leg_r=[(0, 96), (0.36, 0)], arm=[(0, 130), (0.36, 20)], needle=[(0, -60), (0.36, 40)], cape1=[(0, 40), (0.36, 0)], cape2=[(0, 40), (0.36, 0)]), size=dict(root=[(0, 0.8, 1.15), (0.1, 1.1, 0.92), (0.36, 1, 1)])),
    "sit": dict(time=3.0, turn=dict(hips=[(0, 4)], chest=[(0, -6), (1.5, -3)], head=[(0, -10), (1.5, -13)], leg_l=[(0, 84)], leg_r=[(0, 76)], arm=[(0, 40)], needle=[(0, 118)], cape1=[(0, 10)], cape2=[(0, 24)]), move=dict(hips=[(0, 0, -42), (1.5, 0, -44)])),
    "heal": dict(time=0.8, turn=dict(hips=[(0, 0)], chest=[(0, -8), (0.4, -10)], head=[(0, -14), (0.4, -18)], leg_l=[(0, 60)], leg_r=[(0, -54)], arm=[(0, 30), (0.4, 36)], needle=[(0, 58)], cape1=[(0, 10), (0.4, 18)], cape2=[(0, 24), (0.4, 34)]), move=dict(hips=[(0, 0, -26), (0.4, 0, -30)])),
    "swim": dict(time=0.8, turn=dict(hips=[(0, -58), (0.4, -64)], head=[(0, 46), (0.4, 52)], leg_l=[(0, 26), (0.4, -26)], leg_r=[(0, -26), (0.4, 26)], arm=[(0, -40), (0.4, 40)], needle=[(0, 80)], cape1=[(0, 6), (0.4, -10)], cape2=[(0, 16), (0.4, -16)], cape3=[(0, 20), (0.4, -20)])),
}


def write():
    out = ['format = 1', f'dots = {D}', '']
    for name, up, x, y, t in BONES:
        out += ["[[bone]]", f'name = "{name}"'] + ([f'parent = "{up}"'] if up else []) + [f"at = [{x}, {y}]"] + ([f"turn = {t}"] if t else []) + [""]
    spots, corners, binds = cloak_mesh()
    def part(name, bone, image, at=(0, 0), pivot=(0.5, 0.5), turn=0, **more):
        out.extend(["[[part]]", f'name = "{name}"', f'bone = "{bone}"', f'image = "{image}"', f"at = [{at[0]}, {at[1]}]", f"pivot = [{pivot[0]}, {pivot[1]}]"] + ([f"turn = {turn}"] if turn else []) + [f"{k} = {v}" for k, v in more.items()] + [""])
    part("needle", "needle", "hero/needle", (0, 0), (0.13, 0.5), 0)
    part("leg_far", "leg_r", "hero/leg", (0, 6), (0.5, 0.97), tint="[0.62, 0.62, 0.7]")
    part("leg_near", "leg_l", "hero/leg", (0, 6), (0.5, 0.97))
    part("hips", "hips", "hero/hips", (0, 8), (0.5, 0.5))
    out.extend(["[[part]]", 'name = "cloak"', 'bone = "chest"', 'image = "hero/cloak"', "spots = " + str(spots), "corners = " + str(corners), "binds = " + str(binds), ""])
    part("arm", "arm", "hero/arm", (0, 0), (0.5, 0.90))
    part("collar", "chest", "hero/collar", (2, 6), (0.5, 0.5), size="[0.72, 0.7]")
    part("head", "head", "hero/head", (0, -30), (0.47, 0.0))
    part("lids", "head", "", (0, -30), (0.47, 0.0))
    out += ['[[box]]', 'name = "body"', 'bone = "hips"', "at = [-34, -60, 68, 210]", ""]
    for clip, at in (("strike_a", [0, 14, 350, 230]), ("strike_b", [0, 14, 350, 230]), ("strike_up", [-140, 170, 280, 290]), ("strike_down", [-130, -200, 260, 260])):
        out += ['[[box]]', 'name = "blade"', 'bone = "root"', f"at = {at}", f'clip = "{clip}"', "from = 0.0", "to = 0.14", ""]
    for name, c in CLIPS.items():
        out += ["[[clip]]", f'name = "{name}"', f"seconds = {c['time']}"] + (["loop = false"] if c.get("loop") is False else []) + ([f'ease = "{EASES[c["ease"]]}"'] if EASES.get(c.get("ease")) else [])
        for what in ("turn", "move", "size"):
            for bone, rows in c.get(what, {}).items():
                out.append(f"{what}.{bone} = {fmt(rows)}")
        for m, at in c.get("marks", {}).items():
            out.append(f"marks.{m} = {at}")
        if name == "idle":
            out.append('show.lids = [[0.0, ""], [1.9, "hero/blink"], [2.02, ""]]')
        face = dict(strike_a="set", strike_b="set", strike_up="set", strike_down="set", dash="set", cling="set", hurt="hurt", fall="wide", sit="calm", heal="calm", run="set").get(name)
        if face:
            out.append(f'show.lids = [[0.0, "hero/{face}"]]')
        out.append("")
    open(os.path.join(OUT, "hero/wick.puppet"), "w").write("\n".join(out))
    m = ['format = 1', 'start = "stand"', '', '[[act]]', 'name = "stand"', 'by = "speed"', 'clips = [["idle", 0.0], ["run", 5.5]]', '']
    acts = dict(rise="rise", fall="fall", land="land", dash="dash", strike_a="strike_a", strike_b="strike_b", strike_up="strike_up", strike_down="strike_down", cling="cling", hurt="hurt", sit="sit", heal="heal", swim="swim")
    for a, c in acts.items():
        m += ["[[act]]", f'name = "{a}"', f'clip = "{c}"'] + ([] if CLIPS[c].get("loop", True) else ["loop = false"]) + [""]
    def turn(to, when, fade, frm=None):
        m.extend(["[[turn]]"] + ([f'from = "{frm}"'] if frm else []) + [f'to = "{to}"', f'when = "{when}"', f"fade = {fade}", ""])
    for a in ("hurt", "dash", "strike_a", "strike_b", "strike_up", "strike_down"):
        turn(a, a, 0.03 if a != "hurt" else 0.0)
    for a in ("sit", "heal", "cling", "swim"):
        turn(a, a, 0.12)
        turn("stand", f"{a} < 0.5", 0.12, a)
    for a in ("stand", "land"):
        turn("rise", "leap", 0.03, a)
        turn("fall", "air > 0.5", 0.12, a)
    turn("fall", "done", 0.16, "rise")
    turn("land", "air < 0.5", 0.0, "fall")
    turn("rise", "leap", 0.03, "fall")
    turn("land", "air < 0.5", 0.03, "rise")
    turn("stand", "done", 0.10, "land")
    turn("stand", "speed > 2", 0.10, "land")
    for a in ("strike_a", "strike_b", "strike_up", "strike_down", "dash", "hurt"):
        turn("fall", "done and air > 0.5", 0.12, a)
        turn("stand", "done", 0.12, a)
    open(os.path.join(OUT, "hero/wick.moves"), "w").write("\n".join(m))


if __name__ == "__main__":
    head(); blink(); faces(); cloak(); limbs(); flame(); write()
