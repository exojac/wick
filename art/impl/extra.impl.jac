impl island(kind, name, seed, w, h) -> any {
    k = KINDS[kind];
    (rock, moss) = ([hexc(c) for c in k["rock"]], [hexc(c) for c in k["moss"]]);
    r = rng(seed);
    (W, H, top) = (w + 200, h + 130, 58);
    s = Sheet(W, H);
    (x0, x1) = (100, 100 + w);
    lean = r.uniform(-0.18, 0.18);
    def under(u) -> any {
        return top
            + 26
            + (h - 26)
                * (1 - abs(2 * u - 1 - lean) ** 1.7)
                * (0.82 + 0.18 * math.sin(u * 19 + seed));
    }
    for n in range(`int(w / 26)) {
        x = r.uniform(x0 + w * 0.16, x1 - w * 0.16);
        u = (x - x0) / w;
        y = under(u) - 22;
        t = r.uniform(24, 86);
        strokes(
            s,
            [
                stroke(
                    [
                        (x, y),
                        (x + r.normal() * 9, y + t * 0.5),
                        (x + r.normal() * 16, y + t),
                    ],
                    r.uniform(3, 7),
                    (1, 0.15),
                ),
            ],
            [mix(rock[1], rock[2], r.random())],
            3,
        );
    }
    stones: any = [];
    for n in range(`int(w * h / 1500) + 8) {
        u = r.uniform(0.03, 0.97);
        y = top + 14 + (under(u) - top - 30) * r.uniform(0, 1) ** 0.8;
        stones.append((y, x0 + u * w, r.uniform(26, 58) * (0.8 + w / 1400)));
    }
    stones.sort(key=(lambda (v) -> any { -v[0] }) as Callable);
    for (n, (y, x, q)) in enumerate(stones) {
        u = (x - x0) / w;
        q = min(q, 16 + (under(u) - top) * 0.62);
        y = max(y, top + 8 + q * 0.95);
        pts = [
            (
                x + math.cos(a) * q * r.uniform(0.95, 1.3),
                y + math.sin(a) * q * r.uniform(0.62, 0.95),
            )
            for a in np.linspace(0, 2 * math.pi, 7, endpoint=False)
        ];
        pts = [(px, max(py, top + 2)) for (px, py) in pts];
        deep = (y - top) / max(1, h);
        s.solid(
            curve(pts, steps=4),
            rock,
            light=(-0.45, -0.85),
            round_=q * 0.5,
            grain=20,
            rough=0.3,
            seed=`int(r.integers(1000000.0)),
            brush=3,
            up=0.45,
            tone=0.12 - 0.2 * deep + r.uniform(-0.06, 0.06),
        );
    }
    s.light_rim(rock[4], 0.35, (-0.5, -0.8), 1.8);
    (blobs, x) = ([], x0 - 12);
    while x < x1 {
        wide = r.uniform(44, 96);
        blobs.append((
            x + wide / 2,
            wide,
            r.uniform(20, 52) if r.random() < 0.8 else r.uniform(56, 84),
        ));
        x += wide * r.uniform(0.4, 0.6);
    }
    r.shuffle(blobs);
    for (cx, wide, drop) in blobs {
        `edge: any = min(cx - x0, x1 - cx) / w;
        y = top + 16 * max(0, 0.1 - `edge) / 0.1;
        cx = min(max(cx, x0 + wide * 0.3), x1 - wide * 0.3);
        pts = [
            (cx - wide * 0.6, y + 10),
            (cx - wide * 0.3, y - 9),
            (cx + wide * 0.1, y - 12),
            (cx + wide * 0.6, y + 8),
            (cx + wide * 0.42, y + drop * 0.45),
            (cx + wide * 0.14, y + drop),
            (cx - wide * 0.1, y + drop * 0.7),
            (cx - wide * 0.4, y + drop * 0.5),
        ];
        s.solid(
            curve(pts),
            moss,
            stuff="moss",
            round_=16,
            seed=`int(r.integers(1000000.0)),
            brush=2,
            up=0.95,
            ragged=5,
            grain=8,
            rough=0.6,
            tone=-0.04 + r.uniform(-0.05, 0.05),
        );
    }
    (outs, cols) = ([], []);
    for q in range(`int(w / 5)) {
        x = r.uniform(x0 + 6, x1 - 6);
        (t, a) = (r.uniform(7, 24), r.uniform(-9, 9));
        outs.append(
            stroke([(x, top + 6), (x + a * 0.4, top - t * 0.5), (x + a, top - t)], 4.6)
        );
        cols.append(ramp(np.array([r.uniform(0.45, 0.98)]), moss)[0]);
    }
    strokes(s, outs, cols, 6);
    s.light_rim(moss[-1], 0.5, (-0.2, -1), 1.6);
    s.save(f"ground/{name}");
}

impl slab(s, x, y, w, h, pal, r, tone, ragged := 1.6) -> any {
    j = (lambda -> any { r.uniform(-ragged, ragged) }) as Callable;
    o = np.array(
        [
            (x + 2 + j(), y + 2 + j()),
            (x + w * 0.5, y + 2 + j() * 0.6),
            (x + w - 2 + j(), y + 2 + j()),
            (x + w - 2 + j(), y + h - 2 + j()),
            (x + w * 0.4, y + h - 2 + j() * 0.6),
            (x + 2 + j(), y + h - 2 + j()),
        ],
        `float,
    );
    s.solid(
        o,
        pal,
        light=(-0.4, -0.9),
        round_=9,
        rough=0.35,
        grain=11,
        seed=`int(r.integers(1000000.0)),
        brush=2,
        up=0.2,
        tone=tone,
    );
}

impl masonry -> any {
    pal = [hexc(c) for c in KINDS["kiln"]["rock"]];
    soot = [hexc(c) for c in KINDS["kiln"]["moss"]];
    n = 768;
    r = rng(211);
    s = Sheet(n * 3, n);
    s.rgb[:] = pal[0] * 0.8;
    s.a[:] = 1;
    taken: set[any] = `set();
    for (cx, ry, cw, rh) in [
        (3, 2, 2, 2),
        (10, 8, 3, 2),
        (6, 15, 2, 3),
        (13, 18, 2, 2),
        (1, 11, 2, 2),
    ] {
        for turn in range(3) {
            slab(
                s,
                turn * n + cx * BW,
                ry * BH,
                cw * BW,
                rh * BH,
                pal,
                rng(cx * 31 + ry),
                0.08,
                3.0,
            );
        }
        for a in range(cx - 1, cx + cw + 1) {
            for b in range(ry, ry + rh) {
                off = b % 2 * 0.5;
                if cx - 0.01 < a + off + 0.99 and a + off < cx + cw - 0.01 {
                    taken.add((a % 16, b));
                }
            }
        }
    }
    for row in range(n // BH) {
        for col in range(16) {
            if (col, row) in taken {
                continue;
            }
            q = rng(row * 97 + col * 13);
            tone = q.uniform(-0.12, 0.1);
            if q.random() < 0.07 {
                continue;
            }
            for turn in range(-1, 3) {
                x = turn * n + col * BW + row % 2 * BW / 2;
                slab(s, x, row * BH, BW, BH, pal, rng(row * 97 + col * 13 + 5), tone);
            }
        }
    }
    out = Sheet(n, n);
    for f in ("rgb", "a", "z", "glow") {
        setattr(out, f, getattr(s, f)[:, n:2 * n].copy());
    }
    (yy, xx) = np.mgrid[0:n, 0:n];
    stain = noise(n, n, 260, 217, 3, wrap=True);
    drip = noise(n, n, 34, 218, 3, wrap=True, stretch=(0.35, 3.0));
    soot_ = np.clip(1.0 + 0.62 * stain + 0.3 * drip, 0.35, 1.45)[..., None];
    burnt = smooth(0.12, 0.5, stain + 0.4 * drip)[..., None];
    out.rgb = np.clip(
        out.rgb * soot_ * (1 - 0.35 * burnt)
            + hexc("#a04a20") * 0.16 * burnt * out.rgb.mean(-1, keepdims=True) * 4,
        0,
        1,
    );
    out.save("ground/brick_in");
    (w, h, top) = (1152, 170, 52);
    s = Sheet(w * 3, h);
    for turn in range(3) {
        r = rng(311);
        x = 0;
        while x < w - 1 {
            wide = min(r.uniform(66, 128), w - x);
            if w - x - wide < 50 {
                wide = w - x;
            }
            sink = r.uniform(-5, 7);
            for row in (1, 2) {
                yb = top + 34 + row * 30 - 30;
                slab(
                    s,
                    turn * w + x + row % 2 * 20,
                    yb + 8,
                    wide * 0.94,
                    30,
                    pal,
                    r,
                    -0.12 - 0.07 * row,
                    3,
                );
            }
            slab(s, turn * w + x, top + sink, wide, 40 - sink * 0.5, pal, r, 0.1, 4);
            x += wide;
        }
    }
    for turn in range(3) {
        r = rng(313);
        x = 0;
        while x < w {
            wide = r.uniform(50, 150);
            if r.random() < 0.62 {
                hh = r.uniform(7, 17);
                pts = [
                    (turn * w + x - wide * 0.55, top + 7),
                    (turn * w + x - wide * 0.2, top + 3 - hh),
                    (turn * w + x + wide * 0.2, top + 2 - hh * 0.8),
                    (turn * w + x + wide * 0.55, top + 7),
                    (turn * w + x + wide * 0.2, top + 15),
                    (turn * w + x - wide * 0.1, top + 19),
                ];
                s.solid(
                    curve(pts),
                    soot,
                    round_=9,
                    seed=`int(r.integers(1000000.0)),
                    brush=2,
                    up=0.8,
                    ragged=4,
                    rough=0.6,
                    grain=7,
                    tone=-0.06,
                );
            }
            x += wide * 0.8;
        }
    }
    fade = 1 - smooth(h * 0.62, h * 0.98, np.arange(h))[:, None];
    s.a = s.a * fade;
    s.light_rim(pal[4], 0.5, (-0.2, -1), 1.8);
    out = Sheet(w, h);
    for f in ("rgb", "a", "z", "glow") {
        setattr(out, f, getattr(s, f)[:, w:2 * w].copy());
    }
    out.save("ground/brick_top");
    (w, h) = (768, 130);
    s = Sheet(w * 3, h);
    for turn in range(3) {
        for k in range(w // BH) {
            r = rng(411 + k);
            out_ = r.uniform(2, 34) if k % 2 else r.uniform(14, 44);
            deep = r.uniform(34, 52);
            x = turn * w + k * BH;
            o = np.array(
                [
                    (x + 2, 46 - out_ * 0.5 + r.uniform(-3, 3)),
                    (x + BH - 2, 46 - out_ * 0.5 + r.uniform(-3, 3)),
                    (x + BH - 2, 46 + deep),
                    (x + 2, 46 + deep),
                ],
                `float,
            );
            s.solid(
                o,
                pal,
                light=(-0.6, -0.7),
                round_=9,
                rough=0.35,
                grain=11,
                seed=k,
                brush=2,
                up=0.2,
                tone=r.uniform(-0.1, 0.08),
            );
        }
    }
    fade = 1 - smooth(h * 0.42, h * 0.76, np.arange(h))[:, None];
    s.a = s.a * fade;
    s.light_rim(pal[4], 0.45, (-0.3, -1), 1.6);
    out = Sheet(w, h);
    for f in ("rgb", "a", "z", "glow") {
        setattr(out, f, getattr(s, f)[:, w:2 * w].copy());
    }
    out.save("ground/brick_side");
}

impl cracks -> any {
    for n in range(3) {
        (w, h) = (8 * BW, 8 * BH);
        c = Sheet(w, h);
        r = rng(500 + n);
        ways: any = [];
        for branch in range(3) {
            (row, x) = (4, 4.0 * BW);
            way = 1 if branch % 2 else -1;
            pts: list[any] = [(x, row * BH)];
            for q in range(([7, 6, 4])[branch]) {
                x += way * BW / 2;
                pts.append((x + r.uniform(-2.5, 2.5), row * BH + r.uniform(-3, 3)));
                if q in ((1, 4) if branch != 1 else (0, 3, 5)) {
                    down = r.choice([-1, 1]) if branch < 2 else 1;
                    if 1 < row + down < 7 {
                        row += down;
                        pts.append((x + r.uniform(-4, 4), (row - down * 0.5) * BH));
                        pts.append((
                            x + r.uniform(-2.5, 2.5),
                            row * BH + r.uniform(-3, 3),
                        ));
                    }
                }
                if not BW * 0.5 < x < w - BW * 0.5 {
                    break;
                }
            }
            ways.append((pts, branch, [pts[len(pts) // 2]]));
        }
        (thick, thin) = (np.zeros((h, w)), np.zeros((h, w)));
        for (pts, branch, _) in ways {
            line = np.array(pts, `float);
            for (m, size) in ((thick, 9), (thin, 3.8)) {
                many = len(line) - 1;
                for q in range(many) {
                    (t0, t1) = (1 - q / many, 1 - (q + 1) / many);
                    (a, b) = (line[q], line[q + 1]);
                    d = (b - a) / max(1e-06, np.linalg.norm(b - a));
                    e = np.array([-d[1], d[0]]);
                    p = np.array([
                        a + e * size * t0 / 2 - d,
                        b + e * size * t1 / 2 + d,
                        b - e * size * t1 / 2 + d,
                        a - e * size * t0 / 2 - d,
                    ]);
                    np.maximum(m, fill(h, w, p), out=m);
                }
            }
        }
        halo = nd.gaussian_filter(thick, 11) * 1.3;
        lip = nd.gaussian_filter(thick, 1.2);
        core = nd.gaussian_filter(thin, 0.7);
        rgb = np.zeros((h, w, 3)) + hexc("#ff4a10");
        a = np.clip(halo, 0, 0.24);
        k = np.clip(lip, 0, 1)[..., None];
        rgb = rgb * (1 - k) + hexc("#c8300a") * k;
        a = np.maximum(a, lip * 0.95);
        heat = ramp(
            np.clip(nd.gaussian_filter(thin, 1.6) * 1.4, 0, 1),
            [hexc("#ff5a14"), hexc("#ff9a30"), hexc("#ffdf7a"), hexc("#fffbe0")],
        );
        k = np.clip(core, 0, 1)[..., None];
        (c.rgb, c.a) = (rgb * (1 - k) + heat * k, np.clip(np.maximum(a, core), 0, 1));
        c.save(f"props/crack{n + 1}", normal=False, glow=False);
    }
}

impl lava -> any {
    (w, h) = (1024, 300);
    s = Sheet(w, h);
    yy = np.arange(h)[:, None] / h * np.ones((1, w));
    n = noise(h, w, 70, 71, 4, wrap=True, stretch=(2.6, 1));
    fine = noise(h, w, 22, 72, 3, wrap=True, stretch=(2.2, 1));
    crust = smooth(-0.16, 0.02, n + fine * 0.5) * smooth(0.05, 0.09, yy);
    heat = np.clip(0.7 - yy * 0.6 + fine * 0.16 - n * 0.3, 0, 1);
    rgb = ramp(
        heat,
        [
            hexc("#3a0703"),
            hexc("#a81f06"),
            hexc("#ff5a12"),
            hexc("#ffb23c"),
            hexc("#fff0a8"),
        ],
    );
    dark = ramp(
        np.clip(0.35 + fine * 0.4 - yy * 0.3, 0, 1),
        [hexc("#120405"), hexc("#2a0c0a"), hexc("#5a1c12")],
    );
    k = (crust * 0.86)[..., None];
    s.rgb = kuwahara(rgb * (1 - k) + dark * k, 2);
    top = 12
        + 5 * np.sin(np.arange(w) / w * 2 * np.pi * 5)
        + 3 * np.sin(np.arange(w) / w * 2 * np.pi * 11 + 1);
    s.a = smooth(-1.5, 1.5, np.arange(h)[:, None] - top[None])
        * smooth(h - 3, h - 14, np.arange(h))[:, None];
    skin = np.exp(-((np.arange(h)[:, None] - top[None] - 3) / 3.4) ** 2)[..., None];
    s.rgb = np.clip(s.rgb * (1 - skin) + hexc("#ffc45c") * skin, 0, 1);
    s.save("fx/lava", normal=False, glow=False);
}

impl wave -> any {
    (frames, w, h) = (8, 420, 250);
    out = Sheet(w * frames, h);
    big = noise(h * 2, w * 2, 84, 91, 5, wrap=True);
    small = noise(h * 2, w * 2, 26, 92, 4, wrap=True);
    (yy, xx) = np.mgrid[0:h, 0:w];
    v = 1 - yy / h;
    for f in range(frames) {
        p = f / frames;
        roll = (
            lambda (m, a, b) -> any {
                np.roll(np.roll(m, `int(a * w * 2), 1), -`int(b * h * 2), 0)[:h, :w]
            }
        ) as Callable;
        b = roll(big, -p, p);
        q = roll(small, -p, p);
        bent = xx / w
            - 0.3 * np.clip(v - 0.12, 0, 1) ** 1.5
            + 0.1 * np.clip(0.3 - v, 0, 1)
            + 0.022 * np.sin(v * 8 + p * 2 * math.pi)
            + 0.03 * b;
        tall = 0.1 + 0.74 * smooth(0.1, 0.62, bent) ** 1.4;
        front = smooth(0.7, 0.64, bent + 0.05 * q);
        body = smooth(tall * (1.02 + 0.16 * b), tall * 0.55, v) * front;
        torn = np.clip(1.25 * smooth(0.02, 0.62, bent) + 0.75 * b + 0.45 * q, 0, 1);
        a = body * torn;
        lead = (0.25 + 0.75 * smooth(-0.3, 0.3, q + b * 0.5))
            * np.exp(-((bent - 0.635 + 0.05 * q) / (0.012 + 0.03 * v)) ** 2)
            * smooth(tall * 1.04, tall * 0.8, v)
            * front;
        crest = np.exp(-((v - tall * 0.93) / 0.035) ** 2)
            * smooth(0.25, 0.6, bent)
            * front
            * torn;
        heat = np.clip(
            lead * 0.95 + crest * 0.75 + 0.42 * a * (0.55 + 0.9 * q) + 0.16 * bent, 0, 1
        );
        rgb = ramp(
            heat,
            [
                hexc("#4a1f86"),
                hexc("#7434c4"),
                hexc("#a964f0"),
                hexc("#dcb4ff"),
                hexc("#fffaff"),
            ],
        );
        r = rng(70 + f);
        for k in range(16) {
            (x, y) = (r.uniform(0.25, 0.86) * w, h * (1 - r.uniform(0.15, 0.95)));
            z = r.uniform(1.2, 3.4);
            m = np.exp(-(((xx - x) / z) ** 2 + ((yy - y) / z) ** 2));
            a = np.maximum(a, m * 0.9);
            rgb = rgb * (1 - m[..., None]) + hexc("#f0d8ff") * m[..., None];
        }
        s_ = (slice(None), slice(f * w, (f + 1) * w));
        (out.rgb[s_], out.a[s_]) = (
            rgb,
            np.clip(np.maximum(a * 0.92, lead * 0.95), 0, 1),
        );
        out.glow[s_] = np.clip(lead + crest * 0.8, 0, 1);
    }
    out.save("fx/wave", normal=False, glow=True);
    lines = [
        "format = 1",
        f"cells = [{frames}, 1]",
        "dots = 100",
        "pivot = [0.72, 0.04]",
        "",
        "[[clip]]",
        "name = \"run\"",
        f"frames = {`list(range(frames))}",
        "time = 0.055",
        "",
    ];
    open(os.path.join(OUT, "fx/wave.sheet"), "w").write(("\n").join(lines));
}

impl stacks -> any {
    y: float;
    pal = [mix(hexc(c), hexc("#2a1c22"), 0.35) for c in KINDS["kiln"]["rock"]];
    iron = [hexc(c) for c in ("#0d090c", "#241a1e", "#43333a", "#745a5a", "#b08e7c")];
    r = rng(907);
    (w, h) = (1200, 820);
    s = Sheet(w, h);
    rows = sorted(
        [
            (
                150 + k * 92 + r.normal() * 14,
                r.uniform(0.34, 0.92) * h * (0.55 + 0.45 * math.sin(math.pi * k / 9)),
                r.uniform(74, 124),
                k,
            )
            for k in range(10)
        ],
        key=(lambda (v) -> any { -v[1] }) as Callable,
    );
    for (x, tall, wide, k) in rows {
        top = h - tall;
        if k % 3 == 1 {
            s.solid(
                np.array(
                    [
                        (x - wide * 0.36, top),
                        (x + wide * 0.36, top),
                        (x + wide * 0.36, h + 8),
                        (x - wide * 0.36, h + 8),
                    ],
                    `float,
                ),
                iron,
                stuff="metal",
                light=(-0.8, -0.3),
                round_=wide * 0.34,
                grain=40,
                rough=0.08,
                seed=k,
                brush=2,
                up=0.1,
            );
            for y in range(`int(top) + 30, h, 120) {
                s.solid(
                    np.array(
                        [
                            (x - wide * 0.42, y),
                            (x + wide * 0.42, y),
                            (x + wide * 0.42, y + 18),
                            (x - wide * 0.42, y + 18),
                        ],
                        `float,
                    ),
                    iron,
                    stuff="metal",
                    light=(-0.7, -0.6),
                    round_=9,
                    brush=1,
                    rough=0,
                    tone=0.07,
                );
            }
        } else {
            s.solid(
                np.array(
                    [
                        (x - wide * 0.44, top),
                        (x + wide * 0.44, top),
                        (x + wide * 0.56, h + 8),
                        (x - wide * 0.56, h + 8),
                    ],
                    `float,
                ),
                pal,
                light=(-0.8, -0.3),
                round_=wide * 0.36,
                grain=30,
                rough=0.12,
                seed=k,
                brush=2,
                up=0.12,
            );
            for (j, y) in enumerate(range(`int(top) + 34, h, 26)) {
                strokes(
                    s,
                    [stroke([(x - wide * 0.5, y), (x + wide * 0.5, y)], 3, (1, 1))],
                    [pal[0]],
                    2,
                );
                for q in range(3) {
                    xx = x - wide * 0.34 + q * wide * 0.34 + j % 2 * wide * 0.15;
                    strokes(
                        s, [stroke([(xx, y), (xx, y + 26)], 2.6, (1, 1))], [pal[0]], 2
                    );
                }
            }
            if k % 2 == 0 and tall > 330 {
                y = top + tall * 0.34;
                m = fill(
                    h,
                    w,
                    curve(
                        [
                            (x - 17, y + 34),
                            (x - 17, y + 6),
                            (x, y - 14),
                            (x + 17, y + 6),
                            (x + 17, y + 34),
                        ],
                        steps=6,
                    ),
                );
                s.lay(
                    m,
                    ramp(
                        np.clip((np.arange(h)[:, None] - y + 14) / 48, 0, 1)
                            * np.ones((h, w)),
                        [hexc("#7a1c08"), hexc("#ff6a1c"), hexc("#ffc860")],
                    ),
                    2.0,
                    0.9,
                );
                soft = nd.gaussian_filter(m, 18) * s.a;
                s.tint(hexc("#ff6a24"), 0.6, soft * (1 - m));
            }
        }
        s.solid(
            np.array(
                [
                    (x - wide * 0.6, top - 6),
                    (x + wide * 0.6, top - 6),
                    (x + wide * 0.54, top + 24),
                    (x - wide * 0.54, top + 24),
                ],
                `float,
            ),
            iron if k % 3 == 1 else pal,
            light=(-0.6, -0.7),
            round_=11,
            brush=2,
            rough=0.1,
            seed=k + 20,
            tone=0.09,
        );
        s.lay(
            fill(
                h,
                w,
                np.array(
                    [
                        (x - wide * 0.4, top - 10),
                        (x + wide * 0.4, top - 10),
                        (x + wide * 0.36, top - 2),
                        (x - wide * 0.36, top - 2),
                    ],
                    `float,
                ),
            ),
            pal[0] * 0.6,
        );
    }
    s.light_rim(pal[4], 0.4, (-0.6, -0.8), 2);
    yy = np.arange(h)[:, None] / h;
    s.a = s.a * (1 - smooth(0.86, 0.995, yy));
    s.save("back/kiln_crag", glow=True);
}

impl niche -> any {
    import from props { candle }
    for kind in ("root", "drown") {
        rock = [hexc(c) for c in KINDS[kind]["rock"]];
        s = Sheet(250, 320);
        s.solid(
            curve([
                (125, 10),
                (206, 66),
                (232, 180),
                (226, 300),
                (24, 300),
                (18, 180),
                (44, 66),
            ]),
            rock,
            round_=26,
            grain=30,
            rough=0.3,
            seed=3,
            brush=3,
            up=0.3,
            tone=0.03,
        );
        hole = curve([
            (125, 40),
            (182, 86),
            (200, 180),
            (196, 268),
            (54, 268),
            (50, 180),
            (68, 86),
        ]);
        m = fill(s.h, s.w, hole);
        (yy, xx) = np.mgrid[0:s.h, 0:s.w];
        warm = np.exp(-(((xx - 125) / 74) ** 2 + ((yy - 170) / 92) ** 2));
        s.lay(
            m,
            ramp(
                warm,
                [
                    rock[0] * 0.6,
                    mix(rock[1], hexc("#6a3418"), 0.6),
                    hexc("#c0702c"),
                    hexc("#ffc070"),
                ],
            ),
            3.0,
        );
        s.glow = m * warm * 0.7;
        s.solid(
            np.array([(30, 262), (220, 262), (228, 296), (22, 296)], `float),
            rock,
            round_=9,
            brush=2,
            rough=0.2,
            tone=0.1,
        );
        candle(s, 104, 262, 24, 60, 1);
        candle(s, 148, 262, 20, 36, 2);
        for (x, y, t) in ((104, 196, 30), (148, 220, 24)) {
            o = curve([
                (x + 2, y - t),
                (x + t * 0.27, y - t * 0.3),
                (x + t * 0.2, y + 3),
                (x - t * 0.2, y + 3),
                (x - t * 0.27, y - t * 0.3),
            ]);
            s.lay(fill(s.h, s.w, o), hexc("#fff0b4"), 4.0);
            s.glow = np.maximum(s.glow, fill(s.h, s.w, o));
        }
        s.save(f"props/{kind}_niche", glow=True);
    }
}

impl shock -> any {
    (frames, w, h) = (8, 700, 360);
    out = Sheet(w * frames, h);
    r = rng(611);
    (yy, xx) = np.mgrid[0:h, 0:w];
    (dx, dy) = (xx - w / 2, h - 16.0 - yy);
    d = np.sqrt((dx / 1.25) ** 2 + (dy * 1.02) ** 2);
    puff = noise(h, w, 80, 615, 5);
    fine = noise(h, w, 20, 616, 3);
    streaks = [
        (
            r.uniform(-1.5, 1.5),
            r.uniform(0.35, 1.0) ** 0.8,
            r.uniform(0.6, 1.0) * (15 if k % 4 == 0 else 6),
            r.uniform(-0.25, 0.25),
            r.uniform(0, 0.28),
        )
        for k in range(74)
    ];
    for f in range(frames) {
        t = f / (frames - 1);
        grow = 1 - (1 - t) ** 2.8;
        (streak, lead) = (np.zeros((h, w)), np.zeros((h, w)));
        for shared (a, tall, wide, bend, late) in streaks {
            u = np.clip((t - late * 0.5) / (1 - late * 0.5) + 0.1, 0, 1);
            g_ = 1 - (1 - u) ** 2.4;
            outer = 40 + 290 * tall * g_;
            inner = 26 + 270 * tall * g_ ** 2.2;
            if outer - inner < 7 {
                continue;
            }
            def p(v) -> any {
                q = a + bend * (v / 300);
                return (
                    w / 2 + math.sin(q) * v * 1.12,
                    h - 16 - abs(math.cos(q)) * v - 4,
                );
            }
            body = fill(
                h,
                w,
                stroke(
                    [p(inner), p(mix(inner, outer, 0.6)), p(outer)],
                    wide * (1.15 - 0.7 * u),
                    (
                        lambda (v) -> any {
                            math.sin(math.pi * min(1, 0.08 + 0.92 * v) ** 1.6)
                        }
                    ) as Callable,
                    8,
                ),
            );
            streak = np.maximum(streak, body * (1 - 0.35 * late));
            lead = np.maximum(
                lead,
                fill(
                    h,
                    w,
                    stroke(
                        [
                            p(mix(inner, outer, 0.45)),
                            p(mix(inner, outer, 0.8)),
                            p(outer),
                        ],
                        wide * 0.5 * (1.1 - 0.7 * u),
                        (
                            lambda (v) -> any {
                                math.sin(math.pi * min(1, 0.08 + 0.92 * v) ** 1.6)
                            }
                        ) as Callable,
                        8,
                    ),
                ),
            );
        }
        streak = np.maximum(streak, 0.55 * nd.gaussian_filter(streak, 5))
            * np.clip(1.0 + 0.6 * fine, 0.4, 1);
        roll = 90 + 230 * grow;
        low = np.exp(-(dy / (26 + 46 * grow)) ** 2)
            * smooth(roll + 20, roll - 70, np.abs(dx) + 60 * puff)
            * smooth(-0.35, 0.25, puff + 0.6 * fine - 0.7 * t + 0.42);
        core = np.exp(-(d / (70 * (1 - t) + 6)) ** 2) * (1 - t) ** 1.6;
        heat = np.clip(
            0.3 * streak
                + 0.65 * lead * (1 - 0.6 * t)
                + core * 1.2
                + 0.16 * fine * streak,
            0,
            1,
        );
        glow = ramp(
            heat, [hexc("#3a1a78"), hexc("#7a3cd0"), hexc("#bf90ff"), hexc("#fff4ff")]
        );
        dust = ramp(
            np.clip(0.42 + 0.5 * puff + 0.35 * fine + 0.25 * dy / 90, 0, 1),
            [hexc("#1c1430"), hexc("#3a2c58"), hexc("#6a5a88"), hexc("#a898bc")],
        );
        light = np.clip(np.maximum(streak * (1 - 0.5 * t), core), 0, 1)
            * (1 - smooth(0.7, 1.0, t));
        dim = np.clip(low * 1.0, 0, 1) * (1 - smooth(0.55, 1.0, t));
        al = light + dim * (1 - light);
        k = np.where(al > 0.0001, light / np.maximum(al, 0.0001), 0)[..., None];
        s_ = (slice(None), slice(f * w, (f + 1) * w));
        `edge: any = smooth(0, 14, yy) * smooth(0, 14, xx) * smooth(w, w - 14, xx);
        out.rgb[s_] = kuwahara(glow * k + dust * (1 - k), 3);
        out.a[s_] = al * `edge * smooth(h, h - 8, yy);
        out.glow[s_] = np.clip(lead * 0.7 + core, 0, 1);
    }
    out.save("fx/shock", normal=False, glow=True);
    lines = [
        "format = 1",
        f"cells = [{frames}, 1]",
        "dots = 92",
        "pivot = [0.5, 0.045]",
        "",
        "[[clip]]",
        "name = \"burst\"",
        f"frames = {`list(range(frames))}",
        "time = 0.045",
        "loop = false",
        "",
    ];
    open(os.path.join(OUT, "fx/shock.sheet"), "w").write(("\n").join(lines));
}

impl ends -> any {
    x0: float;
    pal = [hexc(c) for c in KINDS["kiln"]["rock"]];
    soot = [hexc(c) for c in KINDS["kiln"]["moss"]];
    for n in (1, 2) {
        r = rng(930 + n);
        s = Sheet(170, 230);
        rows = ([
            (26, 46, 26, 150),
            (72, 42, 40, 132),
            (112, 36, 22, 104),
            (148, 34, 44, 96),
        ])[:3 + n % 2];
        for (q, (y, hh, x0, wide)) in enumerate(rows) {
            x0 = x0 + r.uniform(-7, 7);
            o = np.array(
                [
                    (x0 + 6, y + r.uniform(0, 6)),
                    (x0 + wide * 0.4, y - r.uniform(0, 5)),
                    (x0 + wide, y + r.uniform(0, 5)),
                    (x0 + wide - r.uniform(2, 12), y + hh),
                    (x0 + wide * 0.5, y + hh + r.uniform(0, 5)),
                    (x0 + r.uniform(4, 16), y + hh - r.uniform(0, 5)),
                    (x0 - r.uniform(0, 5), y + hh * 0.5),
                ],
                `float,
            );
            s.solid(
                o,
                pal,
                light=(-0.4, -0.85),
                round_=13,
                grain=16,
                rough=0.5,
                seed=n * 9 + q,
                brush=3,
                up=0.35,
                tone=0.06 - 0.05 * q,
                ragged=2,
            );
        }
        for q in range(3) {
            x_ = 40 + q * 44 + r.uniform(-6, 6);
            s.solid(
                curve([
                    (x_ - 34, 34),
                    (x_ - 10, 16 - r.uniform(0, 8)),
                    (x_ + 24, 20),
                    (x_ + 38, 36),
                    (x_ + 12, 44),
                    (x_ - 16, 46),
                ]),
                soot,
                stuff="moss",
                round_=9,
                seed=n * 7 + q,
                brush=2,
                up=0.8,
                ragged=4,
            );
        }
        fade = 1 - smooth(120, 168, np.arange(170)) * 0.9;
        s.a = s.a * fade[None, :];
        s.light_rim(pal[4], 0.5, (-0.4, -1), 1.8);
        s.save(f"ground/brick_cap{n}");
    }
}

impl relics -> any {
    x_: float;
    for shared kind in ("root", "drown", "kiln") {
        rock = [hexc(c) for c in KINDS[kind]["rock"]];
        pal = [
            mix(rock[0], rock[1], 0.4),
            rock[1],
            mix(rock[1], rock[2], 0.7),
            rock[2],
            rock[3],
        ];
        def done(s, n) -> any {
            worn = noise(s.h, s.w, 60, n * 7 + 3, 4);
            s.rgb = s.rgb * ((0.62 + 0.3 * worn)[..., None]).clip(0.35, 1);
            s.a = s.a * np.clip(0.8 + 0.9 * worn, 0.0, 0.92);
            s.save(f"ground/{kind}_relic{n}");
        }
        s = Sheet(330, 300);
        turns = np.linspace(0, 6.28 * 2.6, 44);
        coil = [
            (165 + (10 + 7.4 * a) * math.cos(a), 150 + (9 + 6.6 * a) * math.sin(a))
            for a in turns
        ];
        s.solid(
            stroke(coil, 46, (0.18, 1.0)),
            pal,
            round_=18,
            grain=24,
            rough=0.12,
            seed=5,
            brush=2,
            up=0.2,
        );
        for a in turns[14:] {
            (c, d) = (math.cos(a), math.sin(a));
            (u, v) = (10 + 7.4 * a, 9 + 6.6 * a);
            strokes(
                s,
                [
                    stroke(
                        [
                            (165 + (u - 15) * c, 150 + (v - 15) * d),
                            (165 + u * c + 4 * d, 150 + v * d - 4 * c),
                            (165 + (u + 17) * c, 150 + (v + 17) * d),
                        ],
                        3.4,
                        (0.6, 0.6),
                    ),
                ],
                [pal[0]],
                2,
            );
        }
        done(s, 1);
        s = Sheet(420, 260);
        s.solid(
            stroke([(20, 70), (200, 40), (400, 78)], 26, (0.7, 0.3)),
            pal,
            round_=11,
            rough=0.2,
            seed=8,
            brush=2,
            up=0.2,
        );
        for k in range(8) {
            x_ = 56 + k * 40;
            t = 170 * math.sin(math.pi * (0.24 + 0.09 * k));
            s.solid(
                stroke(
                    [(x_, 52), (x_ + 38, 60 + t * 0.4), (x_ + 14, 66 + t)],
                    17,
                    (1, 0.25),
                ),
                pal,
                round_=7,
                rough=0.15,
                seed=20 + k,
                brush=2,
                up=0.2,
            );
        }
        done(s, 2);
        s = Sheet(240, 330);
        s.solid(
            curve([
                (62, 322),
                (50, 200),
                (58, 110),
                (120, 62),
                (182, 110),
                (190, 200),
                (178, 322),
            ]),
            pal,
            round_=40,
            grain=30,
            rough=0.2,
            seed=13,
            brush=3,
            up=0.2,
        );
        s.solid(
            curve([(120, 6), (142, 48), (134, 78), (106, 78), (98, 48)]),
            pal,
            round_=14,
            seed=14,
            brush=2,
        );
        for x_ in (96, 146) {
            s.lay(
                fill(
                    s.h,
                    s.w,
                    curve([
                        (x_ + 15 * math.cos(a), 160 + 25 * math.sin(a))
                        for a in np.linspace(0, 6.28, 12)[:-1]
                    ]),
                ),
                pal[0] * 0.7,
                3.0,
            );
        }
        strokes(
            s,
            [stroke([(170, 96), (150, 180), (172, 250), (160, 318)], 6, (0.4, 0.8))],
            [pal[0] * 0.7],
            2,
        );
        done(s, 3);
        s = Sheet(280, 290);
        s.solid(
            curve([
                (140, 26),
                (186, 60),
                (204, 160),
                (250, 236),
                (140, 262),
                (30, 236),
                (76, 160),
                (94, 60),
            ]),
            pal,
            round_=46,
            grain=30,
            rough=0.15,
            seed=17,
            brush=3,
            up=0.2,
        );
        s.solid(circle_(140, 20, 16), pal, round_=8, brush=1);
        for (y_, d) in ((196, 74), (84, 46)) {
            strokes(
                s,
                [stroke([(140 - d, y_), (140, y_ + 12), (140 + d, y_)], 7, (1, 1))],
                [pal[4]],
                3,
            );
        }
        strokes(
            s,
            [stroke([(196, 120), (170, 170), (192, 206), (176, 250)], 6, (0.4, 0.9))],
            [pal[0] * 0.7],
            2,
        );
        done(s, 4);
    }
    iron = [hexc(c) for c in ("#0d090c", "#241a1e", "#43333a", "#745a5a", "#b08e7c")];
    s = Sheet(210, 170);
    s.solid(
        np.array(
            [(8, 160), (8, 60), (40, 16), (170, 16), (202, 60), (202, 160)], `float
        ),
        iron,
        stuff="metal",
        round_=13,
        brush=2,
        rough=0.1,
        seed=3,
    );
    mouth = np.array(
        [(26, 146), (26, 66), (50, 34), (160, 34), (184, 66), (184, 146)], `float
    );
    m = fill(s.h, s.w, mouth);
    yy = np.arange(s.h)[:, None] / s.h * np.ones((s.h, s.w));
    s.lay(
        m,
        ramp(
            np.clip(yy * 1.25 - 0.15, 0, 1),
            [hexc("#2a0a08"), hexc("#a8300c"), hexc("#ff7a22"), hexc("#ffce74")],
        ),
        2.0,
    );
    s.glow = m * np.clip(yy * 1.1, 0, 1);
    for k in range(5) {
        s.solid(
            np.array(
                [
                    (44 + k * 28, 30),
                    (53 + k * 28, 30),
                    (53 + k * 28, 150),
                    (44 + k * 28, 150),
                ],
                `float,
            ),
            iron,
            stuff="metal",
            round_=4,
            brush=0,
            rough=0,
        );
    }
    s.save("props/vent", glow=True);
}

impl circle_(x, y, r) -> any {
    return curve([
        (x + r * math.cos(a), y + r * math.sin(a))
        for a in np.linspace(0, 6.28, 12)[:-1]
    ]);
}

impl shade -> any {
    h = 256;
    a = (1 - np.arange(h) / (h - 1)) ** 1.6;
    save_rgba(
        os.path.join(OUT, "ui/shade.png"),
        np.ones((h, 16, 3)),
        np.repeat(a[:, None], 16, 1),
    );
}

impl isles -> any {
    for (n, kind) in enumerate(("root", "drown")) {
        for (k, (w, h)) in enumerate([
            (330, 170),
            (330, 200),
            (330, 150),
            (480, 190),
            (480, 170),
            (760, 210),
        ]) {
            island(kind, f"{kind}_isle{k + 1}", 600 + n * 40 + k * 7, w, h);
        }
    }
}

impl run(want: list[str]) {
    for (n, f) in ALL.items() {
        if not want or n in want {
            f();
        }
    }
}
