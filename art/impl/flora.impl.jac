impl grass(
    kind, name, seed, w := 150, h := 150, count := 46, tall := (50, 128), lean := 0.32
) -> any {
    pal = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    s = Sheet(w, h);
    (outs, cols) = ([], []);
    for k in range(count) {
        back = 1 - k / count;
        x = w / 2 + r.normal() * w * 0.15;
        t = r.uniform(*tall) * (0.72 + 0.28 * back + 0.0);
        a = (x - w / 2) / w * 2.2 * lean + r.normal() * lean * 0.7;
        bend = a * r.uniform(1.2, 2.6);
        p = [
            (x, h - 2),
            (x + math.sin(a) * t * 0.5, h - 2 - math.cos(a) * t * 0.52),
            (x + math.sin(bend) * t * 0.98, h - 2 - math.cos(min(1.3, abs(bend))) * t),
        ];
        outs.append(
            stroke(
                p,
                r.uniform(4.5, 9),
                (lambda (v) -> any { (1 - v) ** 0.75 * (0.7 + 0.3 * v) }) as Callable,
            ),
        );
        v = 0.18 + 0.62 * (1 - back) + r.uniform(-0.08, 0.14);
        cols.append(ramp(np.array([v]), pal)[0]);
    }
    strokes(s, outs, cols);
    yy = np.arange(h)[:, None] / h;
    s.times(0.45 + 0.75 * (1 - smooth(0.25, 1.0, yy)) * np.ones((h, w)));
    s.light_rim(pal[-1], 0.5, (-0.6, -0.8), 1.2);
    s.save(f"flora/{name}");
}

impl fern(kind, name, seed, w := 300, h := 240, fronds := 7) -> any {
    pal = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    (long_of, w, h) = (h, `int(w * 1.9), `int(h * 1.5));
    s = Sheet(w, h);
    foot = `int(h * 0.74);
    angles = sorted(
        np.linspace(-1.12, 1.12, fronds) + r.normal(size=fronds) * 0.1,
        key=(lambda (a) -> any { -abs(a) }) as Callable,
    );
    for shared (n, a) in enumerate(angles) {
        long = r.uniform(0.72, 1.0) * long_of * 0.92;
        base = np.array([w / 2 + a * 8, foot]);
        spine: any = [];
        for t in np.linspace(0, 1, 16) {
            q = a * (0.55 + 1.0 * t);
            spine.append(
                base
                    + np.array([math.sin(q), -math.cos(q) * (1 - 0.25 * t)])
                        * long
                        * t
                        * (0.92 if abs(a) > 0.8 else 1),
            );
        }
        spine = np.array(spine);
        (outs, cols) = ([], []);
        level = 0.32 + 0.5 * n / fronds;
        for side in (-1, 1) {
            for shared k in range(2, 15) {
                (p, d) = (spine[k], spine[min(15, k + 1)] - spine[k - 1]);
                d = d / np.linalg.norm(d);
                nrm = np.array([-d[1], d[0]]) * side;
                size = (math.sin(math.pi * min(1, (k / 15) ** 0.8)) * 36 + 5)
                    * r.uniform(0.74, 1.16);
                tip = p + nrm * size + d * size * 0.55;
                mid = p + nrm * size * 0.55 + d * size * 0.1;
                outs.append(
                    stroke(
                        [p, mid, tip],
                        9.5,
                        (
                            lambda (v) -> any {
                                math.sin(math.pi * min(1, v * 0.85 + 0.15)) ** 0.8
                                    * (0.72 + 0.3 * ((k * 7 + n) % 5) / 5)
                            }
                        ) as Callable,
                    ),
                );
                cols.append(
                    ramp(
                        np.array([
                            level
                                + (0.1 if side * a < 0 else -0.06)
                                + r.uniform(-0.06, 0.06),
                        ]),
                        pal,
                    )[0],
                );
            }
        }
        outs.append(stroke(spine, 5, (1, 0.2)));
        cols.append(ramp(np.array([level - 0.15]), pal)[0]);
        strokes(s, outs, cols, 4 + n);
    }
    yy = np.arange(h)[:, None] / foot;
    s.times(0.5 + 0.6 * (1 - smooth(0.35, 1.0, yy)) * np.ones((h, w)));
    dabs = np.clip(
        noise(h, w, 18, seed + 3, 3) * 0.24 + noise(h, w, 60, seed + 4, 2) * 0.16,
        -0.22,
        0.3,
    );
    s.rgb = kuwahara(np.clip(s.rgb * (1 + dabs[..., None]), 0, 1), 1);
    s.light_rim(pal[-1], 0.45, (-0.5, -0.9), 1.2);
    s.a[foot + 6:] = 0;
    s.a *= 1 - smooth(foot - 16, foot + 5, np.arange(h))[:, None];
    s.cropped().save(f"flora/{name}");
}

impl bloom(kind, name, seed, w := 120, h := 210, heads := 3) -> any {
    pal = [hexc(c) for c in KINDS[kind]["moss"]];
    (a_, b_) = [hexc(c) for c in FLOWER[kind]];
    r = rng(seed);
    (w, h, low) = (`int(w * 1.7) + 40, `int(h * 1.16), h);
    s = Sheet(w, h);
    for n in range(heads) {
        x = w / 2 + (n - (heads - 1) / 2) * 24 + r.normal() * 4;
        t = r.uniform(0.6, 0.92) * low;
        tip = (x + r.normal() * 14, h - t);
        strokes(
            s,
            [
                stroke(
                    [
                        (w / 2 + (x - w / 2) * 0.3, h - 2),
                        (x + r.normal() * 8, h - t * 0.5),
                        tip,
                    ],
                    5,
                    (1, 0.55),
                ),
            ],
            [pal[2]],
            4,
        );
        for q in range(2) {
            yb = h - t * r.uniform(0.15, 0.5);
            sd = r.choice([-1, 1]);
            strokes(
                s,
                [
                    stroke(
                        [(x, yb), (x + sd * 18, yb - 14), (x + sd * 34, yb - 10)],
                        11,
                        (lambda (v) -> any { math.sin(math.pi * v) }) as Callable,
                    ),
                ],
                [pal[2 + q % 2]],
                5,
            );
        }
        for k in range(6) {
            a = -math.pi / 2 + (k - 2.5) * 0.52;
            p = [
                (tip[0], tip[1] + 2),
                (tip[0] + math.cos(a) * 13, tip[1] + math.sin(a) * 13 + 2),
                (tip[0] + math.cos(a) * 25, tip[1] + math.sin(a) * 21 + 4),
            ];
            o = stroke(
                p,
                13,
                (
                    lambda (v) -> any { math.sin(math.pi * min(1, v * 0.9 + 0.1)) }
                ) as Callable,
            );
            strokes(s, [o], [mix(a_, b_, 0.25 + 0.1 * k)], 9);
            m = fill(h, w, o);
            s.glow = np.maximum(s.glow, m * 0.85);
        }
        m = fill(
            h,
            w,
            curve([
                (tip[0] + 5 * math.cos(q), tip[1] + 5 * math.sin(q))
                for q in np.linspace(0, 6.28, 8)[:-1]
            ]),
        );
        s.lay(m, b_, None, 1.0);
        s.glow = np.maximum(s.glow, m);
    }
    s.light_rim(b_, 0.4, (-0.5, -0.9), 1.0);
    s.cropped().save(f"flora/{name}", glow=True);
}

impl mushroom(kind, name, seed, w := 260, h := 240, caps := 3) -> any {
    k = KINDS[kind];
    (a_, b_) = [hexc(c) for c in FLOWER[kind]];
    cap = [
        mix(hexc(k["moss"][1]), a_, 0.3),
        mix(hexc(k["moss"][1]), a_, 0.45),
        mix(hexc(k["moss"][2]), a_, 0.62),
        a_,
        b_,
    ];
    stem = [
        hexc(k["rock"][1]),
        hexc(k["rock"][3]),
        mix(hexc(k["rock"][4]), b_, 0.45),
        b_,
    ];
    r = rng(seed);
    (span, w, h, tall_) = (w, `int(w * 1.6), `int(h * 1.12), h);
    s = Sheet(w, h);
    for n in range(caps) {
        x = w / 2 + (n - (caps - 1) / 2) * span * 0.27 + r.normal() * 6;
        t = tall_ * ([0.62, 0.86, 0.5, 0.7])[n % 4] * r.uniform(0.92, 1.05);
        wide = t * r.uniform(0.62, 0.78);
        tip = (x + r.normal() * 10, h - t + wide * 0.22);
        s.solid(
            stroke(
                [(x + r.normal() * 5, h - 1), (x + r.normal() * 6, h - t * 0.5), tip],
                wide * 0.17,
                (1.25, 0.8),
            ),
            stem,
            stuff="flesh",
            round_=9,
            seed=seed + n,
            brush=2,
        );
        (cx, cy) = tip;
        under = curve([
            (cx - wide * 0.46, cy + 4),
            (cx, cy + wide * 0.13),
            (cx + wide * 0.46, cy + 4),
            (cx, cy - 6),
        ]);
        m = s.solid(
            under, [mix(a_, [0, 0, 0], 0.5), a_, b_], round_=8, seed=seed + 9, brush=1
        );
        s.glow = np.maximum(s.glow, m * 0.9);
        for q in range(9) {
            g = (q - 4) / 4;
            strokes(
                s,
                [
                    stroke(
                        [
                            (cx + g * wide * 0.1, cy + wide * 0.1 * (1 - g * g)),
                            (cx + g * wide * 0.42, cy + 3),
                        ],
                        2.4,
                        (1, 0.5),
                    ),
                ],
                [mix(a_, [0, 0, 0], 0.35)],
                3,
            );
        }
        top = curve([
            (cx - wide * 0.52, cy + 5),
            (cx - wide * 0.4, cy - wide * 0.2),
            (cx, cy - wide * 0.4),
            (cx + wide * 0.4, cy - wide * 0.2),
            (cx + wide * 0.52, cy + 5),
            (cx, cy - wide * 0.02),
        ]);
        s.solid(
            top,
            cap,
            stuff="flesh",
            round_=wide * 0.3,
            seed=seed + 20 + n,
            brush=1,
            up=0.55,
            tone=0.12,
        );
        for q in range(7) {
            (px, py) = (
                cx + r.uniform(-0.38, 0.38) * wide,
                cy - r.uniform(0.17, 0.33) * wide,
            );
            rr = r.uniform(2.5, 6.5);
            m = fill(
                h,
                w,
                curve([
                    (px + rr * 1.2 * math.cos(v), py + rr * 0.8 * math.sin(v))
                    for v in np.linspace(0, 6.28, 8)[:-1]
                ]),
            )
                * fill(h, w, top);
            s.lay(m, b_, s.z + 1, 0.8);
        }
    }
    s.light_rim(b_, 0.35, (-0.5, -0.9), 1.6);
    s.cropped().save(f"flora/{name}", glow=True);
}

impl leaf(w, h, pal, r, level) -> any {
    s = Sheet(w, h);
    pts = [
        (w * 0.5, h * 0.99),
        (w * 0.2, h * 0.7),
        (w * 0.12, h * 0.42),
        (w * 0.5, 2),
        (w * 0.88, h * 0.42),
        (w * 0.8, h * 0.7),
    ];
    s.solid(
        curve(pts),
        pal,
        round_=w * 0.22,
        seed=`int(r.integers(1000000.0)),
        brush=1,
        tone=level,
        up=0.3,
    );
    strokes(
        s,
        [stroke([(w * 0.5, h * 0.98), (w * 0.5, h * 0.1)], 2.6, (1, 0.2))],
        [pal[1]],
        2,
    );
    for k in range(4) {
        y = h * (0.75 - k * 0.16);
        for sd in (-1, 1) {
            strokes(
                s,
                [
                    stroke(
                        [
                            (w * 0.5, y),
                            (w * (0.5 + sd * 0.17), y - h * 0.08),
                            (w * (0.5 + sd * 0.3), y - h * 0.11),
                        ],
                        1.5,
                        (1, 0.2),
                    ),
                ],
                [pal[1]],
                2,
            );
        }
    }
    s.light_rim(pal[-1], 0.5, (-0.6, -0.8), 1.4);
    return s;
}

impl bough(kind, name, seed, w := 900, h := 520, dark := False, leaves := 120) -> any {
    pal = [hexc(c) for c in KINDS[kind]["moss"]];
    bark = [hexc(c) * 0.9 for c in KINDS[kind]["rock"]];
    r = rng(seed);
    s = Sheet(w, h);
    twigs: any = [];
    main = [
        (0, h * 0.3),
        (w * 0.28, h * 0.26),
        (w * 0.58, h * 0.36),
        (w * 0.94, h * 0.55),
    ];
    twigs.append(main);
    line = curve(main, False);
    for k in range(9) {
        p = line[`int(r.uniform(0.1, 0.95) * (len(line) - 1))];
        d = r.uniform(0.1, 1.6);
        lg = r.uniform(90, 210);
        twigs.append([
            `tuple(p),
            (p[0] + math.cos(d) * lg * 0.5, p[1] + math.sin(d) * lg * 0.4),
            (p[0] + math.cos(d) * lg, p[1] + math.sin(d) * lg),
        ]);
    }
    for (n, t) in enumerate(twigs) {
        s.solid(
            stroke(t, 34 if n == 0 else 11, (1, 0.25)),
            bark,
            round_=12 if n == 0 else 5,
            seed=seed + n,
            brush=2,
        );
    }
    made = [leaf(46, 84, pal, r, v) for v in (-0.2, -0.1, 0.0, 0.1)];
    spots: any = [];
    for q in range(leaves) {
        t = curve(twigs[`int(r.integers(0, len(twigs)))], False);
        p = t[`int(r.uniform(0.25, 1.0) * (len(t) - 1))];
        spots.append((
            p[0] + r.normal() * 14,
            p[1] + r.normal() * 12,
            r.uniform(90, 270),
            r.uniform(0.6, 1.25),
        ));
    }
    spots.sort(key=(lambda (v) -> any { -v[1] }) as Callable);
    for (x, y, a, size) in spots {
        o = made[min(3, `int((1 - y / h) * 4 + r.uniform(-0.6, 0.6)) % 4)].turned(
            a, size
        );
        s.put(
            o,
            x - o.w / 2 + math.sin(math.radians(a)) * -20 * size,
            y - o.h / 2 - math.cos(math.radians(a)) * 20 * size,
        );
    }
    if dark {
        s.rgb = s.rgb * 0.16 + hexc("#04090d") * 0.8;
    }
    s.cropped().save(f"flora/{name}", normal=not dark);
}

impl vines(kind, name, seed, w := 260, h := 760, count := 7, dark := False) -> any {
    pal = [hexc(c) for c in KINDS[kind]["moss"]];
    r = rng(seed);
    s = Sheet(w, h);
    for n in range(count) {
        x = w * (0.12 + 0.76 * n / (count - 1)) + r.normal() * 10;
        t = r.uniform(0.35, 0.98) * h;
        p = [
            (x, 0),
            (x + r.normal() * 14, t * 0.4),
            (x + r.normal() * 18, t * 0.75),
            (x + r.normal() * 14, t),
        ];
        line = curve(p, False);
        strokes(s, [stroke(p, 6, (1, 0.5))], [pal[1]], 3);
        (outs, cols) = ([], []);
        for k in range(`int(t / 17)) {
            q = line[`int((k + 0.5) / (t / 17) * (len(line) - 1))];
            sd = 1 if k % 2 else -1;
            size = r.uniform(12, 24) * (1 - 0.4 * k / (t / 17));
            outs.append(
                stroke(
                    [
                        `tuple(q),
                        (q[0] + sd * size * 0.7, q[1] + size * 0.35),
                        (q[0] + sd * size * 0.95, q[1] + size * 1.0),
                    ],
                    size * 0.62,
                    (
                        lambda (v) -> any {
                            math.sin(math.pi * min(1, v * 0.88 + 0.12))
                        }
                    ) as Callable,
                ),
            );
            cols.append(
                ramp(np.array([0.25 + 0.4 * r.random() + 0.12 * (n % 3)]), pal)[0]
            );
        }
        strokes(s, outs, cols, 6);
    }
    s.light_rim(pal[-1], 0.35, (-0.6, -0.8), 1.2);
    if dark {
        s.rgb = s.rgb * 0.16 + hexc("#04090d") * 0.8;
    }
    s.cropped().save(f"flora/{name}", normal=not dark);
}

impl make(kind, n) -> any {
    for k in range(4) {
        grass(
            kind,
            f"{kind}_grass{k + 1}",
            n + k,
            w=([150, 180, 120, 200])[k],
            h=([130, 170, 100, 150])[k],
            count=([44, 56, 34, 62])[k],
            tall=([44, 110], [70, 158], [34, 86], [40, 130])[k],
        );
    }
    fern(kind, f"{kind}_fern1", n + 10);
    fern(kind, f"{kind}_fern2", n + 11, 230, 170, 6);
    bloom(kind, f"{kind}_bloom1", n + 14);
    bloom(kind, f"{kind}_bloom2", n + 15, 90, 150, 2);
    mushroom(kind, f"{kind}_shroom1", n + 17);
    mushroom(kind, f"{kind}_shroom2", n + 18, 150, 140, 2);
    mushroom(kind, f"{kind}_shroom3", n + 31, 210, 300, 2);
    mushroom(kind, f"{kind}_shroom4", n + 32, 340, 210, 4);
    bloom(kind, f"{kind}_bloom3", n + 33, 150, 170, 4);
    bough(kind, f"{kind}_bough1", n + 20);
    bough(kind, f"{kind}_near1", n + 21, dark=True);
    vines(kind, f"{kind}_vines1", n + 24);
    vines(kind, f"{kind}_vines2", n + 25, 180, 480, 5);
}

impl run(want: list[str]) {
    for (n, kind) in enumerate(KINDS) {
        if not want or kind in want {
            make(kind, 100 + 50 * n);
        }
    }
}
