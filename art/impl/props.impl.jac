impl candle(s, x, y, w, h, seed := 1) -> any {
    s.solid(
        curve(
            [
                (x - w / 2, y),
                (x - w / 2, y - h + 6),
                (x, y - h),
                (x + w / 2, y - h + 6),
                (x + w / 2, y),
            ],
            steps=4,
        ),
        WAX,
        round_=w * 0.4,
        rough=0,
        brush=1,
        seed=seed,
    );
    for k in range(3) {
        px = x + (k - 1) * w * 0.3;
        s.solid(
            stroke(
                [(px, y - h), (px, y - h * (0.72 - 0.12 * k))], w * 0.28, (0.8, 1.1)
            ),
            WAX,
            round_=4,
            rough=0,
            brush=0,
            tone=0.08,
        );
    }
    strokes(
        s,
        [stroke([(x, y - h + 2), (x + 1, y - h - 9)], 4, (1, 0.7))],
        [hexc("#2a1a1c")],
        3,
    );
}

impl perch -> any {
    s = Sheet(420, 330);
    s.solid(
        curve([(60, 322), (74, 292), (210, 282), (346, 292), (360, 322)], steps=5),
        IRON,
        stuff="metal",
        round_=16,
        rough=0.1,
        brush=2,
        up=0.6,
    );
    s.solid(
        curve([(104, 288), (120, 262), (210, 254), (300, 262), (316, 288)], steps=6),
        WAX,
        round_=15,
        rough=0.02,
        brush=1,
    );
    for sd in (-1, 1) {
        s.solid(
            stroke(
                [
                    (210 + sd * 126, 300),
                    (210 + sd * 152, 220),
                    (210 + sd * 132, 140),
                    (210 + sd * 158, 96),
                ],
                12,
                (1.2, 0.7),
            ),
            IRON,
            stuff="metal",
            round_=6,
            brush=1,
            rough=0,
        );
        s.solid(
            stroke(
                [
                    (210 + sd * 132, 146),
                    (210 + sd * 100, 116),
                    (210 + sd * 88, 134),
                    (210 + sd * 104, 146),
                ],
                8,
                (1, 0.5),
            ),
            IRON,
            stuff="metal",
            round_=4,
            brush=0,
            rough=0,
        );
        s.solid(
            np.array(
                [
                    (210 + sd * 158 - 27, 92),
                    (210 + sd * 158 + 27, 92),
                    (210 + sd * 158 + 17, 106),
                    (210 + sd * 158 - 17, 106),
                ],
                `float,
            ),
            IRON,
            stuff="metal",
            round_=6,
            brush=0,
            rough=0,
            tone=0.1,
        );
        candle(s, 210 + sd * 158, 93, 24, 52);
    }
    s.light_rim(IRON[4], 0.55, (-0.4, -0.9), 1.8);
    s.save("props/perch");
}

impl lantern -> any {
    s = Sheet(110, 260);
    strokes(s, [stroke([(55, 0), (55, 92)], 5, (1, 1))], [IRON[2]], 3);
    s.solid(
        curve([(55, 84), (84, 112), (90, 122), (20, 122), (26, 112)], steps=5),
        IRON,
        stuff="metal",
        round_=10,
        brush=1,
        rough=0,
    );
    g = curve(
        [(24, 124), (86, 124), (92, 180), (80, 214), (30, 214), (18, 180)], steps=6
    );
    m = fill(s.h, s.w, g);
    (yy, xx) = np.mgrid[0:s.h, 0:s.w];
    core = np.exp(-(((xx - 55) / 26) ** 2 + ((yy - 172) / 34) ** 2));
    s.lay(
        m * 0.92,
        ramp(
            core, [hexc("#7a3b16"), hexc("#e08a2c"), hexc("#ffd277"), hexc("#fff8d8")]
        ),
        4.0,
        core,
    );
    for x in (22, 43, 67, 88) {
        strokes(
            s,
            [
                stroke(
                    [(x + (55 - x) * 0.14, 122), (x, 172), (x + (55 - x) * 0.2, 216)],
                    5,
                    (1, 1),
                ),
            ],
            [IRON[1]],
            5,
        );
    }
    s.solid(
        np.array([(24, 212), (86, 212), (78, 230), (32, 230)], `float),
        IRON,
        stuff="metal",
        round_=6,
        brush=0,
        rough=0,
    );
    s.light_rim(IRON[4], 0.4, (-0.4, -0.9), 1.4);
    s.save("props/lantern", glow=True);
}

impl jar -> any {
    for (n, (w, h)) in enumerate([(120, 140), (96, 170)]) {
        s = Sheet(w, h);
        o = curve([
            (w * 0.32, 14),
            (w * 0.3, 34),
            (w * 0.06, h * 0.46),
            (w * 0.14, h * 0.82),
            (w * 0.3, h - 6),
            (w * 0.7, h - 6),
            (w * 0.86, h * 0.82),
            (w * 0.94, h * 0.46),
            (w * 0.7, 34),
            (w * 0.68, 14),
        ]);
        s.solid(o, CLAY, round_=w * 0.36, rough=0.08, brush=2, up=0.4, seed=n + 3);
        strokes(
            s,
            [
                stroke(
                    [(w * 0.1, h * 0.44), (w * 0.5, h * 0.52), (w * 0.9, h * 0.44)],
                    8,
                    (1, 1),
                ),
                stroke(
                    [(w * 0.12, h * 0.6), (w * 0.5, h * 0.68), (w * 0.88, h * 0.6)],
                    4,
                    (1, 1),
                ),
            ],
            [CLAY[4], CLAY[4]],
            6,
        );
        s.solid(
            circle(w * 0.5, 14, w * 0.22, 7), CLAY, round_=6, brush=0, rough=0, tone=0.1
        );
        s.light_rim(CLAY[4], 0.5, (-0.6, -0.8), 1.8);
        s.save(f"props/jar{n + 1}");
    }
    s = Sheet(40, 40);
    s.solid(
        np.array([(6, 8), (34, 4), (30, 34), (12, 30)], `float),
        CLAY,
        round_=7,
        brush=1,
        rough=0,
    );
    s.save("props/shard");
}

impl ember -> any {
    s = Sheet(54, 64);
    s.solid(
        curve([(27, 3), (44, 22), (47, 40), (27, 61), (7, 40), (10, 22)]),
        [hexc(c) for c in ("#a8350c", "#f0701c", "#ffb544", "#fff0b0")],
        round_=22,
        brush=1,
        rough=0,
        up=0.5,
    );
    s.lay(
        fill(s.h, s.w, curve([(27, 22), (35, 36), (27, 50), (19, 36)])),
        hexc("#fffbe0"),
        None,
        1.0,
    );
    s.glow = np.maximum(s.glow, s.a * 0.8);
    s.save("props/ember", glow=True);
}

impl gift -> any {
    brass = [hexc(c) for c in ("#1c110a", "#4c321a", "#8c6430", "#d0a05a", "#fff0c4")];
    s = Sheet(150, 210);
    (yy, xx) = np.mgrid[0:210, 0:150];
    s.solid(
        np.array(
            [(46, 204), (52, 192), (68, 184), (82, 184), (98, 192), (104, 204)], `float
        ),
        brass,
        stuff="metal",
        round_=8,
        rough=0.1,
        seed=4,
    );
    s.solid(
        stroke([(75, 188), (72, 166), (75, 146)], 13, (1, 0.8)),
        brass,
        stuff="metal",
        round_=6,
        rough=0,
    );
    s.solid(
        curve([
            (75 + 11 * math.cos(a), 168 + 6 * math.sin(a))
            for a in np.linspace(0, 6.28, 10)[:-1]
        ]),
        brass,
        stuff="metal",
        round_=5,
        rough=0,
        tone=0.06,
    );
    s.solid(
        curve([
            (30, 104),
            (75, 114),
            (120, 104),
            (112, 132),
            (92, 149),
            (75, 153),
            (58, 149),
            (38, 132),
        ]),
        brass,
        stuff="metal",
        round_=20,
        rough=0.1,
        seed=6,
    );
    for d in (-1, 1) {
        s.solid(
            stroke(
                [
                    (75 + d * 42, 112),
                    (75 + d * 62, 104),
                    (75 + d * 60, 124),
                    (75 + d * 38, 134),
                ],
                7,
                (0.8, 0.6),
            ),
            brass,
            stuff="metal",
            round_=3,
            rough=0,
        );
    }
    strokes(s, [stroke([(34, 116), (75, 127), (116, 116)], 4, (1, 1))], [brass[4]], 2);
    s.lay(
        fill(
            210,
            150,
            curve([
                (75 + 42 * math.cos(a), 105 + 8 * math.sin(a))
                for a in np.linspace(0, 6.28, 14)[:-1]
            ]),
        ),
        hexc("#ffcf72"),
        None,
        0.8,
    );
    s.ink(4.0);
    flame_mark(s, 75, 108, 96, 54);
    lit = np.exp(-(((xx - 75) / 26) ** 2 + ((yy - 74) / 40) ** 2));
    s.glow = np.maximum(s.glow, lit * s.a);
    s.save("props/gift", glow=True);
}

impl gate -> any {
    s = Sheet(150, 620);
    for k in range(4) {
        x = 24 + k * 34;
        s.solid(
            np.array(
                [(x - 9, 34), (x + 9, 34), (x + 9, 560), (x, 606), (x - 9, 560)], `float
            ),
            IRON,
            stuff="metal",
            light=(-0.8, -0.3),
            round_=8,
            brush=1,
            rough=0.05,
        );
    }
    for y in (60, 210, 360, 500) {
        s.solid(
            np.array([(6, y), (144, y), (144, y + 20), (6, y + 20)], `float),
            IRON,
            stuff="metal",
            round_=7,
            brush=1,
            rough=0.05,
            tone=0.05,
        );
        for k in range(4) {
            s.solid(
                circle(24 + k * 34, y + 10, 7),
                IRON,
                stuff="metal",
                round_=5,
                brush=0,
                rough=0,
                tone=0.12,
            );
        }
    }
    s.solid(circle(75, 290, 34), BRASS, stuff="metal", round_=22, brush=1, rough=0);
    m = fill(s.h, s.w, curve([(75, 268), (86, 290), (75, 312), (64, 290)]));
    s.lay(m, EYE, None, 1.0);
    s.light_rim(IRON[4], 0.5, (-0.8, -0.5), 1.6);
    s.save("props/gate", glow=True);
}

impl thorns -> any {
    for kind in KINDS {
        k = KINDS[kind];
        pal = [
            hexc(k["rock"][0]) * 0.8,
            hexc(k["rock"][1]),
            hexc(k["rock"][3]),
            hexc("#d8e2dc"),
        ];
        s = Sheet(256 * 3, 130);
        for turn in range(3) {
            r = rng(77);
            for n in range(17) {
                x = turn * 256 + n * 15 + r.uniform(-4, 4);
                t = r.uniform(54, 118);
                a = r.uniform(-0.35, 0.35);
                s.solid(
                    np.array(
                        [
                            (x - 11, 128),
                            (x + math.sin(a) * t * 0.5 - 6, 128 - t * 0.55),
                            (x + math.sin(a) * t, 128 - t),
                            (x + math.sin(a) * t * 0.5 + 7, 128 - t * 0.5),
                            (x + 12, 128),
                        ],
                        `float,
                    ),
                    pal,
                    light=(-0.8, -0.4),
                    round_=8,
                    brush=1,
                    rough=0,
                    seed=n,
                );
            }
        }
        s.light_rim(
            hexc("#ffb866" if kind == "kiln" else "#eafcff"),
            0.8 if kind == "kiln" else 0.5,
            (-0.6, -0.9),
            1.6,
        );
        o = Sheet(256, 130);
        for f in ("rgb", "a", "z", "glow") {
            setattr(o, f, getattr(s, f)[:, 256:512].copy());
        }
        o.save(f"props/{kind}_thorns");
    }
}

impl lift -> any {
    s = Sheet(420, 110);
    s.solid(
        np.array(
            [(14, 16), (406, 16), (396, 52), (330, 66), (90, 66), (24, 52)], `float
        ),
        IRON,
        stuff="metal",
        round_=16,
        brush=2,
        rough=0.1,
        up=0.7,
    );
    for k in range(9) {
        s.solid(
            circle(40 + k * 42.5, 34, 7),
            BRASS,
            stuff="metal",
            round_=5,
            brush=0,
            rough=0,
        );
    }
    s.solid(circle(210, 70, 30), BRASS, stuff="metal", round_=20, brush=1, rough=0);
    m = fill(s.h, s.w, circle(210, 70, 13));
    s.lay(m, HOT, None, 1.0);
    s.light_rim(IRON[4], 0.6, (-0.3, -1), 2);
    s.save("props/lift", glow=True);
    s = Sheet(360, 80);
    for k in range(6) {
        s.solid(
            np.array(
                [
                    (6 + k * 58, 14 + k % 2 * 3),
                    (62 + k * 58, 12),
                    (60 + k * 58, 42 + k % 3 * 4),
                    (10 + k * 58, 44),
                ],
                `float,
            ),
            [hexc(c) for c in ("#1a1216", "#3c2824", "#6e4a36", "#a67a52", "#d8b080")],
            round_=9,
            brush=2,
            rough=0.15,
            seed=k,
            up=0.6,
        );
    }
    s.light_rim(hexc("#f0d8a8"), 0.5, (-0.3, -1), 1.6);
    s.save("props/plank");
}

impl arc -> any {
    (frames, w, h) = (7, 340, 330);
    out = Sheet(w * frames, h);
    (yy, xx) = np.mgrid[0:h, 0:w];
    (dx, dy) = (xx - 74.0, (yy - h / 2) * 1.55);
    d = np.sqrt(dx * dx + dy * dy);
    a = np.arctan2(dy, dx);
    n = noise(h, w, 22, 5, 3);
    streak = 0.5 + 0.5 * np.sin(d * 0.34 + 3.2 * noise(h, w, 60, 9, 2) + a * 1.4);
    for f in range(frames) {
        t = f / (frames - 1);
        (first, last) = (-1.75 + 2.3 * t ** 1.6, min(1.62, -1.0 + 5.4 * (t + 0.1)));
        u = np.clip((a - first) / max(0.05, last - first), 0, 1);
        shape = np.clip(u, 0, 1) ** 1.15
            * np.clip(1 - u, 0, 1) ** 0.42
            * 1.75
            * ((a > first) & (a < last));
        shape = np.clip(shape, 0, 1);
        rim = 232.0 + 14 * t - 12 * (1 - shape);
        thick = (138 * (1 - t) ** 0.7 + 14) * shape + 0.5;
        body = smooth(rim + 2, rim - 4, d)
            * smooth(rim - thick, rim - thick * 0.25, d)
            * (shape > 0.02);
        `edge: any = smooth(rim + 2, rim - 2, d)
            * smooth(rim - 0.32 * thick - 3, rim - 0.12 * thick - 2, d)
            * shape;
        torn = np.clip(0.58 + 0.7 * streak * (0.6 + 0.6 * n) - 0.55 * t, 0, 1);
        m = np.clip(np.maximum(body * torn, `edge), 0, 1) * (1 - 0.72 * t ** 1.6);
        heat = np.clip(`edge * 1.0 + body * 0.45 * (1 - t), 0, 1);
        s_ = (slice(None), slice(f * w, (f + 1) * w));
        back_ = nd.gaussian_filter(m, 7) * 0.62 * (1 - t);
        al = m + back_ * (1 - m);
        k = np.where(al > 0.0001, m / np.maximum(al, 0.0001), 0)[..., None];
        out.rgb[s_] = ramp(
            heat, [hexc("#ff9238"), hexc("#ffc670"), hexc("#fff0c0"), hexc("#ffffff")]
        )
            * k
            + hexc("#1a0c18") * (1 - k);
        out.a[s_] = al;
    }
    out.save("fx/arc", normal=False);
    lines = [
        "format = 1",
        f"cells = [{frames}, 1]",
        "dots = 175",
        "pivot = [0.17, 0.5]",
        "",
        "[[clip]]",
        "name = \"cut\"",
        f"frames = {`list(range(frames))}",
        "time = 0.026",
        "loop = false",
        "",
    ];
    open(os.path.join(OUT, "fx/arc.sheet"), "w").write(("\n").join(lines));
}

impl plain -> any {
    Image.new("RGBA", (8, 8), (255, 255, 255, 255)).save(
        os.path.join(OUT, "ui/plain.png")
    );
}

impl flame_mark(s, cx, foot, tall, wide) -> any {
    (yy, xx) = np.mgrid[0:s.h, 0:s.w];
    for (size, col) in (
        (1.0, "#e0521a"),
        (0.8, "#ff9226"),
        (0.58, "#ffcf62"),
        (0.34, "#fffbe4"),
    ) {
        (t, ww) = (tall * size, wide * size);
        o = curve([
            (cx + ww * 0.1, foot - t),
            (cx + ww * 0.28, foot - t * 0.62),
            (cx + ww * 0.5, foot - t * 0.3),
            (cx + ww * 0.34, foot - t * 0.05),
            (cx, foot),
            (cx - ww * 0.36, foot - t * 0.06),
            (cx - ww * 0.48, foot - t * 0.32),
            (cx - ww * 0.16, foot - t * 0.62),
        ]);
        s.lay(nd.gaussian_filter(fill(s.h, s.w, o), 1.2), hexc(col));
    }
}

impl shown -> any {
    brass = [hexc(c) for c in ("#1c110a", "#4c321a", "#8c6430", "#d0a05a", "#fff0c4")];
    wax = [hexc(c) for c in ("#8a6a58", "#c8a688", "#f1e3cc", "#fff8ea")];
    s = Sheet(96, 120);
    s.solid(
        curve([(26, 116), (24, 92), (34, 84), (62, 84), (72, 92), (70, 116)]),
        wax,
        stuff="flesh",
        round_=12,
        brush=1,
        rough=0,
    );
    flame_mark(s, 48, 90, 82, 50);
    s.save("ui/flame", normal=False, glow=False);
    s = Sheet(96, 120);
    s.solid(
        curve([(26, 116), (24, 92), (34, 84), (62, 84), (72, 92), (70, 116)]),
        [mix(c, hexc("#3a3448"), 0.62) for c in wax],
        round_=12,
        brush=1,
        rough=0,
    );
    strokes(
        s, [stroke([(48, 88), (47, 76), (53, 66)], 6, (1, 0.7))], [hexc("#1c1622")], 2
    );
    strokes(
        s,
        [stroke([(53, 60), (46, 46), (56, 32), (49, 16)], 5, (0.8, 0.1))],
        [hexc("#8f86a6")],
        0,
    );
    s.save("ui/spent", normal=False, glow=False);
    s = Sheet(220, 220);
    (yy, xx) = np.mgrid[0:220, 0:220];
    d = np.sqrt((xx - 110) ** 2 + (yy - 110) ** 2);
    s.lay(smooth(83, 80, d), hexc("#120d18"), None, 0.82);
    ring = np.linspace(0, 6.28, 40);
    s.solid(
        stroke(
            [(110 + 88 * math.cos(a), 110 + 88 * math.sin(a)) for a in ring], 15, (1, 1)
        ),
        brass,
        stuff="metal",
        round_=7,
        brush=1,
        rough=0.12,
        seed=3,
    );
    for k in range(6) {
        a = k / 6 * math.tau - math.pi / 2;
        s.solid(
            curve([
                (
                    110 + 88 * math.cos(a) + 15 * math.cos(q),
                    110 + 88 * math.sin(a) + 15 * math.sin(q),
                )
                for q in np.linspace(0, 6.28, 12)[:-1]
            ]),
            brass,
            stuff="metal",
            round_=8,
            brush=1,
            rough=0,
            tone=-0.04,
        );
        s.lay(
            fill(
                220,
                220,
                curve([
                    (
                        110 + 88 * math.cos(a) + 9 * math.cos(q),
                        110 + 88 * math.sin(a) + 9 * math.sin(q),
                    )
                    for q in np.linspace(0, 6.28, 12)[:-1]
                ]),
            ),
            hexc("#1a1018"),
        );
    }
    s.save("ui/housing", normal=False, glow=False);
    s = Sheet(1240, 120);
    s.solid(
        np.array([(90, 42), (1150, 42), (1150, 78), (90, 78)], `float),
        brass,
        stuff="metal",
        round_=8,
        brush=2,
        rough=0.1,
        seed=5,
    );
    s.lay(
        fill(
            120, 1240, np.array([(100, 50), (1140, 50), (1140, 70), (100, 70)], `float)
        ),
        hexc("#0c0812"),
    );
    for (sd, x) in ((-1, 90), (1, 1150)) {
        s.solid(
            stroke(
                [
                    (x, 60),
                    (x + sd * 34, 26),
                    (x + sd * 66, 40),
                    (x + sd * 54, 62),
                    (x + sd * 38, 54),
                ],
                13,
                (1, 0.35),
            ),
            brass,
            stuff="metal",
            round_=6,
            brush=1,
            rough=0,
        );
        s.solid(
            stroke(
                [
                    (x, 60),
                    (x + sd * 34, 94),
                    (x + sd * 66, 80),
                    (x + sd * 54, 60),
                    (x + sd * 38, 66),
                ],
                13,
                (1, 0.35),
            ),
            brass,
            stuff="metal",
            round_=6,
            brush=1,
            rough=0,
        );
        s.solid(
            curve([(x - 17, 60), (x, 32), (x + 17, 60), (x, 88)]),
            brass,
            stuff="metal",
            round_=9,
            brush=1,
            rough=0,
            tone=0.05,
        );
    }
    s.solid(
        curve([(620, 8), (650, 40), (662, 46), (578, 46), (590, 40)]),
        brass,
        stuff="metal",
        round_=9,
        brush=1,
        rough=0,
    );
    s.save("ui/rail", normal=False, glow=False);
}

impl run(want: list[str]) {
    for (n, f) in ALL.items() {
        if not want or n in want {
            f();
        }
    }
}
