impl rng(seed) -> any {
    return np.random.default_rng(seed);
}

impl hexc(s) -> any {
    s = s.lstrip("#");
    return np.array([`int(s[k:k + 2], 16) / 255 for k in (0, 2, 4)]);
}

impl mix(a, b, t) -> any {
    return np.asarray(a) * (1 - t) + np.asarray(b) * t;
}

impl smooth(a, b, x) -> any {
    t = np.clip((x - a) / (b - a), 0, 1);
    return t * t * (3 - 2 * t);
}

impl noise(
    h, w, size, seed, octaves := 4, wrap := False, gain := 0.5, stretch := (1, 1)
) -> any {
    r = rng(seed);
    out = np.zeros((h, w));
    (amp, total) = (1.0, 0.0);
    for o in range(octaves) {
        cy = max(2, `int(round(h / (size * stretch[1]) * 2 ** o)));
        cx = max(2, `int(round(w / (size * stretch[0]) * 2 ** o)));
        if cy > h or cx > w {
            break;
        }
        g = r.standard_normal((cy, cx));
        yy = np.arange(h) / h * cy;
        xx = np.arange(w) / w * cx;
        g2 = nd.map_coordinates(
            g,
            np.meshgrid(yy, xx, indexing="ij"),
            order=3,
            mode="grid-wrap" if wrap else "reflect",
        );
        out += g2 * amp;
        total += amp * amp;
        amp *= gain;
    }
    return out / math.sqrt(max(total, 1e-09)) * 0.62;
}

impl curve(points, closed := True, steps := 10) -> any {
    p = np.asarray(points, `float);
    n = len(p);
    out: any = [];
    rng_ = range(n if closed else n - 1);
    for k in rng_ {
        if closed {
            (p0, p1, p2, p3) = (p[k - 1], p[k], p[(k + 1) % n], p[(k + 2) % n]);
        } else {
            (p0, p1, p2, p3) = (p[max(0, k - 1)], p[k], p[k + 1], p[min(n - 1, k + 2)]);
        }
        for s in range(steps) {
            t = s / steps;
            out.append(
                0.5
                    * (
                        2 * p1
                        + (p2 - p0) * t
                        + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                        + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3
                    ),
            );
        }
    }
    if not closed {
        out.append(p[-1]);
    }
    return np.array(out);
}

impl fill(h, w, outlines) -> any {
    if isinstance(outlines, np.ndarray) and outlines.ndim == 2 {
        outlines = [outlines];
    }
    im = Image.new("L", (w * SS, h * SS), 0);
    d = ImageDraw.Draw(im);
    for o in outlines {
        if len(o) > 2 {
            d.polygon([(`float(x) * SS, `float(y) * SS) for (x, y) in o], fill=255);
        }
    }
    a = np.asarray(im, np.float32) / 255;
    return a.reshape(h, SS, w, SS).mean((1, 3));
}

impl stroke(points, width, taper := (1.0, 0.0), steps := 10) -> any {
    line = curve(points, False, steps)
        if len(points) > 2
        else np.asarray(points, `float);
    d = np.gradient(line, axis=0);
    n = np.stack([-d[:, 1], d[:, 0]], 1);
    n /= np.maximum(1e-06, np.linalg.norm(n, axis=1))[:, None];
    t = np.linspace(0, 1, len(line));
    if callable(taper) {
        s = np.array([taper(v) for v in t]);
    } else {
        s = taper[0] + (taper[1] - taper[0]) * t;
    }
    half = (width * 0.5 * s)[:, None];
    return np.concatenate([line + n * half, (line - n * half)[::-1]]);
}

impl ramp(t, colors) -> any {
    c = np.asarray(colors);
    x = np.clip(t, 0, 1) * (len(c) - 1);
    k = np.clip(x.astype(`int), 0, len(c) - 2);
    f = (x - k)[..., None];
    return c[k] * (1 - f) + c[k + 1] * f;
}

impl kuwahara(rgb, r) -> any {
    best: any;
    var_best: any;
    if r < 1 {
        return rgb;
    }
    lum = rgb[..., 0] * 0.3 + rgb[..., 1] * 0.59 + rgb[..., 2] * 0.11;
    size = r + 1;
    best = None;
    var_best = None;
    for oy in (-1, 1) {
        for ox in (-1, 1) {
            org = (oy * r // 2, ox * r // 2);
            m = nd.uniform_filter(
                lum, size, origin=(org[0] // 1, org[1] // 1), mode="nearest"
            );
            m2 = nd.uniform_filter(lum * lum, size, origin=org, mode="nearest");
            v = m2 - m * m;
            c = np.stack(
                [
                    nd.uniform_filter(rgb[..., k], size, origin=org, mode="nearest")
                    for k in range(3)
                ],
                -1,
            );
            if best is None {
                (best, var_best) = (c, v);
            } else {
                pick = v < var_best;
                best = np.where(pick[..., None], c, best);
                var_best = np.where(pick, v, var_best);
            }
        }
    }
    return best;
}

impl Sheet.init(w: float, h: float) {
    self.w = int(w);
    self.h = int(h);
    self.rgb = np.zeros((self.h, self.w, 3));
    self.a = np.zeros((self.h, self.w));
    self.z = np.zeros((self.h, self.w));
    self.glow = np.zeros((self.h, self.w));
}

impl Sheet.lay(mask, rgb, z := None, glow := None, raise_ := True) -> any {
    m = np.clip(mask, 0, 1);
    rgb = np.broadcast_to(np.asarray(rgb, `float), self.rgb.shape);
    out = m + self.a * (1 - m);
    k = np.where(out > 1e-05, m / np.maximum(out, 1e-05), 0)[..., None];
    self.rgb = self.rgb * (1 - k) + rgb * k;
    self.a = out;
    if z is not None {
        self.z = self.z * (1 - m) + (z + (self.z * 0.25 if raise_ else 0)) * m;
    }
    self.glow = self.glow * (1 - m) + (0 if glow is None else glow) * m;
    return self;
}

impl Sheet.solid(
    outline,
    colors,
    light := (-0.5, -0.8),
    round_ := 18,
    rough := 0.25,
    grain := 14,
    seed := 1,
    brush := 3,
    glow := None,
    up := 0.35,
    lift := 1.0,
    soft := 0.0,
    tone := 0.0,
    ragged := 0.0,
    stuff := "stone",
    path := None,
) -> any {
    fibre: any;
    whole = isinstance(outline, np.ndarray) and outline.shape == (self.h, self.w);
    if not whole and not isinstance(outline, `list) {
        pad = `int(round_ + 14 + ragged);
        (low, high) = (
            np.floor(outline.min(0)).astype(`int) - pad,
            np.ceil(outline.max(0)).astype(`int) + pad,
        );
        (x0, y0) = (max(0, low[0]), max(0, low[1]));
        (x1, y1) = (min(self.w, high[0]), min(self.h, high[1]));
        if x1 <= x0 or y1 <= y0 {
            return np.zeros((self.h, self.w));
        }
        if (x1 - x0) * (y1 - y0) < 0.5 * self.w * self.h {
            part = Sheet(1, 1);
            (part.w, part.h) = (x1 - x0, y1 - y0);
            spot = (slice(y0, y1), slice(x0, x1));
            for lane in ("rgb", "a", "z", "glow") {
                setattr(part, lane, getattr(self, lane)[spot].copy());
            }
            moved = outline - [x0, y0];
            line = None if path is None else np.asarray(path, `float) - [x0, y0];
            covered = part.solid(
                moved,
                colors,
                light,
                round_,
                rough,
                grain,
                seed,
                brush,
                glow,
                up,
                lift,
                soft,
                tone,
                ragged,
                stuff,
                line,
            );
            for lane in ("rgb", "a", "z", "glow") {
                getattr(self, lane)[spot] = getattr(part, lane);
            }
            mask = np.zeros((self.h, self.w));
            mask[spot] = covered;
            return mask;
        }
    }
    mask = outline if whole else fill(self.h, self.w, outline);
    if ragged {
        n = noise(self.h, self.w, 9, seed + 90, 3);
        d = nd.distance_transform_edt(mask > 0.5)
            - nd.distance_transform_edt(mask <= 0.5);
        mask = smooth(-0.8, 0.8, d + n * ragged);
    }
    if soft {
        mask = nd.gaussian_filter(mask, soft);
    }
    (ys, xs) = np.where(mask > 0.02);
    if len(ys) == 0 {
        return mask;
    }
    pad = `int(round_ + 8);
    (y0, y1) = (max(0, ys.min() - pad), min(self.h, ys.max() + pad));
    (x0, x1) = (max(0, xs.min() - pad), min(self.w, xs.max() + pad));
    m = mask[y0:y1, x0:x1];
    d = nd.distance_transform_edt(np.pad(m, 1) > 0.5)[1:-1, 1:-1];
    t = np.clip(d / round_, 0, 1);
    z = np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1)) * round_ * lift;
    (hh, ww) = m.shape;
    pull = {"bark": (0.22, 5.0), "cloth": (0.3, 6.0), "wing": (3.0, 0.5)}.get(
        stuff, (1, 1)
    );
    n = noise(hh, ww, grain, seed, 4, stretch=pull);
    fibre = None;
    if path is not None {
        import from scipy.spatial { cKDTree }
        line = np.asarray(path, `float);
        long = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(line, axis=0).T))]);
        (py, px) = np.where(m > 0.01);
        (_, k) = cKDTree(line).query(np.stack([px + x0, py + y0], -1));
        k0 = np.clip(k - 1, 0, len(line) - 1);
        k1 = np.clip(k + 1, 0, len(line) - 1);
        way = line[k1] - line[k0];
        way = way / np.maximum(1e-06, np.hypot(way[:, 0], way[:, 1]))[:, None];
        off = np.stack([px + x0, py + y0], -1) - line[k];
        across = off[:, 0] * -way[:, 1] + off[:, 1] * way[:, 0];
        along = long[k] + off[:, 0] * way[:, 0] + off[:, 1] * way[:, 1];
        (tw, th) = (512, 1024);
        broad = noise(th, tw, 40, seed + 51, 4, stretch=(0.22, 5.0));
        thin = noise(th, tw, 14, seed + 52, 3, stretch=(0.3, 5.0));
        (u, w_) = ((across + tw / 2).astype(`int) % tw, along.astype(`int) % th);
        n = np.zeros((hh, ww));
        fibre = np.zeros((hh, ww));
        n[py, px] = broad[w_, u];
        fibre[py, px] = thin[w_, u];
    }
    if stuff != "stone" {
        z = nd.gaussian_filter(
            z, max(1.2, round_ * (0.16 if stuff == "bark" else 0.3))
        );
    }
    z = z + n * rough * grain * (0.35 if stuff in ("stone", "bark") else 0.12);
    z = nd.gaussian_filter(z, 1.2);
    (gy, gx) = np.gradient(z);
    ln = np.sqrt(gx * gx + gy * gy + 1);
    (lx, ly) = light;
    lz = 0.55;
    ll = math.sqrt(lx * lx + ly * ly + lz * lz);
    lam = (-gx * lx - gy * ly + lz) / ln / ll;
    hgt = 1 - (np.arange(y0, y1) - ys.min()) / max(1, ys.max() - ys.min());
    rise = (hgt[:, None] - 0.5) * up;
    if stuff == "metal" {
        fine = noise(hh, ww, max(6, grain * 0.4), seed + 31, 3);
        `edge: any = np.exp(-((lam - 0.2) / 0.1) ** 2) * 0.16;
        v = 0.3
            + (lam - 0.5) * 0.8
            + rise * 0.7
            + n * 0.07
            + fine * 0.035
            + tone
            + `edge;
        v = v + np.clip((lam - 0.9) / 0.1, 0, 1) ** 2 * 0.55;
        rgb = ramp(v, colors);
    } elif stuff == "shell" {
        v = 0.34
            + (lam - 0.55) * 0.75
            + rise
            + n * 0.05
            + tone
            + np.clip((lam - 0.93) / 0.07, 0, 1) ** 2 * 0.32;
        rgb = ramp(v, colors);
    } elif stuff == "flesh" {
        wrap = lam * 0.62 + 0.36;
        v = 0.42 + (wrap - 0.62) * 0.95 + rise + n * 0.06 + tone;
        rgb = ramp(nd.gaussian_filter(v, 1.6), colors);
        term = np.exp(-((lam - 0.42) / 0.16) ** 2)[..., None];
        rgb = np.clip(rgb * (1 + term * np.array([0.16, 0.02, -0.04])), 0, 1);
    } elif stuff == "cloth" {
        v = 0.4 + (lam - 0.55) * 0.8 + rise + n * 0.17 + tone;
        rgb = kuwahara(ramp(v, colors), 1);
    } elif stuff == "bark" {
        fine = fibre
            if fibre is not None
            else noise(hh, ww, max(6, grain * 0.3), seed + 33, 3, stretch=(0.3, 4.0));
        v = 0.4 + (lam - 0.55) * 0.8 + rise + n * 0.2 + fine * 0.12 + tone;
        rgb = kuwahara(ramp(v, colors), max(1, brush - 2));
    } elif stuff == "wing" {
        far_ = np.clip(d / max(1.0, d.max()), 0, 1);
        v = 0.62 - far_ * 0.42 + n * 0.1 + rise * 0.5 + tone;
        rgb = ramp(nd.gaussian_filter(v, 1.2), colors);
    } elif stuff == "moss" {
        v = 0.33 + (lam - 0.55) * 0.62 + rise * 0.8 + n * 0.1 + tone;
        rgb = kuwahara(ramp(v, colors), 2);
    } else {
        v = 0.42 + (lam - 0.55) * 0.85 + rise + n * 0.1 + tone;
        rgb = kuwahara(ramp(v, colors), brush);
    }
    full = np.zeros_like(self.rgb);
    full[y0:y1, x0:x1] = rgb;
    zz = np.zeros_like(self.z);
    zz[y0:y1, x0:x1] = z;
    self.lay(mask, full, zz, glow);
    if stuff == "moss" {
        self.leaves(m, y0, x0, v, colors, seed);
    }
    return mask;
}

impl Sheet.leaves(m, y0, x0, v, colors, seed) -> any {
    r = rng(seed + 700);
    (hh, ww) = m.shape;
    count = `int(m.sum() / 46);
    spots = sorted(
        [
            (
                r.uniform(0, hh - 1),
                r.uniform(0, ww - 1),
                r.normal(),
                r.random(),
                r.random(),
            )
            for _ in range(`int(count * hh * ww / max(1.0, m.sum())))
        ],
        key=(lambda (q) -> any { -q[0] }) as Callable,
    );
    (outs, cols) = ([], []);
    for (y, x, a, size, lit) in spots {
        if m[`int(y), `int(x)] < 0.6 {
            continue;
        }
        t = 6.0 + 7.0 * size;
        q = a * 0.6;
        (dx, dy) = (math.sin(q) * t, math.cos(q) * t * 0.8);
        outs.append(
            stroke(
                [
                    (x0 + x - dx * 0.5, y0 + y - dy * 0.5),
                    (x0 + x + math.cos(q) * 1.4, y0 + y),
                    (x0 + x + dx * 0.5, y0 + y + dy * 0.5),
                ],
                4.2 + 3.2 * size,
                (
                    lambda (k) -> any {
                        math.sin(math.pi * min(1, 0.18 + 0.82 * k)) ** 0.8
                    }
                ) as Callable,
                5,
            ),
        );
        cols.append(
            ramp(np.array([v[`int(y), `int(x)] + 0.05 + 0.26 * (lit - 0.4)]), colors)[0]
        );
    }
    strokes(self, outs, cols, 7);
}

impl Sheet.light_rim(color, amount := 0.6, way := (-0.4, -1.0), width := 2.0) -> any {
    a = nd.gaussian_filter(self.a, width);
    (gy, gx) = np.gradient(a);
    k = np.clip((gx * -way[0] + gy * -way[1]) * width * 2.2, 0, 1);
    inside = self.a * k * amount;
    self.rgb = self.rgb * (1 - inside[..., None])
        + np.asarray(color) * inside[..., None];
    return self;
}

impl Sheet.tint(color, amount, where := None) -> any {
    k = amount if where is None else amount * where;
    k = np.broadcast_to(k, self.a.shape)[..., None];
    self.rgb = self.rgb * (1 - k) + np.asarray(color) * k;
    return self;
}

impl Sheet.times(k) -> any {
    self.rgb = np.clip(self.rgb * (k if np.ndim(k) < 2 else k[..., None]), 0, 1);
    return self;
}

impl Sheet.put(other, x, y, flip := False) -> any {
    o = other;
    (rgb, a, z, g) = (o.rgb, o.a, o.z, o.glow);
    if flip {
        (rgb, a, z, g) = (rgb[:, ::-1], a[:, ::-1], z[:, ::-1], g[:, ::-1]);
    }
    (x, y) = (`int(round(x)), `int(round(y)));
    (x0, y0) = (max(0, x), max(0, y));
    (x1, y1) = (min(self.w, x + o.w), min(self.h, y + o.h));
    if x1 <= x0 or y1 <= y0 {
        return self;
    }
    s = (slice(y0 - y, y1 - y), slice(x0 - x, x1 - x));
    d = (slice(y0, y1), slice(x0, x1));
    m = a[s];
    out = m + self.a[d] * (1 - m);
    k = np.where(out > 1e-05, m / np.maximum(out, 1e-05), 0)[..., None];
    self.rgb[d] = self.rgb[d] * (1 - k) + rgb[s] * k;
    self.a[d] = out;
    self.z[d] = self.z[d] * (1 - m) + z[s] * m;
    self.glow[d] = self.glow[d] * (1 - m) + g[s] * m;
    return self;
}

impl Sheet.turned(degrees, scale := 1.0) -> any {
    a = math.radians(degrees);
    (c, s) = (math.cos(a), math.sin(a));
    w = `int(math.ceil((abs(self.w * c) + abs(self.h * s)) * scale)) + 2;
    h = `int(math.ceil((abs(self.w * s) + abs(self.h * c)) * scale)) + 2;
    out = Sheet(w, h);
    (yy, xx) = np.mgrid[0:h, 0:w];
    (dx, dy) = ((xx - w / 2) / scale, (yy - h / 2) / scale);
    sx = dx * c - dy * s + self.w / 2;
    sy = dx * s + dy * c + self.h / 2;
    pre = np.concatenate(
        [
            self.rgb * self.a[..., None],
            self.a[..., None],
            (self.z * self.a)[..., None],
            (self.glow * self.a)[..., None],
        ],
        -1,
    );
    if scale < 0.75 {
        pre = nd.gaussian_filter(pre, (0.4 / scale, 0.4 / scale, 0));
    }
    res = np.stack(
        [
            nd.map_coordinates(pre[..., k], [sy, sx], order=1, mode="constant")
            for k in range(6)
        ],
        -1,
    );
    al = np.maximum(res[..., 3], 1e-05);
    out.a = res[..., 3];
    out.rgb = np.clip(res[..., :3] / al[..., None], 0, 1);
    out.z = res[..., 4] / al * scale;
    out.glow = res[..., 5] / al;
    return out;
}

impl Sheet.cropped(pad := 4) -> any {
    (ys, xs) = np.where(self.a > 0.01);
    (y0, y1) = (max(0, ys.min() - pad), min(self.h, ys.max() + pad + 1));
    (x0, x1) = (max(0, xs.min() - pad), min(self.w, xs.max() + pad + 1));
    out = Sheet(x1 - x0, y1 - y0);
    (out.rgb, out.a) = (self.rgb[y0:y1, x0:x1].copy(), self.a[y0:y1, x0:x1].copy());
    (out.z, out.glow) = (self.z[y0:y1, x0:x1].copy(), self.glow[y0:y1, x0:x1].copy());
    return out;
}

impl Sheet.ink(width := 4.5, color := "#0d0812", seed := 5) -> any {
    n = noise(self.h, self.w, 38, seed, 3);
    d = nd.distance_transform_edt(self.a <= 0.5);
    gy = np.gradient(nd.gaussian_filter(self.a, 3))[0];
    heavy = np.clip(-gy * 9, -0.25, 0.45);
    line = smooth(0.7, -0.7, d - width * np.clip(0.8 + 0.55 * n + heavy, 0.35, 1.5));
    soft = np.maximum(line, 0);
    keep = self.a[..., None];
    out = self.a + soft * (1 - self.a);
    k = np.where(out > 1e-05, self.a / np.maximum(out, 1e-05), 0)[..., None];
    self.rgb = self.rgb * k + hexc(color) * (1 - k);
    self.a = out;
    return self;
}

impl Sheet.shaded(
    color, amount := 0.7, way := (-9, -11), soft := 2.0, where := None
) -> any {
    inside = (self.a > 0.5) if where is None else (where > 0.5);
    far = nd.shift(inside.astype(`float), (way[1], way[0]), order=0);
    k = nd.gaussian_filter(np.clip(inside - far, 0, 1), soft) * inside * amount;
    self.rgb = self.rgb * (1 - k[..., None]) + self.rgb * hexc(color) * k[..., None];
    return self;
}

impl Sheet.normals(strength := 1.0) -> any {
    z = nd.gaussian_filter(self.z, 0.8);
    (gy, gx) = np.gradient(z);
    (nx, ny) = (-gx * strength, gy * strength);
    ln = np.sqrt(nx * nx + ny * ny + 1);
    return np.stack([nx / ln, ny / ln, 1 / ln], -1) * 0.5 + 0.5;
}

impl Sheet.save(name, normal := True, glow := None, strength := 1.0) -> any {
    path = os.path.join(OUT, name);
    os.makedirs(os.path.dirname(path), exist_ok=True);
    if name.split("/")[0] in ("hero", "foes", "boss")
        and name.split("/")[1]
            not in (
                "flame",
                "blink",
                "set",
                "hurt",
                "wide",
                "calm",
                "cinder_eyes",
                "chime_tail",
            )
    {
        self.ink(5.0);
    }
    rgb = spread(self.rgb, self.a);
    save_rgba(path + ".png", rgb, self.a);
    if normal {
        save_rgba(path + "_normal.png", self.normals(strength), np.ones_like(self.a));
    }
    if glow if glow is not None else (self.glow.max() > 0.02) {
        g = np.clip(self.glow, 0, 1);
        save_rgba(path + "_glow.png", np.stack([g] * 3, -1), np.ones_like(self.a));
    }
    return self;
}

impl spread(rgb, a) -> any {
    near = a > 0.5;
    if not near.any() {
        near = a > a.max() * 0.5;
    }
    k = nd.distance_transform_edt(~near, return_distances=False, return_indices=True);
    far = rgb[k[0], k[1]];
    t = np.clip(a * 2, 0, 1)[..., None];
    return rgb * t + far * (1 - t);
}

impl save_rgba(path, rgb, a) -> any {
    out = np.concatenate([np.clip(rgb, 0, 1), np.clip(a, 0, 1)[..., None]], -1);
    Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA").save(
        path, compress_level=6
    );
}

impl strokes(sheet, outlines, colors, height := 5.0) -> any {
    for (o, col) in zip(outlines, colors) {
        (x0, x1) = (
            `int(max(0, o[:, 0].min() - 2)),
            `int(min(sheet.w, o[:, 0].max() + 3)),
        );
        (y0, y1) = (
            `int(max(0, o[:, 1].min() - 2)),
            `int(min(sheet.h, o[:, 1].max() + 3)),
        );
        if x1 <= x0 or y1 <= y0 {
            continue;
        }
        m = fill(y1 - y0, x1 - x0, o - [x0, y0]);
        sub = (slice(y0, y1), slice(x0, x1));
        a = sheet.a[sub];
        out = m + a * (1 - m);
        k = np.where(out > 1e-05, m / np.maximum(out, 1e-05), 0)[..., None];
        sheet.rgb[sub] = sheet.rgb[sub] * (1 - k) + np.asarray(col) * k;
        sheet.a[sub] = out;
        sheet.z[sub] = sheet.z[sub] * (1 - m) + m * height;
        sheet.glow[sub] = sheet.glow[sub] * (1 - m);
    }
    return sheet;
}

impl contact(names, path, back := "#24303c", cols := 4, cell := 420) -> any {
    rows = math.ceil(len(names) / cols);
    im = Image.new("RGB", (cols * cell, rows * cell), back);
    for (k, n) in enumerate(names) {
        p = Image.open(os.path.join(OUT, n + ".png")).convert("RGBA");
        p.thumbnail((cell - 12, cell - 12));
        im.paste(p, (k % cols * cell + 6, k // cols * cell + 6), p);
    }
    im.save(path, quality=90);
}
