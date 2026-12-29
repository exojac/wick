impl inside(kind, seed) -> any {
    k = KINDS[kind];
    n = 768;
    pal = [hexc(c) for c in k["rock"]];
    r = rng(seed);
    pts = r.random((46, 2)) * n;
    all_ = np.concatenate([
        pts + np.array([dx, dy]) * n
        for dx in (-1, 0, 1)
        for dy in (-1, 0, 1)
    ]);
    import from scipy.spatial { cKDTree }
    wy = noise(n, n, 120, seed + 1, 3, wrap=True) * 26;
    wx = noise(n, n, 120, seed + 2, 3, wrap=True) * 26;
    (yy, xx) = np.mgrid[0:n, 0:n];
    (d, i) = cKDTree(all_ * [1.0, 0.8]).query(
        np.stack([yy + wy, xx + wx], -1).reshape(-1, 2) * [1.0, 0.8], k=2
    );
    gap = (d[:, 1] - d[:, 0]).reshape(n, n);
    who = (i[:, 0] % 46).reshape(n, n);
    z = smooth(0, 26, gap) * 14 + noise(n, n, 40, seed + 3, 4, wrap=True) * 5;
    gy = np.roll(z, -1, 0) - np.roll(z, 1, 0);
    gx = np.roll(z, -1, 1) - np.roll(z, 1, 1);
    lam = 0.5 + (gy * 0.8 + gx * 0.45) * 0.11;
    tone = (r.random(46)[who] - 0.5) * 0.16;
    v = 0.3
        + (lam - 0.5) * 0.55
        + tone
        + noise(n, n, 60, seed + 5, 4, wrap=True) * 0.09;
    v -= (1 - smooth(0, 9, gap)) * 0.22;
    warp = noise(n, n, 240, seed + 7, 3, wrap=True);
    v += 0.075 * np.sin(yy / n * 2 * np.pi * 3 + warp * 3.0)
        + 0.11 * noise(n, n, 300, seed + 8, 2, wrap=True);
    rgb = ramp(np.clip(v, 0.02, 0.8), pal);
    big = np.pad(rgb, ((12, 12), (12, 12), (0, 0)), mode="wrap");
    rgb = kuwahara(big, 5)[12:-12, 12:-12];
    s = Sheet(n, n);
    (s.rgb, s.a) = (rgb, np.ones((n, n)));
    s.z = z * 0.55;
    s.save(f"ground/{kind}_in");
}

impl shelves(s, rock, dark, seed, w, line, much := 1.0) -> any {
    for turn in range(3) {
        rr = rng(seed);
        for layer in range(3) {
            x = 0;
            while x < w {
                wide = rr.uniform(*((150, 340), (90, 260), (46, 130))[layer]);
                rise = rr.uniform(*((-8, 14), (-10, 26), (0, 20))[layer]);
                deep = rr.uniform(*((130, 190), (70, 130), (30, 62))[layer]);
                if layer == 2 and rr.random() < 0.45 {
                    x += wide;
                    continue;
                }
                a = turn * w + x;
                b = a + wide * rr.uniform(0.84, 1.02);
                slope = rr.uniform(-15, 15);
                bite = rr.uniform(0.25, 0.75);
                pts = np.array(
                    [
                        (a, line - rise * much * 0.2 + 12),
                        (a + rr.uniform(6, 22), line - rise * much - slope),
                        (a + (b - a) * bite, line - rise * much + rr.uniform(-6, 7)),
                        (b - rr.uniform(4, 18), line - rise * much + slope),
                        (b, line + rr.uniform(6, 30)),
                        (b - rr.uniform(0, 34), line + deep * rr.uniform(0.5, 0.8)),
                        (a + (b - a) * rr.uniform(0.3, 0.7), line + deep),
                        (a + rr.uniform(0, 26), line + deep * rr.uniform(0.4, 0.7)),
                    ],
                    `float,
                );
                s.solid(
                    pts,
                    dark if layer == 0 else rock,
                    light=(-0.35, -0.85),
                    round_=(40, 24, 13)[layer],
                    seed=`int(rr.integers(1000000.0)),
                    brush=4,
                    up=0.4,
                    rough=0.5,
                    grain=26,
                    ragged=3,
                    tone=(-0.12, -0.02, 0.05)[layer] + rr.uniform(-0.09, 0.09),
                );
                if layer == 1 {
                    for q in range(`int(rr.integers(1, 4))) {
                        cx = a + (b - a) * rr.uniform(0.15, 0.85);
                        strokes(
                            s,
                            [
                                stroke(
                                    [
                                        (cx, line - rise * much + 6),
                                        (cx + rr.normal() * 12, line + deep * 0.3),
                                        (cx + rr.normal() * 20, line + deep * 0.72),
                                    ],
                                    rr.uniform(3, 7),
                                    (1, 0.2),
                                ),
                            ],
                            [rock[0] * 0.7],
                            2,
                        );
                    }
                }
                x += wide * (0.8, 1.0, 1.5)[layer];
            }
        }
    }
}

impl brim(kind, seed, w := 2560, h := 256) -> any {
    x: any;
    u: any;
    k = KINDS[kind];
    (rock, moss) = ([hexc(c) for c in k["rock"]], [hexc(c) for c in k["moss"]]);
    s = Sheet(w * 3, h);
    r = rng(seed);
    top = 80;
    u = np.arange(w) / w * 2 * np.pi;
    lush = np.sin(u * 3 + seed)
        + 0.8 * np.sin(u * 5 + seed * 2.3)
        + 0.6 * np.sin(u * 8 + seed * 0.7)
        + 0.4 * np.sin(u * 13 + seed * 1.9);
    lush = (lush - lush.min()) / (lush.max() - lush.min());
    def thick(x) -> any {
        return `float(smooth(0.16, 0.52, lush[`int(x) % w]));
    }
    shelves(
        s,
        rock,
        [rock[0] * 0.7, rock[0], rock[1], rock[2], rock[3]],
        seed + 11,
        w,
        top + 6,
        0.45,
    );
    fade = 1 - smooth(h * 0.5, h * 0.97, np.arange(h))[:, None];
    n = noise(h, w * 3, 34, seed + 4, 3, wrap=True);
    s.a = np.clip(s.a * np.clip(fade * 1.25 + n * 0.25 * (fade < 0.98), 0, 1), 0, 1);
    for turn in range(3) {
        rr = rng(seed + 12);
        blobs: any = [];
        x = 0;
        while x < w {
            wide = rr.uniform(46, 120);
            drop = rr.uniform(16, 58) if rr.random() < 0.75 else rr.uniform(60, 92);
            g = thick(x + wide / 2);
            if g > 0.1 or rr.random() < 0.25 {
                blobs.append((
                    x + wide / 2,
                    wide * (0.62 + 0.62 * g),
                    drop * (0.35 + 1.05 * g),
                    rr.uniform(-4, 6) + 7 * (1 - g),
                ));
            }
            x += wide * rr.uniform(0.42, 0.66);
        }
        rr.shuffle(blobs);
        for (cx, wide, drop, lift) in blobs {
            cx += turn * w;
            y = top + lift;
            pts = [
                (cx - wide * 0.62, y + 9),
                (cx - wide * 0.3, y - 11),
                (cx + wide * 0.1, y - 14),
                (cx + wide * 0.62, y + 6),
                (cx + wide * 0.44, y + drop * 0.45),
                (cx + wide * 0.16, y + drop),
                (cx - wide * 0.1, y + drop * 0.72),
                (cx - wide * 0.4, y + drop * 0.5),
            ];
            s.solid(
                curve(pts),
                moss,
                stuff="moss",
                round_=17,
                seed=`int(rr.integers(1000000.0)),
                brush=2,
                up=0.95,
                ragged=5,
                grain=8,
                rough=0.6,
                tone=-0.05 + rr.uniform(-0.05, 0.05),
            );
        }
    }
    rr = rng(seed + 13);
    (tufts, x) = ([], 0.0);
    while x < w {
        g = thick(x);
        if rr.random() < 0.12 + 0.88 * g {
            size = (0.35 + 0.75 * g) * rr.uniform(0.5, 1.35);
            count = `int(4 + 13 * size);
            way = rr.normal() * 0.28;
            for q in range(count) {
                u = (q + 0.5) / count * 2 - 1;
                tufts.append((
                    x + u * 22 * size + rr.normal() * 2,
                    (16 + 40 * size) * (1.05 - 0.55 * abs(u)) * rr.uniform(0.65, 1.1),
                    way + u * 0.55 + rr.normal() * 0.1,
                    rr.uniform(0.18, 0.62) + 0.34 * (1 - abs(u)) * g,
                    rr.uniform(4, 26),
                ));
            }
        }
        x += rr.uniform(16, 64) * (1.45 - g);
    }
    tufts.sort(key=(lambda (v) -> any { v[4] - 0.2 * v[1] }) as Callable);
    (outs, cols) = ([], []);
    for (x, tall, lean, t, foot) in tufts {
        col = ramp(np.array([min(0.96, t)]), moss)[0];
        for turn in range(3) {
            bx = x + turn * w;
            (dx, dy) = (math.sin(lean) * tall, math.cos(lean) * tall);
            outs.append(
                stroke(
                    [
                        (bx, top + foot),
                        (bx + dx * 0.3, top + foot * 0.5 - dy * 0.52),
                        (bx + dx * 1.15, top + foot * 0.4 - dy),
                    ],
                    5.6,
                    (lambda (v) -> any { (1 - v) ** 0.7 + 0.04 }) as Callable,
                    6,
                ),
            );
            cols.append(col);
        }
    }
    strokes(s, outs, cols, 6);
    for turn in range(3) {
        rr = rng(seed + 14);
        x = 0.0;
        while x < w {
            g = thick(x);
            (wide, deep, up_, tone) = (
                rr.uniform(26, 78) * (0.5 + 0.6 * g),
                rr.uniform(14, 34),
                rr.uniform(8, 24),
                rr.uniform(-0.06, 0.08),
            );
            if g > 0.12 {
                (cx, cy) = (turn * w + x, top + up_);
                pts = [
                    (cx - wide * 0.6, cy + 3),
                    (cx - wide * 0.25, cy - 8),
                    (cx + wide * 0.2, cy - 9),
                    (cx + wide * 0.6, cy + 2),
                    (cx + wide * 0.3, cy + deep * 0.7),
                    (cx - wide * 0.05, cy + deep),
                    (cx - wide * 0.4, cy + deep * 0.6),
                ];
                s.solid(
                    curve(pts),
                    moss,
                    stuff="moss",
                    round_=12,
                    seed=`int(rr.integers(1000000.0)),
                    brush=2,
                    up=0.9,
                    ragged=4,
                    tone=tone,
                );
            } else {
                rr.integers(1000000.0);
            }
            x += rr.uniform(18, 52);
        }
    }
    s.light_rim(moss[-1], 0.55, (-0.2, -1), 1.6);
    out = Sheet(w, h);
    for f in ("rgb", "a", "z", "glow") {
        setattr(out, f, getattr(s, f)[:, w:2 * w].copy());
    }
    out.save(f"ground/{kind}_top");
}

impl flank(kind, seed, w := 2048, h := 288) -> any {
    k = KINDS[kind];
    rock = [hexc(c) for c in k["rock"]];
    dark = [rock[0] * 0.7, rock[0], rock[1], rock[2], rock[3]];
    s = Sheet(w * 3, h);
    line = `int(h * 0.3);
    shelves(s, rock, dark, seed + 21, w, line);
    fade = 1 - smooth(h * 0.52, h * 0.97, np.arange(h))[:, None];
    n = noise(h, w * 3, 44, seed + 5, 4, wrap=True);
    s.a = np.clip(s.a * np.clip(fade * 1.35 + n * 0.5 * (fade < 0.98), 0, 1), 0, 1);
    long = noise(1, w * 3, 520, seed + 9, 3, wrap=True)[0];
    s.rgb = np.clip(s.rgb * (1.0 + 0.42 * long)[None, :, None], 0, 1);
    out = Sheet(w, h);
    for f in ("rgb", "a", "z", "glow") {
        setattr(out, f, getattr(s, f)[:, w:2 * w].copy());
    }
    out.save(f"ground/{kind}_side");
}

impl run(want: list[str]) {
    for (n, kind) in enumerate(KINDS) {
        if want and kind not in want {
            continue;
        }
        inside(kind, 40 + n);
        brim(kind, 60 + n);
        flank(kind, 80 + n);
    }
}
