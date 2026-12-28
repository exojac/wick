"""What is met and used: lights, jars, gates, thorns, lifts, bricks, and what is drawn over the picture."""
import sys
from paint import *
from ground import KINDS
from foes import circle, BRASS, SOOT, EYE, HOT

IRON = [hexc(c) for c in ("#0b0d14", "#1b2029", "#333c49", "#5d6b79", "#a2b1ba")]
WAX = [hexc(c) for c in ("#7e6f7f", "#c2ae9f", "#efdfc4", "#fff8e6")]
CLAY = [hexc(c) for c in ("#22161c", "#4a2c30", "#84503f", "#bb8056", "#eec48c")]


def candle(s, x, y, w, h, seed=1):
    s.solid(curve([(x - w / 2, y), (x - w / 2, y - h + 6), (x, y - h), (x + w / 2, y - h + 6), (x + w / 2, y)], steps=4), WAX, round_=w * 0.4, rough=0, brush=1, seed=seed)
    for k in range(3):
        px = x + (k - 1) * w * 0.3
        s.solid(stroke([(px, y - h), (px, y - h * (0.72 - 0.12 * k))], w * 0.28, (0.8, 1.1)), WAX, round_=4, rough=0, brush=0, tone=0.08)
    strokes(s, [stroke([(x, y - h + 2), (x + 1, y - h - 9)], 4, (1, 0.7))], [hexc("#2a1a1c")], 3)


def perch():
    """Where Wick rests: an iron stand with candles, and a cushion of wax."""
    s = Sheet(420, 330)
    s.solid(curve([(60, 322), (74, 292), (210, 282), (346, 292), (360, 322)], steps=5), IRON, round_=16, rough=0.1, brush=2, up=0.6)
    s.solid(curve([(104, 288), (120, 262), (210, 254), (300, 262), (316, 288)], steps=6), WAX, round_=15, rough=0.02, brush=1)
    for sd in (-1, 1):
        s.solid(stroke([(210 + sd * 126, 300), (210 + sd * 152, 220), (210 + sd * 132, 140), (210 + sd * 158, 96)], 12, (1.2, 0.7)), IRON, round_=6, brush=1, rough=0)
        s.solid(stroke([(210 + sd * 132, 146), (210 + sd * 100, 116), (210 + sd * 88, 134), (210 + sd * 104, 146)], 8, (1, 0.5)), IRON, round_=4, brush=0, rough=0)
        s.solid(np.array([(210 + sd * 158 - 27, 92), (210 + sd * 158 + 27, 92), (210 + sd * 158 + 17, 106), (210 + sd * 158 - 17, 106)], float), IRON, round_=6, brush=0, rough=0, tone=0.1)
        candle(s, 210 + sd * 158, 93, 24, 52)
    s.light_rim(IRON[4], 0.55, (-0.4, -0.9), 1.8)
    s.save("props/perch")


def lantern():
    s = Sheet(110, 260)
    strokes(s, [stroke([(55, 0), (55, 92)], 5, (1, 1))], [IRON[2]], 3)
    s.solid(curve([(55, 84), (84, 112), (90, 122), (20, 122), (26, 112)], steps=5), IRON, round_=10, brush=1, rough=0)
    g = curve([(24, 124), (86, 124), (92, 180), (80, 214), (30, 214), (18, 180)], steps=6)
    m = fill(s.h, s.w, g)
    yy, xx = np.mgrid[0:s.h, 0:s.w]
    core = np.exp(-(((xx - 55) / 26) ** 2 + ((yy - 172) / 34) ** 2))
    s.lay(m * 0.92, ramp(core, [hexc("#7a3b16"), hexc("#e08a2c"), hexc("#ffd277"), hexc("#fff8d8")]), 4.0, core)
    for x in (22, 43, 67, 88):
        strokes(s, [stroke([(x + (55 - x) * 0.14, 122), (x, 172), (x + (55 - x) * 0.2, 216)], 5, (1, 1))], [IRON[1]], 5)
    s.solid(np.array([(24, 212), (86, 212), (78, 230), (32, 230)], float), IRON, round_=6, brush=0, rough=0)
    s.light_rim(IRON[4], 0.4, (-0.4, -0.9), 1.4)
    s.save("props/lantern", glow=True)


def jar():
    for n, (w, h) in enumerate([(120, 140), (96, 170)]):
        s = Sheet(w, h)
        o = curve([(w * 0.32, 14), (w * 0.30, 34), (w * 0.06, h * 0.46), (w * 0.14, h * 0.82), (w * 0.3, h - 6), (w * 0.7, h - 6), (w * 0.86, h * 0.82), (w * 0.94, h * 0.46), (w * 0.70, 34), (w * 0.68, 14)])
        s.solid(o, CLAY, round_=w * 0.36, rough=0.08, brush=2, up=0.4, seed=n + 3)
        strokes(s, [stroke([(w * 0.1, h * 0.44), (w * 0.5, h * 0.52), (w * 0.9, h * 0.44)], 8, (1, 1)), stroke([(w * 0.12, h * 0.60), (w * 0.5, h * 0.68), (w * 0.88, h * 0.60)], 4, (1, 1))], [CLAY[4], CLAY[4]], 6)
        s.solid(circle(w * 0.5, 14, w * 0.22, 7), CLAY, round_=6, brush=0, rough=0, tone=0.1)
        s.light_rim(CLAY[4], 0.5, (-0.6, -0.8), 1.8)
        s.save(f"props/jar{n + 1}")
    s = Sheet(40, 40)
    s.solid(np.array([(6, 8), (34, 4), (30, 34), (12, 30)], float), CLAY, round_=7, brush=1, rough=0)
    s.save("props/shard")


def ember():
    s = Sheet(54, 64)
    s.solid(curve([(27, 3), (44, 22), (47, 40), (27, 61), (7, 40), (10, 22)]), [hexc(c) for c in ("#a8350c", "#f0701c", "#ffb544", "#fff0b0")], round_=22, brush=1, rough=0, up=0.5)
    s.lay(fill(s.h, s.w, curve([(27, 22), (35, 36), (27, 50), (19, 36)])), hexc("#fffbe0"), None, 1.0)
    s.glow = np.maximum(s.glow, s.a * 0.8)
    s.save("props/ember", glow=True)


def gift():
    s = Sheet(200, 200)
    for k in range(8):
        a = k / 8 * 6.283
        s.solid(stroke([(100 + math.cos(a) * 34, 100 + math.sin(a) * 34), (100 + math.cos(a) * 62, 100 + math.sin(a) * 62), (100 + math.cos(a) * 92, 100 + math.sin(a) * 92)], 26, lambda v: math.sin(math.pi * min(1, 0.12 + v * 0.88))), [hexc(c) for c in ("#a8480c", "#f0902c", "#ffd064", "#fff8c8")], round_=9, brush=1, rough=0, seed=k)
    s.solid(circle(100, 100, 38), [hexc(c) for c in ("#c8641c", "#ffb544", "#fff0b0", "#ffffff")], round_=30, brush=1, rough=0)
    s.glow = s.a * 0.8
    s.save("props/gift", glow=True)


def gate():
    s = Sheet(150, 620)
    for k in range(4):
        x = 24 + k * 34
        s.solid(np.array([(x - 9, 34), (x + 9, 34), (x + 9, 560), (x, 606), (x - 9, 560)], float), IRON, light=(-0.8, -0.3), round_=8, brush=1, rough=0.05)
    for y in (60, 210, 360, 500):
        s.solid(np.array([(6, y), (144, y), (144, y + 20), (6, y + 20)], float), IRON, round_=7, brush=1, rough=0.05, tone=0.05)
        for k in range(4):
            s.solid(circle(24 + k * 34, y + 10, 7), IRON, round_=5, brush=0, rough=0, tone=0.12)
    s.solid(circle(75, 290, 34), BRASS, round_=22, brush=1, rough=0)
    m = fill(s.h, s.w, curve([(75, 268), (86, 290), (75, 312), (64, 290)]))
    s.lay(m, EYE, None, 1.0)
    s.light_rim(IRON[4], 0.5, (-0.8, -0.5), 1.6)
    s.save("props/gate", glow=True)


def thorns():
    for kind in KINDS:
        k = KINDS[kind]
        pal = [hexc(k["rock"][0]) * 0.8, hexc(k["rock"][1]), hexc(k["rock"][3]), hexc("#d8e2dc")]
        s = Sheet(256 * 3, 130)
        for turn in range(3):
            r = rng(77)
            for n in range(17):
                x = turn * 256 + n * 15 + r.uniform(-4, 4)
                t = r.uniform(54, 118)
                a = r.uniform(-0.35, 0.35)
                s.solid(np.array([(x - 11, 128), (x + math.sin(a) * t * 0.5 - 6, 128 - t * 0.55), (x + math.sin(a) * t, 128 - t), (x + math.sin(a) * t * 0.5 + 7, 128 - t * 0.5), (x + 12, 128)], float), pal, light=(-0.8, -0.4), round_=8, brush=1, rough=0, seed=n)
        s.light_rim(hexc("#eafcff"), 0.5, (-0.6, -0.9), 1.3)
        o = Sheet(256, 130)
        for f in ("rgb", "a", "z", "glow"):
            setattr(o, f, getattr(s, f)[:, 256:512].copy())
        o.save(f"props/{kind}_thorns")


def lift():
    s = Sheet(420, 110)
    s.solid(np.array([(14, 16), (406, 16), (396, 52), (330, 66), (90, 66), (24, 52)], float), IRON, round_=16, brush=2, rough=0.1, up=0.7)
    for k in range(9):
        s.solid(circle(40 + k * 42.5, 34, 7), BRASS, round_=5, brush=0, rough=0)
    s.solid(circle(210, 70, 30), BRASS, round_=20, brush=1, rough=0)
    m = fill(s.h, s.w, circle(210, 70, 13))
    s.lay(m, HOT, None, 1.0)
    s.light_rim(IRON[4], 0.6, (-0.3, -1), 2)
    s.save("props/lift", glow=True)
    s = Sheet(360, 80)
    for k in range(6):
        s.solid(np.array([(6 + k * 58, 14 + (k % 2) * 3), (62 + k * 58, 12), (60 + k * 58, 42 + (k % 3) * 4), (10 + k * 58, 44)], float), [hexc(c) for c in ("#1a1216", "#3c2824", "#6e4a36", "#a67a52", "#d8b080")], round_=9, brush=2, rough=0.15, seed=k, up=0.6)
    s.light_rim(hexc("#f0d8a8"), 0.5, (-0.3, -1), 1.6)
    s.save("props/plank")


def bricks():
    """Tiles for the Kiln: 8 across, 4 down, of 96 pixels."""
    n, across, down = 96, 8, 4
    pal = [hexc(c) for c in KINDS["kiln"]["rock"]]
    s = Sheet(n * across, n * down)
    r = rng(12)
    for t in range(across * down):
        x0, y0 = t % across * n, t // across * n
        row = t // across
        s.lay(fill(s.h, s.w, np.array([(x0, y0), (x0 + n, y0), (x0 + n, y0 + n), (x0, y0 + n)], float)), pal[0] * 0.9)
        dark = [0.0, -0.10, -0.22, -0.34][row]
        lay_ = [(0, 0, 48, 32), (48, 0, 48, 32), (-24, 32, 48, 32), (24, 32, 48, 32), (72, 32, 48, 32), (0, 64, 48, 32), (48, 64, 48, 32)]
        for k, (bx, by, bw, bh) in enumerate(lay_):
            seed = (k * 7 + (t % 3) * 31 if bx not in (-24, 72) else 5 + (t % 1))
            a, b = max(0, bx), min(n, bx + bw)
            o = np.array([(x0 + a + (2 if bx >= 0 else 0), y0 + by + 2), (x0 + b - (2 if bx + bw <= n else 0), y0 + by + 2), (x0 + b - (2 if bx + bw <= n else 0), y0 + by + bh - 2), (x0 + a + (2 if bx >= 0 else 0), y0 + by + bh - 2)], float)
            c = Sheet(s.w, s.h)
            s.solid(o, pal, light=(-0.4, -0.9), round_=8, rough=0.25, grain=12, seed=seed, brush=2, up=0.2, tone=dark + 0.05 + ((seed * 37) % 10 - 5) * 0.012)
        if row == 0:
            o = curve([(x0 - 2, y0 - 2), (x0 + 24, y0 + 9), (x0 + 48, y0 + 5), (x0 + 72, y0 + 10), (x0 + n + 2, y0 - 2)], False)
            s.solid(np.concatenate([[(x0, y0)], [(x0 + q, y0 + 9 + 3 * math.sin(q / n * 12.566)) for q in range(0, n + 1, 6)], [(x0 + n, y0)]]).astype(float), [hexc(c) for c in KINDS["kiln"]["moss"]], round_=6, brush=1, rough=0.2, seed=t, tone=0.12)
    s.a[:] = 1
    s.save("ground/bricks")
    for n in range(3):
        c = Sheet(420, 260)
        q = rng(90 + n)
        lines = []
        for k in range(3):
            p = [(210 + q.normal() * 20, 130 + q.normal() * 12)]
            a = k * 2.1 + q.normal() * 0.5
            for z in range(6):
                a += q.normal() * 0.45
                p.append((p[-1][0] + math.cos(a) * 34, p[-1][1] + math.sin(a) * 20))
                if z == 2:
                    b = a + q.choice([-0.9, 0.9])
                    lines.append(stroke([p[-1], (p[-1][0] + math.cos(b) * 30, p[-1][1] + math.sin(b) * 20), (p[-1][0] + math.cos(b) * 62, p[-1][1] + math.sin(b) * 40)], 5, (1, 0.1)))
            lines.append(stroke(p, 9, (1, 0.1)))
        m = fill(c.h, c.w, lines)
        soft = nd.gaussian_filter(m, 11)
        c.rgb[:] = hexc("#ff5a18")
        c.a = np.clip(soft * 1.3, 0, 1) * 0.7
        c.lay(m, ramp(nd.gaussian_filter(m, 2), [hexc("#ff6a1c"), hexc("#ffb04a"), hexc("#fff0b8")]))
        c.save(f"props/crack{n + 1}", normal=False, glow=False)


def arc():
    """The sweep of the needle: a crescent that opens and thins, for a sheet."""
    w, h, frames = 440, 330, 7
    out = Sheet(w * frames, h)
    yy, xx = np.mgrid[0:h, 0:w]
    cx, cy = 74.0, h / 2
    dx, dy = xx - cx, (yy - cy) * 2.05
    d = np.sqrt(dx * dx + dy * dy)
    a = np.arctan2(dy, dx)
    n = noise(h, w, 16, 5, 3, stretch=(5, 1))
    for f in range(frames):
        t = f / (frames - 1)
        first = -2.2 + 2.0 * t ** 1.1
        last = min(1.9, -0.9 + 5.2 * (t * 1.3) ** 0.8)
        inside = smooth(first, first + 0.9, a) * smooth(last, last - 0.3, a)
        rim = 292.0 + 18 * t
        thick = (190 * (1 - t) ** 0.7 + 7) * np.clip(np.cos((a - 0.1) * 0.78), 0, 1) ** 0.9 + 1
        body = smooth(rim, rim - 5, d) * smooth(rim - thick, rim - thick * 0.10, d)
        edge = smooth(rim, rim - 3, d) * smooth(rim - 26, rim - 8, d)
        m = np.clip(inside * np.maximum(body * (0.62 + 0.34 * n), edge), 0, 1) * (1 - 0.6 * t ** 1.5)
        s_ = (slice(None), slice(f * w, (f + 1) * w))
        out.rgb[s_] = ramp(np.clip(body, 0, 1), [hexc("#ffcf8a"), hexc("#fff2d8"), hexc("#ffffff")])
        out.a[s_] = m
    out.save("fx/arc", normal=False)
    lines = ["format = 1", f"cells = [{frames}, 1]", "dots = 175", "pivot = [0.17, 0.5]", "", "[[clip]]", 'name = "cut"', f"frames = {list(range(frames))}", "time = 0.026", "loop = false", ""]
    open(os.path.join(OUT, "fx/arc.sheet"), "w").write("\n".join(lines))


def plain():
    Image.new("RGBA", (8, 8), (255, 255, 255, 255)).save(os.path.join(OUT, "ui/plain.png"))


def shown():
    """What is drawn over the picture."""
    s = Sheet(96, 120)
    s.solid(curve([(48, 8), (72, 44), (80, 76), (48, 112), (16, 76), (24, 44)]), [hexc(c) for c in ("#c8480c", "#ff8a24", "#ffc85a", "#fff4c0")], round_=36, brush=1, rough=0)
    s.lay(fill(s.h, s.w, curve([(48, 50), (62, 78), (48, 102), (34, 78)])), hexc("#fffce8"))
    s.save("ui/flame", normal=False, glow=False)
    s = Sheet(96, 120)
    m = fill(s.h, s.w, curve([(48, 8), (72, 44), (80, 76), (48, 112), (16, 76), (24, 44)]))
    rim = np.clip(nd.gaussian_filter(m, 2.2) - nd.binary_erosion(m > 0.5, iterations=5) * 1.0, 0, 1)
    s.rgb[:] = hexc("#b9a8c8")
    s.a = np.clip(rim * 1.3, 0, 1) * 0.8 + m * 0.22
    s.save("ui/spent", normal=False, glow=False)


ALL = dict(perch=perch, lantern=lantern, jar=jar, ember=ember, gift=gift, gate=gate, thorns=thorns, lift=lift, bricks=bricks, arc=arc, shown=shown)
if __name__ == "__main__":
    for n, f in ALL.items():
        if len(sys.argv) < 2 or n in sys.argv[1:]:
            f()
