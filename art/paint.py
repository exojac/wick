"""Paint pictures from shapes: outlines filled, rounded, lit, brushed and grown.

Colors are given as sRGB from 0 to 1. A `Sheet` is a picture being painted: color, how
solid it is, how high it stands (which becomes its normals) and where it shines.
"""
import math, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "assets")
SS = 3


def rng(seed):
    return np.random.default_rng(seed)


def hexc(s):
    s = s.lstrip("#")
    return np.array([int(s[k:k + 2], 16) / 255 for k in (0, 2, 4)])


def mix(a, b, t):
    return np.asarray(a) * (1 - t) + np.asarray(b) * t


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(h, w, size, seed, octaves=4, wrap=False, gain=0.5, stretch=(1, 1)):
    """Soft noise around 0, about -1 to 1."""
    r = rng(seed)
    out = np.zeros((h, w))
    amp, total = 1.0, 0.0
    for o in range(octaves):
        cy = max(2, int(round(h / (size * stretch[1]) * 2 ** o)))
        cx = max(2, int(round(w / (size * stretch[0]) * 2 ** o)))
        if cy > h or cx > w:
            break
        g = r.standard_normal((cy, cx))
        yy = np.arange(h) / h * cy
        xx = np.arange(w) / w * cx
        g2 = nd.map_coordinates(g, np.meshgrid(yy, xx, indexing="ij"), order=3, mode="grid-wrap" if wrap else "reflect")
        out += g2 * amp
        total += amp * amp
        amp *= gain
    return out / math.sqrt(max(total, 1e-9)) * 0.62


def curve(points, closed=True, steps=10):
    """A smooth line through points."""
    p = np.asarray(points, float)
    n = len(p)
    out = []
    rng_ = range(n if closed else n - 1)
    for k in rng_:
        if closed:
            p0, p1, p2, p3 = p[k - 1], p[k], p[(k + 1) % n], p[(k + 2) % n]
        else:
            p0, p1, p2, p3 = p[max(0, k - 1)], p[k], p[k + 1], p[min(n - 1, k + 2)]
        for s in range(steps):
            t = s / steps
            out.append(0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    if not closed:
        out.append(p[-1])
    return np.array(out)


def fill(h, w, outlines):
    """How much of each pixel the outlines cover."""
    if isinstance(outlines, np.ndarray) and outlines.ndim == 2:
        outlines = [outlines]
    im = Image.new("L", (w * SS, h * SS), 0)
    d = ImageDraw.Draw(im)
    for o in outlines:
        if len(o) > 2:
            d.polygon([(float(x) * SS, float(y) * SS) for x, y in o], fill=255)
    a = np.asarray(im, np.float32) / 255
    return a.reshape(h, SS, w, SS).mean((1, 3))


def stroke(points, width, taper=(1.0, 0.0), steps=10):
    """An outline round a line whose width goes from one share to another."""
    line = curve(points, False, steps) if len(points) > 2 else np.asarray(points, float)
    d = np.gradient(line, axis=0)
    n = np.stack([-d[:, 1], d[:, 0]], 1)
    n /= np.maximum(1e-6, np.linalg.norm(n, axis=1))[:, None]
    t = np.linspace(0, 1, len(line))
    if callable(taper):
        s = np.array([taper(v) for v in t])
    else:
        s = taper[0] + (taper[1] - taper[0]) * t
    half = (width * 0.5 * s)[:, None]
    return np.concatenate([line + n * half, (line - n * half)[::-1]])


def ramp(t, colors):
    """A color for each number from 0 to 1, through the colors given dark to light."""
    c = np.asarray(colors)
    x = np.clip(t, 0, 1) * (len(c) - 1)
    k = np.clip(x.astype(int), 0, len(c) - 2)
    f = (x - k)[..., None]
    return c[k] * (1 - f) + c[k + 1] * f


def kuwahara(rgb, r):
    """Gather colors into dabs, as a brush does."""
    if r < 1:
        return rgb
    lum = rgb[..., 0] * 0.3 + rgb[..., 1] * 0.59 + rgb[..., 2] * 0.11
    size = r + 1
    best = None
    var_best = None
    for oy in (-1, 1):
        for ox in (-1, 1):
            org = (oy * r // 2, ox * r // 2)
            m = nd.uniform_filter(lum, size, origin=(org[0] // 1, org[1] // 1), mode="nearest")
            m2 = nd.uniform_filter(lum * lum, size, origin=org, mode="nearest")
            v = m2 - m * m
            c = np.stack([nd.uniform_filter(rgb[..., k], size, origin=org, mode="nearest") for k in range(3)], -1)
            if best is None:
                best, var_best = c, v
            else:
                pick = v < var_best
                best = np.where(pick[..., None], c, best)
                var_best = np.where(pick, v, var_best)
    return best


class Sheet:
    def __init__(self, w, h):
        self.w, self.h = int(w), int(h)
        self.rgb = np.zeros((self.h, self.w, 3))
        self.a = np.zeros((self.h, self.w))
        self.z = np.zeros((self.h, self.w))
        self.glow = np.zeros((self.h, self.w))

    def lay(self, mask, rgb, z=None, glow=None, raise_=True):
        m = np.clip(mask, 0, 1)
        rgb = np.broadcast_to(np.asarray(rgb, float), self.rgb.shape)
        out = m + self.a * (1 - m)
        k = np.where(out > 1e-5, m / np.maximum(out, 1e-5), 0)[..., None]
        self.rgb = self.rgb * (1 - k) + rgb * k
        self.a = out
        if z is not None:
            self.z = self.z * (1 - m) + (z + (self.z * 0.25 if raise_ else 0)) * m
        self.glow = self.glow * (1 - m) + (0 if glow is None else glow) * m
        return self

    def solid(self, outline, colors, light=(-0.5, -0.8), round_=18, rough=0.25, grain=14, seed=1, brush=3,
              glow=None, up=0.35, lift=1.0, soft=0.0, tone=0.0, ragged=0.0):
        """A shape with volume: rounded at its edges, lit from one side, brushed."""
        mask = outline if isinstance(outline, np.ndarray) and outline.shape == (self.h, self.w) else fill(self.h, self.w, outline)
        if ragged:
            n = noise(self.h, self.w, 9, seed + 90, 3)
            d = nd.distance_transform_edt(mask > 0.5) - nd.distance_transform_edt(mask <= 0.5)
            mask = smooth(-0.8, 0.8, d + n * ragged)
        if soft:
            mask = nd.gaussian_filter(mask, soft)
        ys, xs = np.where(mask > 0.02)
        if len(ys) == 0:
            return mask
        pad = int(round_ + 8)
        y0, y1 = max(0, ys.min() - pad), min(self.h, ys.max() + pad)
        x0, x1 = max(0, xs.min() - pad), min(self.w, xs.max() + pad)
        m = mask[y0:y1, x0:x1]
        d = nd.distance_transform_edt(np.pad(m, 1) > 0.5)[1:-1, 1:-1]
        t = np.clip(d / round_, 0, 1)
        z = np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1)) * round_ * lift
        n = noise(m.shape[0], m.shape[1], grain, seed, 4)
        z = z + n * rough * grain * 0.35
        z = nd.gaussian_filter(z, 1.2)
        gy, gx = np.gradient(z)
        ln = np.sqrt(gx * gx + gy * gy + 1)
        lx, ly = light
        lz = 0.55
        ll = math.sqrt(lx * lx + ly * ly + lz * lz)
        lam = (-gx * lx - gy * ly + lz) / ln / ll
        hgt = 1 - (np.arange(y0, y1) - ys.min()) / max(1, ys.max() - ys.min())
        v = 0.42 + (lam - 0.55) * 0.85 + (hgt[:, None] - 0.5) * up + n * 0.10 + tone
        rgb = ramp(v, colors)
        rgb = kuwahara(rgb, brush)
        full = np.zeros_like(self.rgb)
        full[y0:y1, x0:x1] = rgb
        zz = np.zeros_like(self.z)
        zz[y0:y1, x0:x1] = z
        self.lay(mask, full, zz, glow)
        return mask

    def light_rim(self, color, amount=0.6, way=(-0.4, -1.0), width=2.0):
        """A bright line where edges face a light."""
        a = nd.gaussian_filter(self.a, width)
        gy, gx = np.gradient(a)
        k = np.clip((gx * -way[0] + gy * -way[1]) * width * 2.2, 0, 1)
        inside = self.a * k * amount
        self.rgb = self.rgb * (1 - inside[..., None]) + np.asarray(color) * inside[..., None]
        return self

    def tint(self, color, amount, where=None):
        k = amount if where is None else amount * where
        k = np.broadcast_to(k, self.a.shape)[..., None]
        self.rgb = self.rgb * (1 - k) + np.asarray(color) * k
        return self

    def times(self, k):
        self.rgb = np.clip(self.rgb * (k if np.ndim(k) < 2 else k[..., None]), 0, 1)
        return self

    def put(self, other, x, y, flip=False):
        o = other
        rgb, a, z, g = o.rgb, o.a, o.z, o.glow
        if flip:
            rgb, a, z, g = rgb[:, ::-1], a[:, ::-1], z[:, ::-1], g[:, ::-1]
        x, y = int(round(x)), int(round(y))
        x0, y0 = max(0, x), max(0, y)
        x1, y1 = min(self.w, x + o.w), min(self.h, y + o.h)
        if x1 <= x0 or y1 <= y0:
            return self
        s = (slice(y0 - y, y1 - y), slice(x0 - x, x1 - x))
        d = (slice(y0, y1), slice(x0, x1))
        m = a[s]
        out = m + self.a[d] * (1 - m)
        k = np.where(out > 1e-5, m / np.maximum(out, 1e-5), 0)[..., None]
        self.rgb[d] = self.rgb[d] * (1 - k) + rgb[s] * k
        self.a[d] = out
        self.z[d] = self.z[d] * (1 - m) + z[s] * m
        self.glow[d] = self.glow[d] * (1 - m) + g[s] * m
        return self

    def turned(self, degrees, scale=1.0):
        """The picture turned about its middle and scaled."""
        a = math.radians(degrees)
        c, s = math.cos(a), math.sin(a)
        w = int(math.ceil((abs(self.w * c) + abs(self.h * s)) * scale)) + 2
        h = int(math.ceil((abs(self.w * s) + abs(self.h * c)) * scale)) + 2
        out = Sheet(w, h)
        yy, xx = np.mgrid[0:h, 0:w]
        dx, dy = (xx - w / 2) / scale, (yy - h / 2) / scale
        sx = dx * c - dy * s + self.w / 2
        sy = dx * s + dy * c + self.h / 2
        pre = np.concatenate([self.rgb * self.a[..., None], self.a[..., None], (self.z * self.a)[..., None], (self.glow * self.a)[..., None]], -1)
        if scale < 0.75:
            pre = nd.gaussian_filter(pre, (0.4 / scale, 0.4 / scale, 0))
        res = np.stack([nd.map_coordinates(pre[..., k], [sy, sx], order=1, mode="constant") for k in range(6)], -1)
        al = np.maximum(res[..., 3], 1e-5)
        out.a = res[..., 3]
        out.rgb = np.clip(res[..., :3] / al[..., None], 0, 1)
        out.z = res[..., 4] / al * scale
        out.glow = res[..., 5] / al
        return out

    def cropped(self, pad=4):
        ys, xs = np.where(self.a > 0.01)
        y0, y1 = max(0, ys.min() - pad), min(self.h, ys.max() + pad + 1)
        x0, x1 = max(0, xs.min() - pad), min(self.w, xs.max() + pad + 1)
        out = Sheet(x1 - x0, y1 - y0)
        out.rgb, out.a = self.rgb[y0:y1, x0:x1].copy(), self.a[y0:y1, x0:x1].copy()
        out.z, out.glow = self.z[y0:y1, x0:x1].copy(), self.glow[y0:y1, x0:x1].copy()
        return out

    def normals(self, strength=1.0):
        z = nd.gaussian_filter(self.z, 0.8)
        gy, gx = np.gradient(z)
        nx, ny = -gx * strength, gy * strength
        ln = np.sqrt(nx * nx + ny * ny + 1)
        return np.stack([nx / ln, ny / ln, 1 / ln], -1) * 0.5 + 0.5

    def save(self, name, normal=True, glow=None, strength=1.0):
        path = os.path.join(OUT, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        rgb = spread(self.rgb, self.a)
        save_rgba(path + ".png", rgb, self.a)
        if normal:
            save_rgba(path + "_normal.png", self.normals(strength), np.ones_like(self.a))
        if glow if glow is not None else self.glow.max() > 0.02:
            g = np.clip(self.glow, 0, 1)
            save_rgba(path + "_glow.png", np.stack([g] * 3, -1), np.ones_like(self.a))
        return self


def spread(rgb, a):
    """Carry colors out past the edges, so nothing dark shows where alpha is low."""
    near = a > 0.5
    if not near.any():
        near = a > a.max() * 0.5
    k = nd.distance_transform_edt(~near, return_distances=False, return_indices=True)
    far = rgb[k[0], k[1]]
    t = np.clip(a * 2, 0, 1)[..., None]
    return rgb * t + far * (1 - t)


def save_rgba(path, rgb, a):
    out = np.concatenate([np.clip(rgb, 0, 1), np.clip(a, 0, 1)[..., None]], -1)
    Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA").save(path, compress_level=6)


def strokes(sheet, outlines, colors, height=5.0):
    """Many small flat shapes, laid one over another."""
    for o, col in zip(outlines, colors):
        x0, x1 = int(max(0, o[:, 0].min() - 2)), int(min(sheet.w, o[:, 0].max() + 3))
        y0, y1 = int(max(0, o[:, 1].min() - 2)), int(min(sheet.h, o[:, 1].max() + 3))
        if x1 <= x0 or y1 <= y0:
            continue
        m = fill(y1 - y0, x1 - x0, o - [x0, y0])
        sub = (slice(y0, y1), slice(x0, x1))
        a = sheet.a[sub]
        out = m + a * (1 - m)
        k = np.where(out > 1e-5, m / np.maximum(out, 1e-5), 0)[..., None]
        sheet.rgb[sub] = sheet.rgb[sub] * (1 - k) + np.asarray(col) * k
        sheet.a[sub] = out
        sheet.z[sub] = sheet.z[sub] * (1 - m) + m * height
        sheet.glow[sub] = sheet.glow[sub] * (1 - m)
    return sheet


def contact(names, path, back="#24303c", cols=4, cell=420):
    """See pictures together."""
    rows = math.ceil(len(names) / cols)
    im = Image.new("RGB", (cols * cell, rows * cell), back)
    for k, n in enumerate(names):
        p = Image.open(os.path.join(OUT, n + ".png")).convert("RGBA")
        p.thumbnail((cell - 12, cell - 12))
        im.paste(p, (k % cols * cell + 6, k // cols * cell + 6), p)
    im.save(path, quality=90)
