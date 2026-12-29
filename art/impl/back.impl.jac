impl strand(
    s, pts, width, pal, seed, tone := 0.0, taper := (1, 0.5), rough := 0.5, brush := 4
) -> any {
    s.solid(
        stroke(pts, width, taper, 14),
        pal,
        stuff="bark",
        path=curve(pts, False, 14),
        round_=max(6, width * 0.42),
        grain=44,
        rough=rough * 0.5,
        seed=seed,
        brush=brush,
        up=0.05,
        tone=tone,
        light=(-0.7, -0.35),
    );
}

impl trunk(
    kind, name, seed, w := 640, h := 1500, strands := 7, hollow := False
) -> any {
    pal = [hexc(c) for c in KINDS[kind]["rock"]];
    moss = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    m = 320;
    s = Sheet(w + 2 * m, h);
    mid = m + w / 2;
    lean = r.uniform(-0.14, 0.14) * w;
    def core(y) -> any {
        return mid + lean * (1 - y / h) + 16 * math.sin(y / h * 7 + seed);
    }
    def twig(x, y, sd, long, thick, deep, rise) -> any {
        limb = [
            (x, y),
            (x + sd * long * 0.36, y - long * rise * 0.1),
            (x + sd * long * 0.7, y - long * rise * 0.46),
            (x + sd * long, y - long * rise * r.uniform(0.6, 1.0)),
        ];
        if deep {
            line = curve(limb, False, 12);
            for q in range(3 if deep == 2 else 2) {
                u = r.uniform(0.38, 0.88);
                `by: any;
                (bx, `by) = line[`int(u * (len(line) - 1))];
                twig(
                    bx,
                    `by,
                    sd if r.random() < 0.75 else -sd,
                    long * (1.05 - u) * r.uniform(0.6, 1.0),
                    thick * (1.0 - u) * 0.9,
                    deep - 1,
                    rise * r.choice([-0.5, 0.9, 1.4]),
                );
            }
        }
        s.solid(
            stroke(limb, thick, (1, 0.04), 14),
            pal,
            stuff="bark",
            path=curve(limb, False, 14),
            round_=max(3, thick * 0.42),
            grain=26,
            rough=0.3,
            seed=`int(r.integers(1000000.0)),
            brush=3,
            up=0.4,
            tone=-0.02,
            light=(-0.5, -0.8),
        );
    }
    for n in range(6) {
        y = (0.08 + 0.13 * n + r.uniform(-0.03, 0.03)) * h;
        twig(
            core(y),
            y,
            -1 if n % 2 else 1,
            r.uniform(200, 330),
            r.uniform(34, 58),
            2,
            r.uniform(0.2, 0.9),
        );
    }
    order = sorted(
        range(strands),
        key=(
            lambda (n) -> any { -abs(n - (strands - 1) / 2) + r.uniform(-0.6, 0.6) }
        ) as Callable,
    );
    for n in order {
        t = n / (strands - 1) - 0.5;
        spread = w * 0.98 * t + r.normal() * 16;
        body = w * 0.3 * t;
        pts = [
            (mid + spread * 1.12, h + 30),
            (mid + spread * 0.72, h * 0.93),
            (core(h * 0.8) + mix(spread, body, 0.72), h * 0.8),
            (core(h * 0.6) + body + r.normal() * 12, h * 0.6),
            (core(h * 0.36) + body * 0.7 + r.normal() * 22, h * 0.36),
            (core(h * 0.14) + body * 1.2 + r.normal() * 16, h * 0.14),
            (core(0) + body * 1.7, -40),
        ];
        knot = r.uniform(0.2, 0.8);
        strand(
            s,
            pts,
            r.uniform(84, 142),
            pal,
            seed + n,
            tone=0.05 - 0.3 * (t + 0.5) + r.uniform(-0.05, 0.05),
            taper=(
                lambda (v, k := knot) -> any {
                    1.0 - 0.1 * v + 0.3 * math.exp(-((v - k) / 0.05) ** 2)
                }
            ) as Callable,
        );
    }
    bark: any = [];
    for n in range(150) {
        (t, y) = (r.uniform(-0.5, 0.5), r.uniform(0.0, 0.94) * h);
        long = r.uniform(36, 170);
        def way(v) -> any {
            return core(v) + t * (w * 0.36 + w * 0.62 * smooth(0.72, 1.0, v / h));
        }
        bark.append(
            stroke(
                [
                    (way(y), y),
                    (way(y + long / 2) + r.normal() * 8, y + long / 2),
                    (way(y + long), y + long),
                ],
                r.uniform(3, 11),
                (0.15, 0.15),
            ),
        );
    }
    inked = Sheet(s.w, s.h);
    strokes(
        inked,
        bark,
        [pal[0] * 0.8 if n % 5 < 3 else mix(pal[2], pal[4], 0.45) for n in range(150)],
        3,
    );
    k_ = (inked.a * (s.a > 0.95))[..., None] * 0.85;
    s.rgb = s.rgb * (1 - k_) + inked.rgb * k_;
    if hollow {
        (x, y) = (core(h * 0.6), h * 0.6);
        ring = [
            (x + 62 * math.cos(q) * (1 + 0.16 * math.sin(3 * q)), y + 118 * math.sin(q))
            for q in np.linspace(0, 6.28, 15)[:-1]
        ];
        s.solid(
            curve(ring),
            pal[1:],
            round_=26,
            brush=3,
            rough=0.3,
            seed=seed + 5,
            tone=0.05,
        );
        s.lay(
            fill(
                h,
                s.w,
                curve([(x + (a - x) * 0.68, y + (b_ - y) * 0.76) for (a, b_) in ring]),
            ),
            pal[0] * 0.55,
            5.0,
        );
    }
    for c in range(4) {
        y0 = (0.16 + 0.24 * c + r.uniform(-0.06, 0.06)) * h;
        x0 = core(y0) + r.uniform(-0.2, 0.1) * w * (0.8 + 1.0 * (y0 / h > 0.75));
        for n in range(`int(r.integers(7, 14))) {
            (x, y) = (x0 + r.normal() * 42, y0 + r.normal() * 54);
            if not (0 <= `int(y) < h and 0 <= `int(x) < s.w)
                or s.a[`int(y), `int(x)] < 0.9
            {
                continue;
            }
            (t, ww) = (r.uniform(24, 96), r.uniform(16, 40));
            s.solid(
                curve([
                    (x - ww, y),
                    (x, y - 14),
                    (x + ww, y),
                    (x + ww * 0.7, y + t * 0.5),
                    (x + r.normal() * 5, y + t),
                    (x - ww * 0.8, y + t * 0.45),
                ]),
                moss,
                stuff="moss",
                round_=11,
                seed=seed + 160 + c * 20 + n,
                ragged=6,
                brush=2,
                tone=-0.16,
                up=0.8,
            );
        }
    }
    s.a = np.minimum(s.a, 1);
    s.light_rim(pal[4], 0.55, (-1, -0.2), 5);
    (parts, count) = nd.label(s.a > 0.05);
    s.a[(parts > 0)
        & (
            parts != 1 + `int(np.argmax(nd.sum(s.a > 0.05, parts, range(1, count + 1))))
        )] = 0;
    faded(s);
    s.save(f"back/{name}");
}

impl arch(kind, name, seed, w := 1400, h := 900, broken := False) -> any {
    pal = [hexc(c) for c in KINDS[kind]["rock"]];
    moss = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    s = Sheet(w, h);
    for n in range(6) {
        o = (n - 2.5) * 22;
        pts = [
            (w * 0.07 + o, h + 30),
            (w * 0.1 + o * 0.6, h * 0.55),
            (w * 0.27, h * 0.2 + o * 0.7),
            (w * 0.52, h * 0.1 + o + r.normal() * 8),
            (w * 0.76, h * 0.24 + o * 0.7),
            (w * 0.9 + o * 0.5, h * 0.6),
            (w * 0.95 + o, h + 30),
        ];
        strand(
            s,
            pts,
            r.uniform(54, 92),
            pal,
            seed + n,
            tone=-0.03 + r.uniform(-0.07, 0.07),
            taper=(
                lambda (v) -> any { 1.15 - 0.5 * math.sin(math.pi * v) }
            ) as Callable,
        );
    }
    for n in range(22) {
        t = r.uniform(0.2, 0.8);
        line = curve(
            [
                (w * 0.1, h * 0.55),
                (w * 0.27, h * 0.17),
                (w * 0.52, h * 0.06),
                (w * 0.76, h * 0.2),
                (w * 0.9, h * 0.6),
            ],
            False,
            20,
        );
        (x, y) = line[`int(t * (len(line) - 1))];
        y += 6;
        if broken and 0.42 * w < x < 0.88 * w {
            continue;
        }
        s.solid(
            curve([
                (x - r.uniform(34, 80), y + 8),
                (x - 20, y - 14),
                (x + r.uniform(28, 70), y),
                (x + 24, y + r.uniform(20, 60)),
                (x - 14, y + r.uniform(14, 44)),
            ]),
            moss,
            stuff="moss",
            round_=13,
            seed=seed + 40 + n,
            ragged=6,
            brush=2,
            tone=-0.02,
            up=0.8,
        );
    }
    for n in range(0 if broken else 12) {
        x = r.uniform(0.2, 0.8) * w;
        t = r.uniform(80, 300);
        y0 = h * 0.2;
        strokes(
            s,
            [
                stroke(
                    [
                        (x, y0),
                        (x + r.normal() * 12, y0 + t * 0.5),
                        (x + r.normal() * 10, y0 + t),
                    ],
                    5,
                    (1, 0.3),
                ),
            ],
            [moss[1]],
            3,
        );
    }
    faded(s, 0.22);
    if broken {
        xx = np.arange(w)[None, :]
            + noise(h, w, 90, seed + 9, 3) * 60
            + noise(h, w, 9, seed + 10, 2) * 26 * np.sin(np.arange(h) / 9.0)[:, None];
        s.a *= 1 - smooth(w * 0.52, w * 0.523, xx) * smooth(w * 0.76, w * 0.757, xx);
        (parts, count) = nd.label(s.a > 0.1);
        sizes = nd.sum(s.a > 0.1, parts, range(1, count + 1));
        for n in range(count) {
            if sizes[n] < 0.1 * max(sizes) {
                s.a[parts == n + 1] = 0;
            }
        }
    }
    s.save(f"back/{name}");
}

impl hang(kind, name, seed, w := 1100, h := 620, count := 13) -> any {
    pal = [hexc(c) for c in KINDS[kind]["rock"]];
    r = rng(seed);
    s = Sheet(w, h);
    for n in range(count) {
        x = w * (0.05 + 0.9 * n / (count - 1)) + r.normal() * 22;
        t = r.uniform(0.3, 0.98)
            * h
            * (0.55 + 0.45 * math.sin(math.pi * n / (count - 1)));
        strand(
            s,
            [
                (x + r.normal() * 40, -30),
                (x, t * 0.4),
                (x + r.normal() * 28, t * 0.75),
                (x + r.normal() * 34, t),
            ],
            r.uniform(24, 70),
            pal,
            seed + n,
            taper=(1.2, 0.06),
            tone=-0.05 + r.uniform(-0.08, 0.08),
        );
    }
    for n in range(9) {
        (x0, x1) = sorted(r.uniform(0.05, 0.95, 2) * w);
        strand(
            s,
            [(x0, -20), ((x0 + x1) / 2, r.uniform(40, 170)), (x1, -20)],
            r.uniform(20, 46),
            pal,
            seed + 40 + n,
            taper=(1, 1),
            tone=0.0,
        );
    }
    s.save(f"back/{name}");
}

impl crag(kind, name, seed, w := 1200, h := 760) -> any {
    pal = [hexc(c) for c in KINDS[kind]["rock"]];
    if kind == "kiln" {
        pal = [mix(c, hexc("#241c2c"), 0.5) for c in pal];
    }
    moss = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    s = Sheet(w, h);
    spots = [(r.uniform(0.08, 0.92) * w, r.uniform(0.32, 1.0)) for _ in range(17)];
    spots.sort(
        key=(lambda (v) -> any { -v[1] * math.sin(math.pi * v[0] / w) }) as Callable
    );
    for (n, (x, t)) in enumerate(spots) {
        tall = t * h * math.sin(math.pi * min(0.97, max(0.03, x / w))) ** 0.7;
        wide = r.uniform(80, 190);
        pts = [
            (x - wide * 0.6, h + 20),
            (x - wide * 0.5, h - tall * 0.6),
            (x - wide * 0.36, h - tall * 0.93),
            (x + r.normal() * 14, h - tall),
            (x + wide * 0.4, h - tall * 0.9),
            (x + wide * 0.52, h - tall * 0.5),
            (x + wide * 0.64, h + 20),
        ];
        s.solid(
            curve(pts, steps=5),
            pal,
            round_=34,
            grain=40,
            rough=0.8,
            seed=seed + n,
            brush=6,
            up=0.45,
            tone=-0.1 + r.uniform(-0.07, 0.05),
        );
        if kind == "kiln" {
            continue;
        }
        s.solid(
            curve([
                (x - wide * 0.42, h - tall * 0.9),
                (x, h - tall * 1.02),
                (x + wide * 0.44, h - tall * 0.87),
                (x + wide * 0.2, h - tall * 0.78),
                (x - wide * 0.12, h - tall * 0.8),
            ]),
            moss,
            stuff="moss",
            round_=14,
            ragged=7,
            seed=seed + 50 + n,
            brush=3,
            tone=-0.1,
            up=0.8,
        );
    }
    faded(s);
    s.save(f"back/{name}");
}

impl stump(name, seed, w := 900, h := 640) -> any {
    pal = [hexc(c) for c in KINDS["root"]["rock"]];
    moss = [hexc(c) for c in KINDS["root"]["moss"]];
    shelf = [hexc(c) for c in ("#123a4a", "#2a7a8c", "#6cc6cc", "#c6f4ea")];
    r = rng(seed);
    s = Sheet(w, h);
    for n in range(8) {
        t = n / 7 - 0.5;
        foot = w / 2 + t * w * 0.92;
        strand(
            s,
            [
                (foot, h + 20),
                (w / 2 + t * w * 0.5, h * 0.8),
                (w / 2 + t * 260, h * 0.52),
                (
                    w / 2 + t * 280 + r.normal() * 14,
                    h * (0.3 - 0.18 * abs(math.sin(n * 2.3))),
                ),
            ],
            r.uniform(74, 120),
            pal,
            seed + n,
            taper=(0.95, 0.04),
            tone=-0.05 - 0.1 * abs(t) + r.uniform(-0.04, 0.05),
        );
    }
    for n in range(40) {
        t = r.uniform(-0.45, 0.45);
        y = r.uniform(0.32, 0.8) * h;
        x = w / 2 + t * 270 * (1 + max(0, y / h - 0.5) * 2);
        strokes(
            s,
            [
                stroke(
                    [(x, y), (x + t * 18, y + 50), (x + t * 60, y + 105)],
                    r.uniform(3, 8),
                    (0.2, 0.2),
                ),
            ],
            [pal[0] if n % 3 else pal[3]],
            3,
        );
    }
    for (n, (x, y, ww)) in enumerate([
        (330, 330, 70),
        (352, 392, 92),
        (322, 452, 60),
        (572, 300, 64),
        (556, 366, 84),
    ]) {
        o = curve([
            (x - ww, y),
            (x - ww * 0.4, y - 20),
            (x + ww * 0.5, y - 18),
            (x + ww, y + 2),
            (x + ww * 0.3, y + 17),
            (x - ww * 0.5, y + 16),
        ]);
        s.solid(o, shelf, stuff="flesh", round_=12, brush=2, rough=0.1, up=0.7, seed=n);
        s.glow = np.maximum(s.glow, fill(h, w, o) * 0.18);
    }
    for n in range(12) {
        (x, y) = (w / 2 + r.uniform(-210, 210), h * r.uniform(0.6, 0.84));
        s.solid(
            curve([
                (x - 40, y),
                (x, y - 18),
                (x + 44, y + 2),
                (x + 20, y + 34),
                (x - 24, y + 28),
            ]),
            moss,
            stuff="moss",
            round_=12,
            ragged=6,
            seed=seed + 40 + n,
            brush=2,
            up=0.8,
            tone=-0.1,
        );
    }
    faded(s);
    s.save(f"back/{name}", glow=True);
}

impl statue(name, seed, kind := "root", w := 640, h := 1100) -> any {
    pal = [hexc(c) for c in KINDS[kind]["rock"]];
    moss = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    s = Sheet(w, h);
    s.solid(
        curve([
            (320, 250),
            (420, 330),
            (470, 560),
            (520, 860),
            (560, h + 20),
            (90, h + 20),
            (130, 860),
            (170, 560),
            (224, 330),
        ]),
        pal,
        round_=120,
        grain=80,
        rough=0.25,
        seed=seed,
        brush=5,
        up=0.3,
    );
    for (k, (x0, x1)) in enumerate([
        (250, 150),
        (284, 240),
        (330, 330),
        (370, 420),
        (400, 505),
    ]) {
        strokes(
            s,
            [stroke([(x0, 380), ((x0 + x1) / 2 + 8, 680), (x1, h)], 20, (0.3, 1))],
            [pal[0]],
            5,
        );
        strokes(
            s,
            [
                stroke(
                    [(x0 - 14, 390), ((x0 + x1) / 2 - 8, 680), (x1 - 20, h)],
                    8,
                    (0.3, 1),
                ),
            ],
            [pal[3]],
            6,
        );
    }
    s.solid(
        curve([
            (320, 70),
            (410, 130),
            (436, 250),
            (400, 350),
            (320, 382),
            (240, 350),
            (204, 250),
            (230, 130),
        ]),
        pal,
        round_=80,
        grain=50,
        rough=0.2,
        seed=seed + 1,
        brush=4,
        up=0.35,
        tone=0.03,
    );
    s.lay(
        fill(
            h,
            w,
            curve([
                (320, 150),
                (382, 196),
                (394, 268),
                (364, 336),
                (320, 352),
                (276, 336),
                (246, 268),
                (258, 196),
            ]),
        ),
        pal[0] * 0.8,
        6.0,
    );
    for x in (292, 350) {
        s.solid(
            curve([
                (x + 15 * math.cos(a), 262 + 27 * math.sin(a))
                for a in np.linspace(0, 6.28, 12)[:-1]
            ]),
            [pal[2], pal[3], pal[4]],
            round_=8,
            brush=1,
            rough=0,
            tone=-0.06,
        );
    }
    s.solid(
        curve([(320, 4), (346, 58), (338, 92), (302, 92), (294, 58)]),
        pal,
        round_=16,
        seed=seed + 2,
        brush=2,
        tone=0.05,
    );
    s.solid(
        stroke([(400, 420), (500, 520), (470, 640)], 64, (1, 0.7)),
        pal,
        round_=26,
        seed=seed + 3,
        brush=3,
        tone=0.05,
    );
    s.solid(
        stroke([(236, 420), (170, 540), (300, 640), (440, 650)], 60, (1, 0.7)),
        pal,
        round_=26,
        seed=seed + 4,
        brush=3,
        tone=0.02,
    );
    iron = [hexc(c) for c in ("#0b0c12", "#1c1f2a", "#383c4a", "#6a6f80")];
    s.solid(
        curve([(456, 660), (516, 690), (520, 800), (456, 826), (392, 800), (396, 690)]),
        iron,
        stuff="metal",
        round_=20,
        brush=2,
        rough=0.1,
    );
    for x in (418, 456, 494) {
        s.lay(
            fill(
                h,
                w,
                np.array(
                    [(x - 12, 704), (x + 12, 704), (x + 12, 790), (x - 12, 790)], `float
                ),
            ),
            iron[0] * 0.6,
        );
    }
    for (a, b_, c) in [
        ((250, 420), (300, 560), (270, 760)),
        ((420, 700), (380, 860), (440, 1010)),
        ((372, 130), (352, 190), (376, 240)),
    ] {
        strokes(s, [stroke([a, b_, c], 9, (0.4, 0.3))], [pal[0] * 0.7], 2);
    }
    for (x, y, ww) in [
        (320, 92, 70),
        (246, 120, 40),
        (182, 556, 46),
        (232, 404, 50),
        (420, 412, 56),
        (478, 590, 44),
        (150, 860, 54),
        (510, 850, 50),
    ] {
        s.solid(
            curve([
                (x - ww, y + 6),
                (x - ww * 0.3, y - 14),
                (x + ww * 0.6, y - 10),
                (x + ww, y + 8),
                (x + ww * 0.5, y + 34),
                (x + ww * 0.1, y + 62),
                (x - ww * 0.5, y + 28),
            ]),
            moss,
            stuff="moss",
            round_=13,
            ragged=6,
            seed=`int(x + y),
            brush=2,
            up=0.8,
            tone=-0.06,
        );
    }
    faded(s);
    s.save(f"back/{name}");
}

impl greatbell(name, seed, w := 1100, h := 820) -> any {
    pal = [hexc(c) for c in ("#0a1024", "#1c2f50", "#3a5a78", "#7a94a0", "#d0dcc8")];
    moss = [hexc(c) for c in KINDS["drown"]["moss"]];
    s = Sheet(w, h);
    t = -0.36;
    def at(x, y) -> any {
        return (
            w * 0.5 + x * math.cos(t) - y * math.sin(t),
            h * 0.6 + x * math.sin(t) + y * math.cos(t),
        );
    }
    s.solid(
        curve([
            at(*p)
            for p in [
                (0, -420),
                (110, -390),
                (180, -280),
                (210, -90),
                (270, 90),
                (390, 220),
                (0, 270),
                (-390, 220),
                (-270, 90),
                (-210, -90),
                (-180, -280),
                (-110, -390),
            ]
        ]),
        pal,
        stuff="metal",
        round_=150,
        grain=90,
        rough=0.15,
        seed=seed,
        brush=5,
        up=0.3,
    );
    s.solid(
        curve([
            at(48 * math.cos(a), -446 + 44 * math.sin(a))
            for a in np.linspace(0, 6.28, 14)[:-1]
        ]),
        pal,
        stuff="metal",
        round_=18,
        brush=2,
        tone=0.05,
    );
    for (y, d, ww) in (
        (-250, 188, 18),
        (-216, 194, 9),
        (60, 262, 16),
        (96, 276, 9),
        (196, 372, 22),
    ) {
        strokes(
            s, [stroke([at(-d, y), at(0, y + 40), at(d, y)], ww, (1, 1))], [pal[3]], 8
        );
        strokes(
            s,
            [
                stroke(
                    [at(-d, y + ww), at(0, y + 40 + ww), at(d, y + ww)],
                    ww * 0.6,
                    (1, 1),
                ),
            ],
            [pal[0]],
            4,
        );
    }
    for k in range(5) {
        x = (k - 2) * 84;
        s.solid(
            curve([
                at(x + 22 * math.cos(a), -60 + 34 - abs(x) * 0.08 + 40 * math.sin(a))
                for a in np.linspace(0, 6.28, 12)[:-1]
            ]),
            pal,
            round_=9,
            brush=1,
            rough=0.1,
            tone=0.06,
        );
    }
    s.lay(
        fill(
            h,
            w,
            np.array(
                [
                    at(60, 262),
                    at(92, 150),
                    at(58, 60),
                    at(110, -40),
                    at(84, -120),
                    at(122, -40),
                    at(84, 64),
                    at(130, 160),
                    at(128, 256),
                ],
                `float,
            ),
        ),
        pal[0] * 0.6,
        2.0,
    );
    for (x, y, ww) in [
        (-120, -380, 60),
        (40, -420, 50),
        (-210, -110, 60),
        (-300, 140, 70),
        (200, -60, 44),
    ] {
        (px, py) = at(x, y);
        s.solid(
            curve([
                (px - ww, py + 6),
                (px - ww * 0.3, py - 14),
                (px + ww * 0.6, py - 10),
                (px + ww, py + 8),
                (px + ww * 0.4, py + 38),
                (px, py + 74),
                (px - ww * 0.5, py + 30),
            ]),
            moss,
            stuff="moss",
            round_=13,
            ragged=6,
            seed=`int(x + y + 900),
            brush=2,
            up=0.8,
            tone=-0.06,
        );
    }
    faded(s);
    s.save(f"back/{name}");
}

impl far(kind, seed, w := 2048, h := 1152) -> any {
    f = {k: hexc(v) for (k, v) in FAR[kind].items()};
    (yy, xx) = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None];
    n = noise(h, w, 420, seed, 4);
    base = ramp(
        np.clip(
            0.18
                + 0.62
                    * np.exp(-(((xx - 0.52) / 0.34) ** 2 + ((yy - 0.36) / 0.36) ** 2))
                + n * 0.1,
            0,
            1,
        ),
        [
            f["deep"],
            mix(f["deep"], f["mid"], 0.6),
            f["mid"],
            mix(f["mid"], f["glow"], 0.55),
            f["glow"],
        ],
    );
    r = rng(seed + 1);
    for depth in range(5) {
        t = depth / 4;
        col = mix(mix(f["mid"], f["glow"], 0.42 - 0.3 * t), f["deep"], 0.15 + 0.5 * t);
        m = np.zeros((h, w));
        for q in range(4 + depth * 2) {
            x = r.uniform(-0.05, 1.05) * w;
            wide = r.uniform(36, 80) * (0.6 + t);
            o = stroke(
                [
                    (x, h + 40),
                    (x + r.normal() * 40, h * 0.6),
                    (x + r.normal() * 70, h * 0.25),
                    (x + r.normal() * 120, -60),
                ],
                wide,
                (1.5, 0.8),
            );
            m = np.maximum(m, fill(h, w, o));
            for z in range(3) {
                y = r.uniform(0.05, 0.7) * h;
                sd = r.choice([-1, 1]);
                m = np.maximum(
                    m,
                    fill(
                        h,
                        w,
                        stroke(
                            [
                                (x, y + 60),
                                (x + sd * 80, y),
                                (x + sd * r.uniform(150, 320), y - r.uniform(-60, 120)),
                            ],
                            wide * 0.4,
                            (1, 0.1),
                        ),
                    ),
                );
            }
        }
        ground = h * (0.98 - 0.1 * (4 - depth) * 0.6)
            + noise(1, w, 260, seed + depth + 5, 4)[0] * 46;
        m = np.maximum(m, (np.arange(h)[:, None] > ground[None]).astype(`float));
        m = nd.gaussian_filter(m, 7 - depth * 1.1);
        haze = np.clip(0.55 + 0.45 * t + (yy - 0.6) * 0.35, 0.2, 1);
        base = base * (1 - (m * haze)[..., None]) + col * (m * haze)[..., None];
    }
    low_ = smooth(0.5, 0.86, yy)[..., None] if np.ndim(yy) == 2 else 0;
    base = base * (1 - low_) + mix(f["mid"], f["deep"], 0.38) * low_;
    glow = np.exp(-(((xx - 0.52) / 0.2) ** 2 + ((yy - 0.3) / 0.22) ** 2));
    base = np.clip(base + f["warm"] * 0.22 * glow[..., None], 0, 1);
    s = Sheet(w, h);
    (s.rgb, s.a) = (kuwahara(base, 6), np.ones((h, w)));
    s.save(f"back/{kind}_far", normal=False);
}

impl faded(s, share := 0.16) -> any {
    yy = np.arange(s.h)[:, None] / s.h;
    s.a = s.a * (1 - smooth(1 - share, 0.995, yy));
    return s;
}

impl light -> any {
    (h, w) = (1024, 420);
    (yy, xx) = np.mgrid[0:h, 0:w];
    x = (xx / w - 0.5) / (0.16 + 0.3 * yy / h);
    n = noise(1, w, 34, 5, 3)[0];
    beam = np.exp(-x * x * 1.6)
        * (0.72 + 0.5 * n[None])
        * smooth(0, 0.12, yy / h)
        * (1 - smooth(0.35, 1.0, yy / h));
    beam *= smooth(0, 0.16, xx / w) * smooth(0, 0.16, 1 - xx / w);
    white = np.ones((h, w, 3));
    save_rgba(os.path.join(OUT, "fx/ray.png"), white, np.clip(beam, 0, 1) * 0.9);
    n_ = 256;
    (yy, xx) = np.mgrid[0:n_, 0:n_] / (n_ / 2) - 1 + 1 / n_;
    d = np.sqrt(xx * xx + yy * yy);
    save_rgba(
        os.path.join(OUT, "fx/glow.png"),
        np.ones((n_, n_, 3)),
        np.clip(1 - d, 0, 1) ** 2.2,
    );
    save_rgba(
        os.path.join(OUT, "fx/spark.png"),
        np.ones((n_, n_, 3)),
        np.clip(np.exp(-d * d * 26) + 0.35 * np.clip(1 - d, 0, 1) ** 3, 0, 1),
    );
    (h, w) = (512, 1024);
    n = noise(h, w, 190, 9, 5);
    (yy, xx) = np.mgrid[0:h, 0:w];
    e = np.sin(np.pi * xx / w) ** 0.8 * np.sin(np.pi * yy / h) ** 1.3;
    save_rgba(
        os.path.join(OUT, "fx/fog.png"),
        np.ones((h, w, 3)),
        np.clip(e * (0.5 + n * 0.55), 0, 1) * 0.85,
    );
    h = w = 256;
    n = noise(h, w, 60, 12, 5);
    (yy, xx) = np.mgrid[0:h, 0:w] / (h / 2) - 1;
    d = np.sqrt(xx * xx + yy * yy);
    save_rgba(
        os.path.join(OUT, "fx/puff.png"),
        np.ones((h, w, 3)),
        smooth(1.0, 0.15, d + n * 0.38),
    );
    (h, w) = (128, 512);
    (yy, xx) = np.mgrid[0:h, 0:w];
    v = yy / h;
    prof = smooth(0.0, 0.1, v) * (1 - smooth(0.1, 1.0, v)) ** 0.7;
    n = noise(h, w, 26, 4, 3, stretch=(6, 0.7));
    save_rgba(
        os.path.join(OUT, "fx/slash.png"),
        np.ones((h, w, 3)),
        np.clip(prof * (0.8 + 0.4 * n), 0, 1),
    );
}

impl pillar(name, seed, w := 460, h := 1500) -> any {
    pal = [hexc(c) for c in KINDS["drown"]["rock"]];
    moss = [hexc(c) for c in KINDS["drown"]["moss"]];
    r = rng(seed);
    s = Sheet(w, h);
    cx = w / 2;
    s.solid(
        np.array(
            [(cx - 84, h + 10), (cx - 78, 90), (cx + 78, 90), (cx + 84, h + 10)], `float
        ),
        pal,
        light=(-0.8, -0.3),
        round_=78,
        grain=60,
        rough=0.12,
        seed=seed,
        brush=4,
        up=0.1,
        tone=-0.04,
    );
    for k in range(6) {
        x = cx - 62 + k * 25;
        strokes(s, [stroke([(x, h), (x, 100)], 7, (1, 1))], [pal[0]], 2);
        strokes(
            s,
            [stroke([(x + 6, h), (x + 6, 100)], 4, (1, 1))],
            [mix(pal[2], pal[3], 0.5 - 0.08 * k)],
            5,
        );
    }
    for (y, ww, hh) in [
        (20, 150, 34),
        (54, 124, 26),
        (80, 100, 22),
        (h * 0.52, 98, 26),
        (h - 60, 118, 46),
        (h - 20, 146, 44),
    ] {
        s.solid(
            np.array(
                [
                    (cx - ww, y),
                    (cx + ww, y),
                    (cx + ww * 0.94, y + hh),
                    (cx - ww * 0.94, y + hh),
                ],
                `float,
            ),
            pal,
            light=(-0.7, -0.6),
            round_=16,
            grain=30,
            rough=0.12,
            seed=`int(y),
            brush=3,
            up=0.5,
            tone=0.05,
        );
    }
    shaft = s.a > 0.5;
    for n in range(9) {
        y = r.uniform(0.06, 0.96) * h;
        x = cx + r.choice([-1, 1]) * r.uniform(34, 72);
        for q in range(3) {
            t = r.uniform(30, 110);
            strokes(
                s,
                [
                    stroke(
                        [
                            (x + q * 13 - 12, y + 10),
                            (x + q * 13 - 12 + r.normal() * 6, y + t * 0.6),
                            (x + q * 13 - 12 + r.normal() * 8, y + t),
                        ],
                        5,
                        (1, 0.2),
                    ),
                ],
                [moss[1]],
                3,
            );
        }
        s.solid(
            curve([
                (x - r.uniform(20, 46), y),
                (x - 8, y - 14),
                (x + r.uniform(18, 44), y + 2),
                (x + 12, y + r.uniform(20, 70)),
                (x - 14, y + r.uniform(18, 50)),
            ]),
            moss,
            stuff="moss",
            round_=10,
            seed=seed + 60 + n,
            ragged=6,
            brush=2,
            tone=-0.14,
            up=0.7,
        );
    }
    s.a *= nd.binary_dilation(shaft, iterations=24);
    faded(s, 0.36);
    s.save(f"back/{name}");
}

impl nave(name, seed, w := 1400, h := 960) -> any {
    pal = [hexc(c) for c in KINDS["drown"]["rock"]];
    brass = [hexc(c) for c in ("#0f1830", "#1f3a5c", "#3e7290", "#7fc0c0", "#d0f4ea")];
    r = rng(seed);
    s = Sheet(w, h);
    def pointed(inset) -> any {
        a = w * 0.5 - inset;
        out = [(w * 0.5 - a, h + 30), (w * 0.5 - a, h * 0.52)];
        for t in np.linspace(0, 1, 9)[1:] {
            q = t * math.pi / 2;
            out.append((
                w * 0.5 - a * math.cos(q) ** 0.72,
                h * 0.52 - (h * 0.5 - inset * 0.8) * math.sin(q),
            ));
        }
        return out;
    }
    for (n, (inset, wide, tone)) in enumerate([
        (70, 116, -0.05),
        (128, 50, 0.04),
        (166, 24, -0.12),
    ]) {
        left = pointed(inset);
        right = [(w - x, y) for (x, y) in left][::-1];
        s.solid(
            stroke(left + right[1:], wide, (1, 1), 8),
            pal,
            light=(-0.7, -0.5),
            round_=wide * 0.4,
            grain=34,
            rough=0.14,
            seed=seed + n,
            brush=4,
            up=0.15,
            tone=tone,
        );
    }
    for y in np.linspace(h * 0.56, h * 0.96, 5) {
        for x in (70, w - 70) {
            s.solid(
                np.array(
                    [(x - 66, y), (x + 66, y), (x + 62, y + 16), (x - 62, y + 16)],
                    `float,
                ),
                pal,
                round_=7,
                brush=2,
                rough=0.1,
                tone=0.04,
            );
        }
    }
    (x, y) = (w * 0.5, h * 0.3);
    strokes(s, [stroke([(x, h * 0.05), (x, y - 60)], 9, (1, 1))], [pal[1]], 3);
    s.solid(
        curve([
            (x, y - 74),
            (x + 40, y - 56),
            (x + 66, y + 20),
            (x + 112, y + 100),
            (x + 118, y + 122),
            (x, y + 138),
            (x - 118, y + 122),
            (x - 112, y + 100),
            (x - 66, y + 20),
            (x - 40, y - 56),
        ]),
        brass,
        stuff="metal",
        round_=66,
        grain=40,
        rough=0.1,
        brush=3,
        up=0.3,
        seed=4,
    );
    strokes(
        s,
        [stroke([(x - 114, y + 104), (x, y + 122), (x + 114, y + 104)], 9, (1, 1))],
        [brass[3]],
        6,
    );
    for n in range(18) {
        t = r.uniform(0, 1);
        px = 70 + r.normal() * 30 if t < 0.5 else w - 70 + r.normal() * 30;
        py = r.uniform(0.4, 0.98) * h;
        s.solid(
            curve([
                (px - r.uniform(24, 50), py),
                (px, py - 14),
                (px + r.uniform(24, 50), py),
                (px + 14, py + r.uniform(24, 90)),
                (px - 12, py + r.uniform(20, 60)),
            ]),
            [hexc(c) for c in KINDS["drown"]["moss"]],
            round_=10,
            ragged=6,
            seed=seed + 50 + n,
            brush=2,
            tone=-0.12,
            up=0.7,
        );
    }
    faded(s);
    s.save(f"back/{name}");
}

impl pipes(name, seed, w := 1200, h := 1000, ruin := False) -> any {
    pal = [hexc(c) for c in ("#0a1226", "#17294a", "#2c4d78", "#5b8cae", "#a8dce0")];
    s = Sheet(w, h);
    r = rng(seed);
    n = 15;
    for k in sorted(range(n), key=(lambda (k) -> any { abs(k - n / 2) }) as Callable) {
        x = 60 + k * (w - 120) / (n - 1);
        tall = h
            * (0.42 + 0.5 * abs(math.sin((k + 0.5) / n * math.pi * 1.5)))
            * r.uniform(0.92, 1.04);
        wd = 34.0;
        lean = 0.0;
        if ruin {
            if k in (3, 4, 9) {
                continue;
            }
            wd = r.uniform(24, 58);
            tall *= r.uniform(0.35, 1.05);
            lean = r.normal() * 70 if k % 3 == 2 else r.normal() * 8;
        }
        top = h - tall + 30;
        tone = r.uniform(-0.06, 0.05);
        snapped = ruin and k % 2 == 0;
        crown = [(x - wd + lean, top), (x + wd + lean, top)]
            if not snapped
            else [
                (
                    x - wd + lean + 2 * wd * q / 9,
                    top
                        + (0.2 + 0.8 * q / 9 if k % 4 else 1.0 - 0.8 * q / 9) * wd * 1.5
                        + r.uniform(-15, 15),
                )
                for q in range(10)
            ];
        s.solid(
            np.array([(x - wd, h + 10)] + crown + [(x + wd, h + 10)], `float),
            pal,
            light=(-0.9, -0.2),
            round_=33,
            grain=50,
            rough=0.05,
            seed=k,
            brush=3,
            up=0.2,
            tone=tone,
        );
        if not snapped {
            s.solid(
                curve([
                    (x + lean + (wd + 5) * math.cos(a), top + 13 * math.sin(a))
                    for a in np.linspace(0, 6.28, 12)[:-1]
                ]),
                pal,
                round_=8,
                brush=1,
                rough=0,
                tone=0.12,
            );
            s.lay(
                fill(
                    h,
                    w,
                    curve([
                        (x + lean + wd * 0.8 * math.cos(a), top + 8 * math.sin(a))
                        for a in np.linspace(0, 6.28, 12)[:-1]
                    ]),
                ),
                pal[0],
            );
        }
        for y in (0.45, 0.7) {
            if ruin {
                yy = top + tall * y;
                s.solid(
                    np.array(
                        [
                            (x - wd - 5 + lean * (1 - y), yy),
                            (x + wd + 5 + lean * (1 - y), yy),
                            (x + wd + 5 + lean * (1 - y), yy + 17),
                            (x - wd - 5 + lean * (1 - y), yy + 17),
                        ],
                        `float,
                    ),
                    pal,
                    round_=7,
                    brush=1,
                    rough=0,
                    tone=0.08,
                );
            }
        }
    }
    if ruin {
        s.solid(
            np.array(
                [(180, h - 210), (640, h - 120), (632, h - 84), (172, h - 172)], `float
            ),
            pal,
            round_=14,
            brush=3,
            rough=0.2,
            tone=-0.02,
        );
    } else {
        for y in (h - 120, h - 380) {
            s.solid(
                np.array(
                    [(10, y), (w - 10, y), (w - 10, y + 34), (10, y + 34)], `float
                ),
                pal,
                round_=14,
                brush=3,
                rough=0.1,
                tone=-0.02,
            );
        }
    }
    faded(s);
    s.save(f"back/{name}");
}

impl chimney(name, seed, w := 520, h := 1500) -> any {
    pal = [hexc(c) for c in KINDS["kiln"]["rock"]];
    iron = [hexc(c) for c in ("#0d090c", "#241a1c", "#46343a", "#7a5f5c", "#c09a80")];
    r = rng(seed);
    s = Sheet(w, h);
    cx = w / 2;
    f = (lambda (y) -> any { 96 + 74 * (y / h) ** 1.4 }) as Callable;
    s.solid(
        np.array(
            [
                (cx - f(0), 60),
                (cx + f(0), 60),
                (cx + f(h), h + 10),
                (cx - f(h), h + 10),
            ],
            `float,
        ),
        pal,
        light=(-0.9, -0.2),
        round_=90,
        grain=70,
        rough=0.1,
        seed=seed,
        brush=3,
        up=0.05,
        tone=-0.02,
    );
    rows = `int(h / 30);
    (outs, cols) = ([], []);
    for j in range(rows) {
        y = 60 + j * 30;
        outs.append(
            np.array(
                [
                    (cx - f(y), y),
                    (cx + f(y), y),
                    (cx + f(y), y + 4),
                    (cx - f(y), y + 4),
                ],
                `float,
            ),
        );
        cols.append(pal[0]);
        for i in range(8) {
            x = cx - f(y) + (i + (0.5 if j % 2 else 0)) * f(y) * 2 / 7.5;
            if x < cx + f(y) - 4 {
                outs.append(
                    np.array([(x, y), (x + 4, y), (x + 4, y + 30), (x, y + 30)], `float)
                );
                cols.append(pal[0]);
            }
        }
    }
    strokes(s, outs, cols, 2);
    s.a = s.a * 1.0;
    for y in (60, h * 0.3, h * 0.62, h * 0.9) {
        ww = f(y) + 16;
        s.solid(
            np.array(
                [(cx - ww, y), (cx + ww, y), (cx + ww, y + 40), (cx - ww, y + 40)],
                `float,
            ),
            iron,
            stuff="metal",
            light=(-0.8, -0.4),
            round_=16,
            brush=2,
            rough=0.1,
        );
        for k in range(7) {
            s.solid(
                curve([
                    (
                        cx - ww + 16 + k * (ww * 2 - 32) / 6 + 7 * math.cos(a),
                        y + 20 + 7 * math.sin(a),
                    )
                    for a in np.linspace(0, 6.28, 8)[:-1]
                ]),
                iron,
                stuff="metal",
                round_=5,
                brush=0,
                rough=0,
                tone=0.16,
            );
        }
    }
    for y in (h * 0.45, h * 0.77) {
        o = curve(
            [
                (cx - 42, y + 60),
                (cx - 42, y + 10),
                (cx, y - 34),
                (cx + 42, y + 10),
                (cx + 42, y + 60),
            ],
            steps=6,
        );
        s.solid(o, iron, stuff="metal", round_=9, brush=1, rough=0);
        o2 = curve(
            [
                (cx - 31, y + 52),
                (cx - 31, y + 12),
                (cx, y - 22),
                (cx + 31, y + 12),
                (cx + 31, y + 52),
            ],
            steps=6,
        );
        m = fill(h, w, o2);
        yy = np.arange(h)[:, None];
        s.lay(
            m,
            ramp(
                np.clip(1 - np.abs(yy - y - 40) / 80, 0, 1) * np.ones((h, w)),
                [hexc("#7a1c08"), hexc("#ff6a1c"), hexc("#ffd070")],
            ),
            2.0,
            0.95,
        );
        soft = nd.gaussian_filter(m, 26) * s.a;
        s.tint(hexc("#ff6a24"), 0.7, soft * (1 - m));
        s.glow = np.maximum(s.glow, soft * 0.7);
        for k in range(3) {
            strokes(
                s,
                [
                    stroke(
                        [(cx - 16 + k * 16, y - 20), (cx - 16 + k * 16, y + 56)],
                        6,
                        (1, 1),
                    ),
                ],
                [iron[0]],
                5,
            );
        }
    }
    faded(s, 0.4);
    s.save(f"back/{name}", glow=True);
}

impl furnace(name, seed, w := 1400, h := 980) -> any {
    pal = [hexc(c) for c in KINDS["kiln"]["rock"]];
    iron = [hexc(c) for c in ("#0d090c", "#241a1c", "#46343a", "#7a5f5c", "#c09a80")];
    s = Sheet(w, h);
    (cx, r_out, r_in) = (w / 2, 600, 440);
    cy = h * 0.72;
    s.solid(
        np.concatenate([
            [(cx - r_out - 14, h + 20)],
            [
                (cx + math.cos(a) * r_out, cy + math.sin(a) * r_out * 0.98)
                for a in np.linspace(math.pi, 2 * math.pi, 30)
            ],
            [(cx + r_out + 14, h + 20)],
        ]),
        pal,
        light=(-0.6, -0.7),
        round_=60,
        grain=80,
        rough=0.2,
        seed=seed,
        brush=5,
        up=0.3,
        tone=-0.1,
    );
    n = 25;
    for k in range(n) {
        (a0, a1) = (math.pi * (1 + k / n) + 0.008, math.pi * (1 + (k + 1) / n) - 0.008);
        o = np.array([
            (cx + math.cos(a0) * r_in, cy + math.sin(a0) * r_in),
            (cx + math.cos(a1) * r_in, cy + math.sin(a1) * r_in),
            (cx + math.cos(a1) * (r_in + 112), cy + math.sin(a1) * (r_in + 112)),
            (cx + math.cos(a0) * (r_in + 112), cy + math.sin(a0) * (r_in + 112)),
        ]);
        s.solid(
            o,
            pal,
            round_=16,
            grain=22,
            rough=0.25,
            seed=k,
            brush=3,
            up=0.25,
            tone=0.04 + (k * 37 % 7 - 3) * 0.016,
        );
    }
    mouth = np.concatenate([
        [(cx - r_in, h + 20)],
        [
            (cx + math.cos(a) * r_in, cy + math.sin(a) * r_in)
            for a in np.linspace(math.pi, 2 * math.pi, 40)
        ],
        [(cx + r_in, h + 20)],
    ]);
    m = fill(h, w, mouth);
    (yy, xx) = np.mgrid[0:h, 0:w];
    hot = np.clip((yy - cy + 330) / 560, 0, 1) + noise(h, w, 120, seed, 4) * 0.12;
    s.rgb = np.where(
        (m > 0.5)[..., None],
        ramp(
            hot * 0.9,
            [
                hexc("#140607"),
                hexc("#3c0f0a"),
                hexc("#a02c0c"),
                hexc("#ff7a22"),
                hexc("#ffd880"),
            ],
        ),
        s.rgb,
    );
    s.a = np.maximum(s.a, m);
    s.z = s.z * (1 - m);
    s.glow = np.clip(
        m * hot * 0.95 + nd.gaussian_filter(m, 30) * (1 - m) * 0.45 * s.a, 0, 1
    );
    s.tint(
        hexc("#ff6a24"),
        0.5,
        nd.gaussian_filter(m, 24) * (1 - m) * smooth(cy - 440, h, yy),
    );
    for k in range(9) {
        x = cx - r_in + 50 + k * (2 * r_in - 100) / 8;
        top = cy - math.sqrt(max(0, r_in ** 2 - (x - cx) ** 2)) + 6;
        s.solid(
            np.array(
                [(x - 11, top), (x + 11, top), (x + 11, h + 10), (x - 11, h + 10)],
                `float,
            ),
            iron,
            stuff="metal",
            light=(-0.9, -0.2),
            round_=10,
            brush=1,
            rough=0,
        );
    }
    faded(s);
    s.a = s.a * (1 - smooth(0.8, 0.99, np.arange(h)[:, None] / h));
    s.save(f"back/{name}", glow=True);
}

impl wheel(name, seed, n := 900) -> any {
    iron = [hexc(c) for c in ("#0d090c", "#241a1c", "#46343a", "#7a5f5c", "#c09a80")];
    s = Sheet(n, n);
    c = n / 2;
    teeth = 22;
    pts: any = [];
    for k in range(teeth * 4) {
        a = k / (teeth * 4) * 2 * math.pi;
        rr = 440 if k % 4 in (0, 1) else 392;
        pts.append((c + math.cos(a) * rr, c + math.sin(a) * rr));
    }
    out = fill(n, n, np.array(pts));
    hole = fill(
        n,
        n,
        curve([
            (c + math.cos(a) * 318, c + math.sin(a) * 318)
            for a in np.linspace(0, 6.28, 30)[:-1]
        ]),
    );
    ring = out * (1 - hole);
    s.solid(
        ring,
        iron,
        stuff="metal",
        round_=30,
        grain=40,
        rough=0.15,
        seed=seed,
        brush=3,
        up=0.3,
    );
    for k in range(6) {
        a = k / 6 * 2 * math.pi;
        s.solid(
            stroke(
                [
                    (c + math.cos(a) * 60, c + math.sin(a) * 60),
                    (c + math.cos(a) * 334, c + math.sin(a) * 334),
                ],
                58,
                (1.1, 0.8),
            ),
            iron,
            stuff="metal",
            round_=20,
            brush=2,
            rough=0.12,
            seed=k,
        );
    }
    s.solid(
        curve([
            (c + math.cos(a) * 104, c + math.sin(a) * 104)
            for a in np.linspace(0, 6.28, 20)[:-1]
        ]),
        iron,
        stuff="metal",
        round_=40,
        brush=2,
        rough=0.1,
        tone=0.05,
    );
    s.lay(
        fill(
            n,
            n,
            curve([
                (c + math.cos(a) * 34, c + math.sin(a) * 34)
                for a in np.linspace(0, 6.28, 14)[:-1]
            ]),
        ),
        iron[0],
    );
    s.save(f"back/{name}");
}

impl farther(kind, seed, w := 2048, h := 1152) -> any {
    x: float;
    ww: float;
    f = {k: hexc(v) for (k, v) in FAR[kind].items()};
    (yy, xx) = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None];
    n = noise(h, w, 420, seed, 4);
    low = kind == "kiln";
    cy_ = 0.82 if low else 0.3;
    base = ramp(
        np.clip(
            0.16
                + 0.66 * np.exp(-(((xx - 0.5) / 0.4) ** 2 + ((yy - cy_) / 0.4) ** 2))
                + n * 0.1,
            0,
            1,
        ),
        [
            f["deep"],
            mix(f["deep"], f["mid"], 0.6),
            f["mid"],
            mix(f["mid"], f["glow"], 0.55),
            f["glow"],
        ],
    );
    r = rng(seed + 1);
    for depth in range(4) {
        t = depth / 3;
        col = mix(mix(f["mid"], f["glow"], 0.4 - 0.3 * t), f["deep"], 0.15 + 0.5 * t);
        m = np.zeros((h, w));
        if kind == "drown" {
            step = 190 + depth * 70;
            x = -step * r.uniform(0, 1);
            while x < w + step {
                ww = 13 + depth * 7;
                m = np.maximum(
                    m,
                    fill(
                        h,
                        w,
                        np.array(
                            [(x - ww, h), (x - ww, 0), (x + ww, 0), (x + ww, h)], `float
                        ),
                    ),
                );
                top = h * (0.3 - 0.05 * depth);
                arch_: list[any] = [(x, top + step * 0.5)] + [
                    (
                        x + step * 0.5 - step * 0.5 * math.cos(q) ** 0.7,
                        top + step * 0.5 - step * 0.75 * math.sin(q),
                    )
                    for q in np.linspace(0.05, math.pi / 2, 8)
                ];
                arch_ += [(2 * (x + step / 2) - px, py) for (px, py) in arch_][::-1];
                m = np.maximum(m, fill(h, w, stroke(arch_, ww * 1.1, (1, 1), 4)));
                if r.random() < 0.4 {
                    `by: any;
                    (bx, `by) = (x + step / 2, top + step * 0.3);
                    b = 24 + depth * 10;
                    m = np.maximum(
                        m,
                        fill(
                            h,
                            w,
                            curve([
                                (bx, `by - b),
                                (bx + b * 0.5, `by - b * 0.6),
                                (bx + b, `by + b),
                                (bx - b, `by + b),
                                (bx - b * 0.5, `by - b * 0.6),
                            ]),
                        ),
                    );
                }
                x += step;
            }
        } else {
            for q in range(5 + depth * 2) {
                x = r.uniform(-0.02, 1.02) * w;
                ww = r.uniform(26, 52) * (0.7 + t);
                top = r.uniform(0.02, 0.5) * h;
                m = np.maximum(
                    m,
                    fill(
                        h,
                        w,
                        np.array(
                            [
                                (x - ww * 1.5, h),
                                (x - ww, top),
                                (x + ww, top),
                                (x + ww * 1.5, h),
                            ],
                            `float,
                        ),
                    ),
                );
                m = np.maximum(
                    m,
                    fill(
                        h,
                        w,
                        np.array(
                            [
                                (x - ww * 1.3, top + 20),
                                (x - ww * 1.3, top),
                                (x + ww * 1.3, top),
                                (x + ww * 1.3, top + 20),
                            ],
                            `float,
                        ),
                    ),
                );
                if r.random() < 0.6 {
                    y = r.uniform(0.4, 0.8) * h;
                    m = np.maximum(
                        m,
                        fill(
                            h,
                            w,
                            stroke(
                                [(x, y), (x + 160, y + 6), (x + 330, y - 4)],
                                20 + 8 * depth,
                                (1, 1),
                            ),
                        ),
                    );
                }
            }
            g = fill(
                h,
                w,
                curve([
                    (
                        r.uniform(0.1, 0.9) * w + math.cos(a) * 150,
                        h * 0.62 + math.sin(a) * 150,
                    )
                    for a in np.linspace(0, 6.28, 24)[:-1]
                ]),
            )
                if depth == 1
                else 0;
            m = np.maximum(m, g);
        }
        ground = h * (0.97 - 0.05 * (3 - depth))
            + noise(1, w, 260, seed + depth + 5, 4)[0] * 30;
        m = np.maximum(m, (np.arange(h)[:, None] > ground[None]).astype(`float));
        m = nd.gaussian_filter(m, 6.5 - depth * 1.3);
        haze = np.clip(
            0.55 + 0.42 * t + (0.35 * (0.6 - yy) if low else 0.35 * (yy - 0.6)), 0.2, 1
        );
        base = base * (1 - (m * haze)[..., None]) + col * (m * haze)[..., None];
    }
    if not low {
        low_ = smooth(0.5, 0.86, yy)[..., None] if np.ndim(yy) == 2 else 0;
        base = base * (1 - low_) + mix(f["mid"], f["deep"], 0.45) * low_;
    }
    glow = np.exp(-(((xx - 0.5) / 0.3) ** 2 + ((yy - cy_) / 0.24) ** 2));
    base = np.clip(base + f["warm"] * 0.2 * glow[..., None], 0, 1);
    s = Sheet(w, h);
    (s.rgb, s.a) = (kuwahara(base, 6), np.ones((h, w)));
    s.save(f"back/{kind}_far", normal=False);
}

impl dawn(w := 2048, h := 1152) -> any {
    (yy, xx) = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None];
    n = noise(h, w, 360, 77, 5, stretch=(2.6, 1));
    base = ramp(
        np.clip(1 - yy * 1.25 + n * 0.05, 0, 1),
        [
            hexc("#fff2c8"),
            hexc("#ffd392"),
            hexc("#ffab7e"),
            hexc("#d98aa0"),
            hexc("#7f86c4"),
            hexc("#5570b4"),
        ],
    );
    sun = np.exp(-(((xx - 0.5) * 1.78) ** 2 + (yy - 0.6) ** 2) / 0.01);
    halo = np.exp(-(((xx - 0.5) * 1.78) ** 2 + (yy - 0.6) ** 2) / 0.11);
    base = base
        + hexc("#ffd890") * halo[..., None] * 0.42
        + sun[..., None] * hexc("#fff8e0") * 0.8;
    cloud = smooth(0.18, 0.75, noise(h, w, 260, 78, 5, stretch=(3.4, 0.8)))
        * smooth(0.62, 0.2, yy);
    base = base * (1 - cloud[..., None] * 0.55)
        + hexc("#ffe6cc") * cloud[..., None] * 0.55;
    r = rng(79);
    for (d, (level, amp, col)) in enumerate([
        (0.68, 46, "#e6b896"),
        (0.75, 60, "#b99a92"),
        (0.84, 70, "#7f8a86"),
        (0.93, 60, "#4b6a66"),
    ]) {
        line = h * level + noise(1, w, 300 - d * 40, 81 + d, 4)[0] * amp;
        m = (np.arange(h)[:, None] > line[None]).astype(`float);
        for q in range(14 + d * 10) {
            x = r.uniform(0, w);
            y = line[`int(min(w - 1, x))];
            t = r.uniform(18, 34) * (1 + d * 0.8);
            m = np.maximum(
                m,
                fill(
                    h,
                    w,
                    np.array([
                        (x - t * 0.05, y + 6),
                        (x - t * 0.04, y - t),
                        (x + t * 0.04, y - t),
                        (x + t * 0.05, y + 6),
                    ]),
                ),
            );
            m = np.maximum(
                m,
                fill(
                    h,
                    w,
                    curve(
                        [
                            (
                                x + math.cos(a) * t * r.uniform(0.35, 0.55),
                                y - t * 1.15 + math.sin(a) * t * 0.36,
                            )
                            for a in np.linspace(0, 6.28, 9)[:-1]
                        ],
                        steps=4,
                    ),
                ),
            );
        }
        m = nd.gaussian_filter(m, 1.4);
        base = base * (1 - m[..., None])
            + (
                hexc(col) * (1.1 - 0.25 * (yy - level))[..., None]
                + hexc("#ffcf90") * halo[..., None] * 0.25
            )
                * m[..., None];
    }
    s = Sheet(w, h);
    (s.rgb, s.a) = (kuwahara(np.clip(base, 0, 1), 5), np.ones((h, w)));
    s.save("back/dawn_far", normal=False);
}

impl `own -> any {
    dawn();
    pillar("drown_trunk1", 501);
    pillar("drown_trunk2", 502, 460, 1300);
    nave("drown_arch", 505);
    pipes("drown_crag", 507);
    pipes("drown_crag2", 517, ruin=True);
    greatbell("drown_bell", 519);
    statue("drown_statue", 523, "drown");
    farther("drown", 509);
    chimney("kiln_trunk1", 521);
    chimney("kiln_trunk2", 522, 440, 1350);
    furnace("kiln_arch", 525);
    wheel("kiln_wheel", 527);
    farther("kiln", 529);
}

impl run(want: list[str]) {
    os.makedirs(os.path.join(OUT, "fx"), exist_ok=True);
    if not want or "light" in want {
        light();
    }
    for (n, kind) in enumerate(KINDS) {
        if want and kind not in want {
            continue;
        }
        b = 300 + 60 * n;
        hang(kind, f"{kind}_hang", b + 8);
        if kind == "root" {
            crag(kind, f"{kind}_crag", b + 10);
            stump("root_crag2", b + 13);
            statue("root_statue", b + 15);
        }
        if kind == "root" {
            far(kind, b);
            trunk(kind, f"{kind}_trunk1", b + 3);
            trunk(kind, f"{kind}_trunk2", b + 4, 460, 1400, 5);
            if kind == "root" {
                trunk(kind, "root_trunk3", b + 31, 760, 1500, 9, True);
                trunk(kind, "root_trunk4", b + 33, 460, 1500, 4);
            }
            arch(kind, f"{kind}_arch", b + 6);
            arch(kind, f"{kind}_arch2", b + 7, broken=True);
        }
    }
    if not want or "own" in want {
        `own();
    }
}
