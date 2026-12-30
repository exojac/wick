impl circle(x, y, r, ry := None, n := 14, turn := 0.0) -> any {
    ry = ry or r;
    return curve(
        [
            (x + r * math.cos(a + turn), y + ry * math.sin(a + turn))
            for a in np.linspace(0, 2 * math.pi, n, endpoint=False)
        ],
        steps=6,
    );
}

impl eye(s, x, y, r, color := EYE, ry := None) -> any {
    m = fill(s.h, s.w, circle(x, y, r, ry));
    halo = nd.gaussian_filter(m, r * 0.8) * 0.7 * s.a;
    s.tint(color, 0.6, halo);
    s.lay(m, mix(color, [1, 1, 1], 0.55), None, 1.0);
    s.glow = np.maximum(s.glow, np.maximum(m, halo));
}

impl Doll.init(name: str, dots: int) {
    self.name = name;
    self.dots = dots;
    self.out = ["format = 1", f"dots = {dots}", ""];
    self.moves = None;
}

impl Doll.bone(name, up, x, y, turn := 0) -> any {
    self.out += ["[[bone]]", f"name = \"{name}\""]
        + ([f"parent = \"{up}\""] if up else [])
        + [f"at = [{x}, {y}]"]
        + ([f"turn = {turn}"] if turn else [])
        + [""];
    return self;
}

impl Doll.part(
    name, bone, image, at := (0, 0), pivot := (0.5, 0.5), turn := 0, **more
) -> any {
    self.out += [
        "[[part]]",
        f"name = \"{name}\"",
        f"bone = \"{bone}\"",
        f"image = \"{image}\"",
        f"at = [{at[0]}, {at[1]}]",
        f"pivot = [{pivot[0]}, {pivot[1]}]",
    ]
        + ([f"turn = {turn}"] if turn else [])
        + [f"{k} = {v}" for (k, v) in more.items()]
        + [""];
    return self;
}

impl Doll.box(name, bone, at, clip := "", start := None, stop := None) -> any {
    self.out += [
        "[[box]]",
        f"name = \"{name}\"",
        f"bone = \"{bone}\"",
        f"at = {`list(at)}",
    ]
        + ([f"clip = \"{clip}\""] if clip else [])
        + ([f"from = {start}"] if start is not None else [])
        + ([f"to = {stop}"] if stop is not None else [])
        + [""];
    return self;
}

impl Doll.clip(
    name, time, loop := True, ease := "flow", marks := None, **tracks
) -> any {
    self.out += ["[[clip]]", f"name = \"{name}\"", f"seconds = {time}"]
        + ([] if loop else ["loop = false"])
        + ([f"ease = \"{EASES[ease]}\""] if ease in EASES else []);
    for (what, bones) in tracks.items() {
        for (b, rows) in bones.items() {
            self.out.append(
                f"{what}.{b} = ["
                    + ", ".join(
                        "[" + ", ".join(f"{v:g}" for v in r) + "]" for r in rows
                    )
                    + "]",
            );
        }
    }
    for (m, at) in (marks or {}).items() {
        self.out.append(f"marks.{m} = {at}");
    }
    self.out.append("");
    return self;
}

impl Doll.write -> any {
    p = os.path.join(OUT, self.name + ".puppet");
    os.makedirs(os.path.dirname(p), exist_ok=True);
    open(p, "w").write(("\n").join(self.out));
}

impl moves(name, start, acts, turns) -> any {
    m = ["format = 1", f"start = \"{start}\"", ""];
    for (a, (c, loop)) in acts.items() {
        m += ["[[act]]", f"name = \"{a}\"", f"clip = \"{c}\""]
            + ([] if loop else ["loop = false"])
            + [""];
    }
    for (frm, to, when, fade) in turns {
        m += ["[[turn]]"]
            + ([f"from = \"{frm}\""] if frm else [])
            + [f"to = \"{to}\"", f"when = \"{when}\"", f"fade = {fade}", ""];
    }
    open(os.path.join(OUT, name + ".moves"), "w").write(("\n").join(m));
}

impl mite -> any {
    s = Sheet(210, 150);
    s.solid(
        curve([
            (14, 132),
            (20, 78),
            (62, 28),
            (118, 16),
            (168, 44),
            (196, 98),
            (198, 132),
            (104, 142),
        ]),
        SOOT,
        stuff="shell",
        round_=52,
        rough=0.12,
        seed=2,
        brush=2,
        up=0.55,
    );
    for (a, b) in [
        ((60, 32), (46, 128)),
        ((112, 18), (112, 138)),
        ((158, 40), (176, 126)),
    ] {
        strokes(
            s,
            [
                stroke(
                    [a, ((a[0] + b[0]) / 2 + (a[0] - 112) * 0.16, 80), b], 5, (0.6, 0.4)
                ),
            ],
            [SOOT[0]],
            2,
        );
    }
    for (x, y, r) in [
        (84, 60, 9),
        (136, 66, 11),
        (92, 98, 7),
        (150, 100, 8),
        (60, 84, 6),
    ] {
        s.solid(
            circle(x, y, r, r * 0.8),
            SOOT[1:],
            stuff="shell",
            round_=6,
            brush=1,
            rough=0,
            tone=0.12,
        );
    }
    s.light_rim(RIM, 0.95, (-0.5, -0.9), 2.8);
    s.save("foes/mite_shell");
    s = Sheet(96, 84);
    s.solid(
        circle(46, 44, 38, 33),
        SOOT,
        stuff="shell",
        round_=26,
        brush=1,
        rough=0.05,
        up=0.5,
        tone=0.04,
    );
    s.solid(
        stroke([(58, 60), (86, 58), (92, 80)], 13, (1, 0.12)),
        [SOOT[2], SOOT[3], RIM],
        round_=4,
        brush=0,
        rough=0,
    );
    s.solid(
        stroke([(40, 66), (62, 68), (68, 83)], 11, (1, 0.12)),
        [SOOT[2], SOOT[3], RIM],
        round_=4,
        brush=0,
        rough=0,
    );
    s.light_rim(RIM, 0.95, (-0.4, -0.9), 2.4);
    eye(s, 62, 40, 13, ry=13);
    eye(s, 36, 38, 8, ry=8);
    for (x, y, rr) in ((66, 41, 5.0), (39, 39, 3.2)) {
        s.lay(fill(s.h, s.w, circle(x, y, rr * 0.6, rr * 1.7)), SOOT[0]);
    }
    s.solid(
        np.array([(20, 22), (44, 26), (82, 34), (80, 26), (50, 14), (26, 12)], `float),
        SOOT,
        stuff="shell",
        round_=6,
        brush=1,
        rough=0,
        tone=0.1,
    );
    s.save("foes/mite_head", glow=True);
    s = Sheet(34, 74);
    s.solid(
        stroke([(16, 5), (22, 34), (12, 68)], 13, (1, 0.35)),
        SOOT,
        stuff="shell",
        round_=6,
        brush=0,
        rough=0,
        tone=0.08,
    );
    s.light_rim(RIM, 0.75, (-0.8, -0.4), 1.8);
    s.save("foes/mite_leg");
    d = Doll("foes/mite", 190);
    d.bone("root", "", 0, 0).bone("body", "root", 0, 58).bone("head", "body", 80, 2);
    for (k, x) in enumerate((-66, -26, 26, 62)) {
        d.bone(f"leg{k}", "body", x, 6, (-16, -5, 6, 16)[k]);
    }
    for k in (1, 3) {
        d.part(
            f"far{k}",
            f"leg{k}",
            "foes/mite_leg",
            pivot=(0.5, 0.93),
            tint="[0.55, 0.55, 0.6]",
        );
    }
    d.part("head", "head", "foes/mite_head", pivot=(0.35, 0.5));
    d.part("shell", "body", "foes/mite_shell", (0, 34));
    for k in (0, 2) {
        d.part(f"near{k}", f"leg{k}", "foes/mite_leg", pivot=(0.5, 0.93));
    }
    d.box("body", "body", (-96, -54, 200, 146));
    w = {
        f"leg{k}": [(0, 30 if k % 2 else -30), (0.15, -30 if k % 2 else 30)]
        for k in range(4)
    };
    d.clip(
        "walk",
        0.3,
        turn={"head": [(0, 4), (0.15, -4)], "body": [(0, 2), (0.15, -2)], **w},
        move={"body": [(0, 0, 0), (0.15, 0, 7)]},
    );
    d.clip(
        "windup",
        0.42,
        False,
        "smooth",
        turn={"body": [(0, 0), (0.42, 16)], "head": [(0, 0), (0.42, 24)]},
        move={"body": [(0, 0, 0), (0.42, -22, 6)]},
    );
    d.clip(
        "rush",
        0.16,
        turn={
            "body": [(0, -10), (0.08, -6)],
            "head": [(0, -8)],
            **{k: [(t / 2, v) for (t, v) in r] for (k, r) in w.items()},
        },
    );
    d.clip(
        "hurt",
        0.24,
        False,
        "smooth",
        turn={"body": [(0, 22), (0.24, 0)], "head": [(0, 34), (0.24, 0)]},
        size={"root": [(0, 1.2, 0.78), (0.1, 0.92, 1.1), (0.24, 1, 1)]},
    );
    d.write();
    moves(
        "foes/mite",
        "walk",
        {
            "walk": ("walk", True),
            "windup": ("windup", False),
            "rush": ("rush", True),
            "hurt": ("hurt", False),
        },
        [
            (None, "hurt", "hurt", 0.0),
            (None, "windup", "windup", 0.05),
            ("windup", "rush", "done", 0.05),
            ("rush", "walk", "rush < 0.5", 0.1),
            ("hurt", "walk", "done", 0.08),
        ],
    );
}

impl moth -> any {
    s = Sheet(90, 104);
    s.solid(
        circle(44, 58, 30, 40),
        SOOT,
        stuff="shell",
        round_=26,
        brush=1,
        rough=0.15,
        up=0.6,
    );
    for k in range(5) {
        strokes(
            s,
            [
                stroke(
                    [(18, 50 + k * 10), (44, 58 + k * 10), (70, 50 + k * 10)],
                    5,
                    (lambda (v) -> any { math.sin(math.pi * v) }) as Callable,
                ),
            ],
            [mix(SOOT[2], ASH[1], 0.35)],
            3,
        );
    }
    s.solid(circle(48, 30, 27, 24), ASH[:4], round_=20, brush=1, rough=0.05, up=0.5);
    for sd in (-1, 1) {
        strokes(
            s,
            [
                stroke(
                    [(48 + sd * 8, 10), (48 + sd * 22, 2), (48 + sd * 34, 8)],
                    5,
                    (1, 0.3),
                ),
            ],
            [SOOT[2]],
            4,
        );
    }
    s.light_rim(ASH[4], 0.4, (-0.4, -0.9), 1.6);
    eye(s, 58, 31, 8, ry=10);
    eye(s, 38, 31, 6, ry=9);
    s.save("foes/moth_body", glow=True);
    s = Sheet(190, 150);
    s.solid(
        curve([
            (12, 92),
            (60, 26),
            (130, 6),
            (182, 20),
            (176, 66),
            (142, 98),
            (150, 128),
            (106, 142),
            (56, 124),
        ]),
        [mix(a, b, 0.4) for (a, b) in zip(SOOT, ASH)],
        stuff="wing",
        round_=20,
        rough=0.2,
        brush=2,
        up=0.5,
        seed=4,
    );
    wing = s.a.copy();
    for k in range(6) {
        a = -0.95 + k * 0.36;
        strokes(
            s,
            [
                stroke(
                    [
                        (18, 92),
                        (18 + math.cos(a) * 80, 92 + math.sin(a) * 70),
                        (18 + math.cos(a) * 146, 92 + math.sin(a) * 118),
                    ],
                    4,
                    (1, 0.3),
                ),
            ],
            [SOOT[1]],
            3,
        );
    }
    s.a = s.a * (wing > 0.4) * np.minimum(1, wing + 0.0);
    (yy, xx) = np.mgrid[0:s.h, 0:s.w];
    s.a = s.a * (0.74 + 0.26 * np.clip(1 - np.hypot(xx - 12, yy - 92) / 110, 0, 1));
    for k in range(9) {
        x = 60 + k * 14;
        s.lay(
            fill(
                s.h,
                s.w,
                circle(x, 118 - 0.0065 * (x - 110) ** 2 + 6 * math.sin(k * 2.0), 5, 7),
            )
                * 0.5
                * s.a,
            ASH[3],
        );
    }
    s.solid(
        circle(128, 54, 17), [SOOT[0], EYE * 0.5, EYE], round_=10, brush=0, rough=0
    );
    s.glow = np.maximum(s.glow, fill(s.h, s.w, circle(128, 54, 11)) * 0.7);
    s.light_rim(ASH[4], 0.45, (-0.3, -1), 1.6);
    s.save("foes/moth_wing", glow=True);
    d = Doll("foes/moth", 170);
    d.bone("root", "", 0, 0).bone("body", "root", 0, 0).bone(
        "wing_a", "body", -6, 12
    ).bone("wing_b", "body", 4, 12);
    d.part(
        "far", "wing_b", "foes/moth_wing", pivot=(0.07, 0.38), tint="[0.6, 0.6, 0.7]"
    );
    d.part("body", "body", "foes/moth_body");
    d.part("near", "wing_a", "foes/moth_wing", pivot=(0.07, 0.38), size="[-1.0, 1.0]");
    d.box("body", "body", (-46, -54, 92, 106));
    d.clip(
        "fly",
        0.26,
        turn={
            "wing_a": [(0, -46), (0.13, 34)],
            "wing_b": [(0, 46), (0.13, -34)],
            "body": [(0, 3), (0.13, -3)],
        },
        move={"body": [(0, 0, 10), (0.13, 0, -8)]},
    );
    d.clip(
        "windup",
        0.45,
        False,
        "smooth",
        turn={
            "wing_a": [(0, 0), (0.45, -74)],
            "wing_b": [(0, 0), (0.45, 74)],
            "body": [(0, 0), (0.45, 26)],
        },
        move={"body": [(0, 0, 0), (0.45, -12, 26)]},
    );
    d.clip(
        "dive",
        0.2,
        turn={
            "wing_a": [(0, 58), (0.1, 50)],
            "wing_b": [(0, -58), (0.1, -50)],
            "body": [(0, -34)],
        },
    );
    d.clip(
        "hurt",
        0.24,
        False,
        "smooth",
        turn={
            "body": [(0, 60), (0.24, 0)],
            "wing_a": [(0, -80), (0.24, 0)],
            "wing_b": [(0, 80), (0.24, 0)],
        },
        size={"root": [(0, 1.2, 0.8), (0.24, 1, 1)]},
    );
    d.write();
    moves(
        "foes/moth",
        "fly",
        {
            "fly": ("fly", True),
            "windup": ("windup", False),
            "dive": ("dive", True),
            "hurt": ("hurt", False),
        },
        [
            (None, "hurt", "hurt", 0.0),
            (None, "windup", "windup", 0.06),
            ("windup", "dive", "done", 0.04),
            ("dive", "fly", "dive < 0.5", 0.12),
            ("hurt", "fly", "done", 0.08),
        ],
    );
}

impl bulb -> any {
    s = Sheet(150, 170);
    s.solid(
        curve([
            (75, 8),
            (112, 30),
            (136, 84),
            (120, 140),
            (75, 162),
            (30, 140),
            (14, 84),
            (38, 30),
        ]),
        [SOOT[0], hexc("#2a1838"), hexc("#542a5e"), hexc("#94488e"), hexc("#e08ac8")],
        round_=54,
        rough=0.12,
        brush=2,
        up=0.5,
        seed=7,
    );
    for k in range(5) {
        x = 34 + k * 20;
        strokes(
            s,
            [
                stroke(
                    [(75, 14), (x, 76), (x + (x - 75) * 0.05, 152)],
                    5,
                    (lambda (v) -> any { math.sin(math.pi * v) }) as Callable,
                ),
            ],
            [hexc("#2a1838")],
            3,
        );
    }
    s.solid(circle(75, 20, 25, 13), SOOT, stuff="shell", round_=9, brush=0, rough=0);
    m = fill(s.h, s.w, circle(75, 21, 15, 7));
    s.lay(m, EYE, None, 1.0);
    s.light_rim(hexc("#ffb8ea"), 0.5, (-0.5, -0.9), 2);
    s.save("foes/bulb_head", glow=True);
    s = Sheet(200, 90);
    for (k, (x, a)) in enumerate([
        (100, 0.0),
        (74, -0.7),
        (128, 0.7),
        (56, -1.1),
        (146, 1.1),
    ]) {
        o = stroke(
            [
                (100, 82),
                (100 + math.sin(a) * 50, 60 - math.cos(a) * 24),
                (100 + math.sin(a) * 92, 78 - math.cos(a) * 58),
            ],
            30,
            (
                lambda (v) -> any { math.sin(math.pi * min(1, 0.15 + v * 0.85)) }
            ) as Callable,
        );
        s.solid(
            o,
            [SOOT[0], hexc("#1d2a34"), hexc("#2f4c4e"), hexc("#5a8470")],
            round_=9,
            brush=1,
            rough=0.1,
            seed=k,
        );
    }
    s.light_rim(hexc("#9fd0b0"), 0.4, (-0.4, -1), 1.5);
    s.save("foes/bulb_leaves");
    d = Doll("foes/bulb", 165);
    d.bone("root", "", 0, 0).bone("head", "root", 0, 34);
    d.part("head", "head", "foes/bulb_head", (0, -14), (0.5, 0.05));
    d.part("leaves", "root", "foes/bulb_leaves", (0, 0), (0.5, 0.08));
    d.box("body", "head", (-62, -30, 124, 176));
    d.clip(
        "sway",
        2.2,
        turn={"head": [(0, -4), (1.1, 4)]},
        size={"head": [(0, 1, 1), (1.1, 1.03, 0.97)]},
    );
    d.clip(
        "spit",
        0.8,
        False,
        "smooth",
        marks={"spit": [0.5]},
        size={"head": [(0, 1, 1), (0.4, 1.24, 0.78), (0.5, 0.82, 1.24), (0.8, 1, 1)]},
    );
    d.clip(
        "hurt",
        0.24,
        False,
        "smooth",
        turn={"head": [(0, 26), (0.24, 0)]},
        size={"head": [(0, 1.2, 0.8), (0.24, 1, 1)]},
    );
    d.write();
    moves(
        "foes/bulb",
        "sway",
        {"sway": ("sway", True), "spit": ("spit", False), "hurt": ("hurt", False)},
        [
            (None, "hurt", "hurt", 0.0),
            (None, "spit", "spit", 0.05),
            ("spit", "sway", "done", 0.1),
            ("hurt", "sway", "done", 0.08),
        ],
    );
}

impl acolyte -> any {
    s = Sheet(190, 210);
    hem = [(20, 196), (52, 206), (84, 194), (116, 207), (150, 195), (176, 200)];
    o = np.concatenate([
        curve([(80, 8), (58, 50), (34, 120), hem[0]], False),
        np.array(hem[1:-1], `float),
        curve([hem[-1], (156, 116), (128, 50), (108, 8)], False),
    ]);
    s.solid(
        o,
        WEED,
        stuff="cloth",
        light=(-0.6, -0.6),
        round_=44,
        rough=0.1,
        grain=40,
        seed=9,
        brush=2,
        up=0.4,
    );
    for (x0, x1) in [(88, 56), (94, 98), (102, 142)] {
        strokes(
            s,
            [
                stroke(
                    [(x0, 30), ((x0 + x1) / 2, 110), (x1, 196)],
                    8,
                    (
                        lambda (v) -> any { math.sin(math.pi * min(1, v + 0.05)) }
                    ) as Callable,
                ),
            ],
            [WEED[0]],
            3,
        );
    }
    strokes(s, [stroke([(48, 118), (94, 132), (142, 116)], 11, (1, 1))], [BRASS[2]], 6);
    s.light_rim(WEED[4], 0.6, (-0.7, -0.7), 2.2);
    s.save("foes/acolyte_robe");
    s = Sheet(170, 190);
    s.solid(
        curve([(85, 58), (124, 84), (150, 158), (85, 176), (20, 158), (46, 84)]),
        [SOOT[0]] * 2 + [SOOT[1]],
        round_=20,
        brush=0,
        rough=0,
    );
    bell = curve([
        (85, 10),
        (106, 22),
        (122, 74),
        (150, 128),
        (156, 146),
        (85, 158),
        (14, 146),
        (20, 128),
        (48, 74),
        (64, 22),
    ]);
    s.solid(
        bell,
        BRASS,
        stuff="metal",
        light=(-0.6, -0.6),
        round_=40,
        rough=0.06,
        seed=4,
        brush=2,
        up=0.35,
        tone=-0.06,
    );
    strokes(s, [stroke([(18, 132), (85, 146), (152, 132)], 8, (1, 1))], [BRASS[3]], 4);
    strokes(s, [stroke([(46, 82), (85, 90), (124, 82)], 5, (1, 1))], [BRASS[1]], 3);
    s.solid(
        circle(85, 10, 9), BRASS, stuff="metal", round_=7, brush=0, rough=0, tone=0.1
    );
    s.lay(
        fill(
            s.h,
            s.w,
            curve([(56, 148), (85, 142), (122, 148), (112, 172), (85, 178), (62, 172)]),
        ),
        SOOT[0],
    );
    s.light_rim(BRASS[4], 0.5, (-0.6, -0.8), 2);
    eye(s, 104, 161, 6.5, ry=5);
    eye(s, 80, 162, 5.5, ry=4.5);
    s.save("foes/acolyte_head", glow=True);
    s = Sheet(330, 74);
    s.solid(
        stroke([(6, 40), (160, 38), (282, 38)], 10, (1, 0.9)),
        [hexc(c) for c in ("#1a1014", "#3a2420", "#6e4a34")],
        round_=5,
        brush=0,
        rough=0,
    );
    s.solid(
        curve([(270, 38), (296, 14), (324, 6), (316, 38), (324, 68), (296, 62)]),
        BRASS,
        stuff="metal",
        round_=10,
        brush=1,
        rough=0,
    );
    s.light_rim(BRASS[4], 0.5, (-0.2, -1), 1.4);
    s.save("foes/acolyte_pole");
    s = Sheet(52, 96);
    s.solid(
        stroke([(24, 8), (26, 50), (24, 84)], 30, (1, 0.62)),
        WEED,
        stuff="cloth",
        round_=13,
        brush=1,
        rough=0,
        tone=0.05,
    );
    s.solid(circle(24, 86, 9), SOOT[1:], stuff="shell", round_=7, brush=0, rough=0);
    s.light_rim(WEED[4], 0.5, (-0.8, -0.4), 1.5);
    s.save("foes/acolyte_arm");
    d = Doll("foes/acolyte", 185);
    d.bone("root", "", 0, 0).bone("robe", "root", 0, 0).bone(
        "chest", "robe", 0, 176
    ).bone("head", "chest", 6, 6).bone("arm", "chest", 16, -26).bone(
        "pole", "arm", 0, -76
    );
    d.part("pole", "pole", "foes/acolyte_pole", pivot=(0.42, 0.5));
    d.part("robe", "robe", "foes/acolyte_robe", (0, 0), (0.5, 0.02));
    d.part("arm", "arm", "foes/acolyte_arm", pivot=(0.48, 0.93));
    d.part("head", "head", "foes/acolyte_head", (0, -34), (0.5, 0.02));
    d.box("body", "robe", (-70, 0, 140, 330));
    d.box("blade", "pole", (20, -40, 180, 80), "lunge", 0.0, 0.26);
    d.clip(
        "walk",
        0.9,
        turn={
            "robe": [(0, -2), (0.45, 2)],
            "head": [(0, 4), (0.45, -2)],
            "arm": [(0, 18), (0.45, 26)],
            "pole": [(0, 44), (0.45, 40)],
        },
        move={"robe": [(0, 0, 0), (0.225, 0, 9), (0.45, 0, 0), (0.675, 0, 9)]},
    );
    d.clip(
        "ready",
        0.55,
        False,
        "smooth",
        turn={
            "robe": [(0, 0), (0.55, 14)],
            "head": [(0, 0), (0.55, -10)],
            "arm": [(0, 22), (0.55, -62)],
            "pole": [(0, 44), (0.55, 60)],
        },
        move={"root": [(0, 0, 0), (0.55, -26, -4)]},
    );
    d.clip(
        "lunge",
        0.42,
        False,
        "smooth",
        turn={
            "robe": [(0, -20), (0.3, -14), (0.42, 0)],
            "head": [(0, 12), (0.42, 0)],
            "arm": [(0, 88), (0.3, 80), (0.42, 22)],
            "pole": [(0, -76), (0.3, -70), (0.42, 40)],
        },
        move={"root": [(0, 34, -8), (0.42, 0, 0)]},
    );
    d.clip(
        "hurt",
        0.26,
        False,
        "smooth",
        turn={
            "robe": [(0, 18), (0.26, 0)],
            "head": [(0, 26), (0.26, 0)],
            "arm": [(0, 60), (0.26, 22)],
            "pole": [(0, 60), (0.26, 44)],
        },
    );
    d.write();
    moves(
        "foes/acolyte",
        "walk",
        {
            "walk": ("walk", True),
            "ready": ("ready", False),
            "lunge": ("lunge", False),
            "hurt": ("hurt", False),
        },
        [
            (None, "hurt", "hurt", 0.0),
            (None, "ready", "ready", 0.08),
            ("ready", "lunge", "done", 0.0),
            ("lunge", "walk", "done", 0.12),
            ("hurt", "walk", "done", 0.08),
        ],
    );
}

impl chime -> any {
    s = Sheet(170, 170);
    s.solid(
        curve([
            (85, 8),
            (112, 22),
            (132, 70),
            (160, 122),
            (166, 142),
            (85, 156),
            (4, 142),
            (10, 122),
            (38, 70),
            (58, 22),
        ]),
        [hexc(c) for c in ("#0b1730", "#1d3a5e", "#38708c", "#76b8bc", "#d8fff0")],
        stuff="metal",
        round_=46,
        rough=0.1,
        brush=2,
        up=0.4,
        seed=3,
    );
    strokes(
        s,
        [
            stroke([(10, 128), (85, 144), (160, 128)], 8, (1, 1)),
            stroke([(38, 74), (85, 82), (132, 74)], 5, (1, 1)),
        ],
        [hexc("#8fd8d0"), hexc("#1d3a5e")],
        4,
    );
    eye(s, 104, 104, 10, ry=13);
    eye(s, 70, 104, 8, ry=12);
    s.light_rim(hexc("#e8fff6"), 0.5, (-0.5, -0.9), 2);
    s.save("foes/chime_bell", glow=True);
    s = Sheet(40, 150);
    s.solid(
        stroke([(20, 4), (26, 50), (14, 100), (22, 146)], 13, (1, 0.1)),
        [hexc(c) for c in ("#132c52", "#2f6a96", "#8fd8f0")],
        round_=6,
        brush=0,
        rough=0,
    );
    s.glow = s.a * 0.35;
    s.save("foes/chime_tail", glow=True);
    d = Doll("foes/chime", 170);
    d.bone("root", "", 0, 0).bone("bell", "root", 0, 0);
    for (k, x) in enumerate((-40, -12, 16, 44)) {
        d.bone(f"tail{k}", "bell", x, -58);
        d.part(f"tail{k}", f"tail{k}", "foes/chime_tail", pivot=(0.5, 0.97));
    }
    d.part("bell", "bell", "foes/chime_bell");
    d.box("body", "bell", (-66, -84, 132, 160));
    t = (
        lambda (a, w) -> any {
            {
                f"tail{k}": [
                    (0, a * (1 if k % 2 else -1) * 0.5 + k * 3 - 5),
                    (w / 2, -a * (1 if k % 2 else -1) * 0.5 + k * 3 - 5),
                ]
                for k in range(4)
            }
        }
    ) as Callable;
    d.clip(
        "float",
        1.6,
        turn={"bell": [(0, -5), (0.8, 5)], **t(26, 1.6)},
        size={"bell": [(0, 1, 1), (0.8, 0.95, 1.06)]},
    );
    d.clip(
        "ring",
        0.9,
        False,
        "smooth",
        marks={"ring": [0.55]},
        turn={
            "bell": [(0, 0), (0.45, -26), (0.55, 22), (0.7, -14), (0.9, 0)],
            **t(60, 0.9),
        },
        size={"bell": [(0, 1, 1), (0.45, 0.86, 1.14), (0.55, 1.22, 0.86), (0.9, 1, 1)]},
    );
    d.clip(
        "hurt",
        0.24,
        False,
        "smooth",
        turn={"bell": [(0, 36), (0.24, 0)]},
        size={"bell": [(0, 1.2, 0.8), (0.24, 1, 1)]},
    );
    d.write();
    moves(
        "foes/chime",
        "float",
        {"float": ("float", True), "ring": ("ring", False), "hurt": ("hurt", False)},
        [
            (None, "hurt", "hurt", 0.0),
            (None, "ring", "ring", 0.05),
            ("ring", "float", "done", 0.1),
            ("hurt", "float", "done", 0.08),
        ],
    );
}

impl cinder -> any {
    s = Sheet(210, 210);
    pal = [hexc(c) for c in ("#140a10", "#2c1720", "#503038", "#8a6470")];
    r = rng(8);
    for k in range(15) {
        a = k / 15 * 2 * math.pi + r.normal() * 0.08;
        t = r.uniform(22, 36);
        p = [
            (105 + math.cos(a) * 62, 105 + math.sin(a) * 62),
            (
                105 + math.cos(a + 0.05) * (72 + t * 0.4),
                105 + math.sin(a + 0.05) * (72 + t * 0.4),
            ),
            (105 + math.cos(a + 0.16) * (72 + t), 105 + math.sin(a + 0.16) * (72 + t)),
        ];
        s.solid(
            stroke(p, 22, (1, 0.05)),
            [hexc(c) for c in ("#a82408", "#ff5a14", "#ffa83a", "#fff0b0")],
            round_=8,
            rough=0,
            brush=0,
            glow=0.9,
            tone=0.1,
        );
    }
    s.lay(fill(s.h, s.w, circle(105, 105, 73)), hexc("#ff6a1c"), 10, 0.9);
    for k in range(13) {
        (a, q) = (
            (k / 9 * 2 * math.pi, 49)
                if k < 9
                else ((k - 9) / 4 * 2 * math.pi + 0.4, 18)
        );
        (x, y, b) = (105 + math.cos(a) * q, 105 + math.sin(a) * q, 25 if k < 9 else 19);
        o = curve(
            [
                (
                    x + math.cos(v) * b * r.uniform(0.86, 1.04),
                    y + math.sin(v) * b * r.uniform(0.86, 1.04),
                )
                for v in np.linspace(0, 6.28, 7)[:-1]
            ],
            steps=2,
        );
        s.solid(
            o,
            pal,
            round_=14,
            rough=0.4,
            grain=14,
            brush=2,
            seed=k,
            up=0.4,
            glow=0.0,
            tone=0.04,
        );
    }
    s.light_rim(RIM, 0.7, (-0.5, -0.9), 2.2);
    s.save("foes/cinder", glow=True);
    s = Sheet(130, 90);
    for (x, w) in ((84, 17), (40, 14)) {
        s.lay(fill(90, 130, circle(x, 44, w + 7, w + 10)), hexc("#1a0a0c"), 6, 0.0);
        s.lay(fill(90, 130, circle(x, 46, w, w + 3)), hexc("#ffd060"), None, 1.0);
        s.lay(
            fill(90, 130, circle(x + 3, 47, w * 0.42, w * 0.6)),
            hexc("#3a0c06"),
            None,
            0.0,
        );
    }
    for (a, b) in (((20, 18), (58, 34)), ((108, 16), (68, 34))) {
        s.solid(
            stroke([a, b], 13, (0.7, 1)), pal, round_=6, rough=0, brush=0, tone=0.1
        );
    }
    s.save("foes/cinder_eyes", normal=False, glow=True);
    d = Doll("foes/cinder", 175);
    d.bone("root", "", 0, 0).bone("ball", "root", 0, 76).bone("face", "root", 10, 84);
    d.part("ball", "ball", "foes/cinder");
    d.part("face", "face", "foes/cinder_eyes");
    d.box("body", "ball", (-66, -70, 132, 140));
    d.clip(
        "roll",
        0.8,
        ease="linear",
        turn={"ball": [(0, 0), (0.2, -90), (0.4, -180), (0.6, -270), (0.8, -360)]},
    );
    d.clip(
        "swell",
        0.7,
        False,
        "smooth",
        marks={"burst": [0.68]},
        size={
            "root": [
                (0, 1, 1),
                (0.2, 1.15, 1.15),
                (0.3, 1.05, 1.05),
                (0.5, 1.3, 1.3),
                (0.58, 1.2, 1.2),
                (0.7, 1.6, 1.6),
            ],
        },
    );
    d.clip("hurt", 0.2, False, "smooth", size={"root": [(0, 1.25, 0.75), (0.2, 1, 1)]});
    d.write();
    moves(
        "foes/cinder",
        "roll",
        {"roll": ("roll", True), "swell": ("swell", False), "hurt": ("hurt", False)},
        [
            (None, "hurt", "hurt", 0.0),
            (None, "swell", "swell", 0.05),
            ("hurt", "roll", "done", 0.05),
        ],
    );
}

impl snuffer -> any {
    s = Sheet(560, 660);
    r = rng(77);
    hem = [(18, 612)]
        + [
            (
                18 + 524 * q / 26 + r.normal() * 5,
                650 + r.uniform(-8, 9) if q % 2 else 598 + r.uniform(-30, 26),
            )
            for q in range(1, 26)
        ]
        + [(544, 610)];
    o = np.concatenate([
        curve([(228, 14), (176, 110), (120, 300), (60, 520), hem[0]], False),
        np.array(hem[1:-1], `float),
        curve(
            [hem[-1], (516, 500), (462, 330), (424, 200), (372, 96), (334, 14)], False
        ),
    ]);
    s.solid(
        o,
        ROBE,
        stuff="cloth",
        light=(-0.6, -0.6),
        round_=120,
        rough=0.12,
        grain=90,
        seed=19,
        brush=4,
        up=0.35,
    );
    for (x0, x1, w) in [
        (240, 110, 22),
        (262, 190, 18),
        (284, 276, 24),
        (304, 360, 18),
        (322, 450, 22),
        (250, 60, 14),
        (326, 510, 14),
    ] {
        f = (lambda (v) -> any { math.sin(math.pi * min(1, v + 0.04)) }) as Callable;
        strokes(
            s,
            [stroke([(x0, 60), ((x0 + x1) / 2 + 6, 320), (x1, 640)], w, f)],
            [ROBE[0]],
            5,
        );
        strokes(
            s,
            [
                stroke(
                    [(x0 - 14, 80), ((x0 + x1) / 2 - 12, 320), (x1 - 18, 630)],
                    w * 0.45,
                    f,
                ),
            ],
            [mix(ROBE[2], ROBE[3], 0.6)],
            9,
        );
    }
    for q in range(7) {
        (x, y) = (90 + q * 62 + r.normal() * 16, r.uniform(470, 585));
        tear = curve([
            (x, y - 46),
            (x + 9, y),
            (x + 5, y + 34),
            (x - 7, y + 26),
            (x - 9, y - 4),
        ]);
        s.lay(fill(s.h, s.w, tear), ROBE[0] * 0.5);
        strokes(
            s, [stroke([(x - 11, y - 4), (x - 7, y + 28)], 3, (0.6, 0.6))], [ROBE[3]], 2
        );
    }
    for (y, a) in ((210, 1.0), (236, 0.7)) {
        strokes(
            s,
            [stroke([(150, y), (280, y + 34), (408, y)], 15 * a, (1, 1))],
            [BRASS[2] * a],
            10,
        );
    }
    flap = curve(
        [
            (296, 70),
            (396, 150),
            (452, 300),
            (478, 470),
            (470, 560),
            (436, 520),
            (404, 556),
            (392, 430),
            (352, 260),
        ],
        steps=6,
    );
    s.solid(
        flap,
        ROBE,
        stuff="cloth",
        light=(-0.6, -0.6),
        round_=40,
        rough=0.12,
        grain=60,
        seed=21,
        brush=4,
        up=0.4,
        tone=0.05,
    );
    strokes(
        s, [stroke([(330, 130), (404, 300), (432, 510)], 12, (0.4, 1))], [ROBE[0]], 5
    );
    s.solid(circle(280, 246, 26), BRASS, stuff="metal", round_=16, brush=1, rough=0);
    eye(s, 280, 246, 10);
    s.light_rim(ROBE[4], 0.8, (-0.7, -0.7), 4);
    s.light_rim(ROBE[4], 0.45, (0.9, -0.3), 3);
    s.save("boss/robe", glow=True);
    s = Sheet(420, 470);
    s.lay(
        fill(
            s.h,
            s.w,
            curve([
                (110, 330),
                (210, 300),
                (310, 330),
                (290, 430),
                (210, 452),
                (130, 430),
            ]),
        ),
        SOOT[0],
    );
    cone = curve([
        (210, 6),
        (228, 30),
        (252, 130),
        (310, 270),
        (392, 372),
        (396, 396),
        (210, 424),
        (24, 396),
        (28, 372),
        (110, 270),
        (168, 130),
        (192, 30),
    ]);
    s.solid(
        cone,
        BRASS,
        stuff="metal",
        light=(-0.6, -0.55),
        round_=110,
        rough=0.1,
        grain=60,
        seed=4,
        brush=4,
        up=0.3,
        tone=-0.1,
    );
    for (y, w, x) in ((388, 15, 188), (300, 8, 116), (160, 7, 50)) {
        strokes(
            s,
            [stroke([(210 - x, y - 14), (210, y + 16), (210 + x, y - 14)], w, (1, 1))],
            [BRASS[3]],
            9,
        );
        strokes(
            s,
            [stroke([(210 - x, y), (210, y + 30), (210 + x, y)], w * 0.6, (1, 1))],
            [BRASS[1]],
            5,
        );
    }
    r = rng(5);
    for k in range(11) {
        x = 60 + k * 30;
        s.solid(
            circle(x, 352 + 14 * math.sin(math.pi * (x - 60) / 300), 7),
            BRASS,
            stuff="metal",
            round_=5,
            brush=0,
            rough=0,
            tone=0.1,
        );
    }
    s.lay(
        fill(
            s.h,
            s.w,
            curve([
                (112, 408),
                (210, 392),
                (308, 408),
                (292, 440),
                (210, 456),
                (128, 440),
            ]),
        ),
        SOOT[0],
    );
    s.light_rim(BRASS[4], 0.5, (-0.6, -0.8), 3);
    for (x, rr, sd) in ((256, 17, 1), (196, 15, -1)) {
        eye(s, x, 428, rr, ry=rr * 0.8);
    }
    lit = np.zeros((s.h, s.w));
    for x in (256, 196) {
        lit = np.maximum(lit, fill(s.h, s.w, circle(x, 428, 20, 13)));
    }
    s.tint(EYE, 0.55, nd.gaussian_filter(lit, 20) * s.a);
    s.glow = np.maximum(s.glow, nd.gaussian_filter(lit, 16) * 0.5 * s.a);
    for (x, rr, sd) in ((256, 17, 1), (196, 15, -1)) {
        s.lay(
            fill(
                s.h,
                s.w,
                np.array(
                    [
                        (x - sd * (rr + 5), 426),
                        (x + sd * (rr + 6), 414),
                        (x + sd * (rr + 6), 404),
                        (x - sd * (rr + 5), 404),
                    ],
                    `float,
                ),
            ),
            SOOT[0],
            None,
            0.0,
        );
        s.glow *= 1
            - fill(
                s.h,
                s.w,
                np.array(
                    [
                        (x - sd * (rr + 5), 426),
                        (x + sd * (rr + 6), 414),
                        (x + sd * (rr + 6), 404),
                        (x - sd * (rr + 5), 404),
                    ],
                    `float,
                ),
            );
    }
    s.save("boss/head", glow=True);
    s = Sheet(120, 330);
    s.solid(
        stroke([(58, 200), (56, 270)], 26, (0.9, 0.8)),
        SOOT[1:],
        stuff="shell",
        round_=11,
        brush=1,
        rough=0,
    );
    s.solid(
        circle(56, 280, 27, 25), SOOT[1:], stuff="shell", round_=12, brush=1, rough=0
    );
    for k in range(4) {
        s.solid(
            stroke(
                [
                    (26, 274 + k * 12),
                    (44, 262 + k * 12),
                    (66, 262 + k * 12),
                    (84, 272 + k * 11),
                ],
                9.5,
                (0.8, 0.45),
            ),
            SOOT[1:],
            stuff="flesh",
            round_=5,
            brush=0,
            rough=0,
            tone=0.06 + 0.05 * k,
        );
        s.solid(
            circle(47, 262 + k * 12, 5.5),
            SOOT[1:],
            stuff="flesh",
            round_=5,
            brush=0,
            rough=0,
            tone=0.22,
        );
    }
    s.solid(
        stroke([(30, 300), (22, 284), (34, 268)], 11, (1, 0.5)),
        SOOT[1:],
        stuff="flesh",
        round_=5,
        brush=0,
        rough=0,
        tone=0.16,
    );
    cuff = [
        (56, 8),
        (86, 40),
        (92, 110),
        (104, 196),
        (114, 262),
        (96, 238),
        (88, 262),
        (70, 236),
        (58, 258),
        (42, 234),
        (26, 256),
        (8, 246),
        (18, 180),
        (26, 100),
        (30, 36),
    ];
    s.solid(
        np.concatenate([
            curve([cuff[0], cuff[1], cuff[2], cuff[3], cuff[4]], False),
            np.array(cuff[5:12], `float),
            curve(cuff[11:] + cuff[:1], False),
        ]),
        ROBE,
        stuff="cloth",
        round_=36,
        brush=3,
        rough=0.14,
        tone=0.04,
        up=0.35,
    );
    for (a, b_, c) in [
        ((58, 40), (74, 140), (92, 236)),
        ((52, 50), (52, 150), (56, 238)),
        ((46, 60), (34, 150), (26, 236)),
    ] {
        strokes(s, [stroke([a, b_, c], 8, (0.3, 1))], [ROBE[0]], 3);
        strokes(
            s,
            [
                stroke(
                    [(a[0] - 6, a[1]), (b_[0] - 6, b_[1]), (c[0] - 7, c[1])],
                    3.5,
                    (0.3, 1),
                ),
            ],
            [ROBE[3]],
            4,
        );
    }
    s.light_rim(ROBE[4], 0.6, (-0.8, -0.4), 2.5);
    s.save("boss/arm");
    s = Sheet(980, 230);
    s.solid(
        stroke([(10, 118), (400, 112), (770, 112)], 24, (0.8, 1)),
        [hexc(c) for c in ("#120b0e", "#2c1a18", "#5a3a2a", "#8e6444")],
        round_=11,
        brush=1,
        rough=0.1,
    );
    for x in (120, 330, 540, 740) {
        s.solid(
            np.array([(x, 94), (x + 26, 94), (x + 26, 132), (x, 132)], `float),
            BRASS,
            stuff="metal",
            round_=8,
            brush=0,
            rough=0,
        );
    }
    s.solid(
        curve([
            (752, 96),
            (800, 92),
            (900, 26),
            (960, 8),
            (972, 40),
            (974, 112),
            (972, 184),
            (960, 216),
            (900, 198),
            (800, 134),
            (752, 130),
        ]),
        BRASS,
        stuff="metal",
        light=(-0.4, -0.9),
        round_=52,
        brush=3,
        rough=0.08,
        tone=-0.04,
        up=0.5,
    );
    m = fill(
        s.h,
        s.w,
        curve([(950, 20), (972, 60), (974, 112), (972, 164), (950, 204), (938, 112)]),
    );
    s.lay(m, SOOT[0], None, 0.0);
    strokes(
        s,
        [
            stroke(
                [(955, 12), (969, 44), (973, 112), (969, 180), (955, 212)],
                8,
                (0.8, 0.8),
            ),
        ],
        [BRASS[3]],
        9,
    );
    s.light_rim(BRASS[4], 0.5, (-0.3, -1), 2);
    s.save("boss/staff");
    d = Doll("boss/snuffer", 150);
    d.bone("root", "", 0, 0).bone("robe", "root", 0, 0).bone(
        "chest", "robe", 0, 560
    ).bone("head", "chest", 0, 30).bone("arm_b", "chest", -90, -70).bone(
        "arm_a", "chest", 92, -70
    ).bone("staff", "arm_a", 0, -262);
    d.part("arm_b", "arm_b", "boss/arm", pivot=(0.5, 0.93), tint="[0.6, 0.6, 0.65]");
    d.part("staff", "staff", "boss/staff", pivot=(0.42, 0.5));
    d.part("arm_a", "arm_a", "boss/arm", pivot=(0.5, 0.93));
    d.part("robe", "robe", "boss/robe", (0, 0), (0.5, 0.02));
    d.part("head", "head", "boss/head", (0, -110), (0.5, 0.02));
    d.box("body", "robe", (-170, 30, 340, 900));
    d.box("blade", "staff", (240, -110, 330, 220), "sweep", 0.0, 0.24);
    d.box("blade", "staff", (240, -120, 330, 240), "slam", 0.0, 0.34);
    b = {
        "robe": [(0, -1.5), (1.4, 1.5)],
        "head": [(0, 2), (1.4, -3)],
        "arm_a": [(0, 14), (1.4, 18)],
        "arm_b": [(0, -12), (1.4, -8)],
        "staff": [(0, 70), (1.4, 72)],
    };
    d.clip("idle", 2.8, turn=b, move={"robe": [(0, 0, 10), (1.4, 0, 34)]});
    d.clip(
        "lift",
        0.62,
        False,
        "smooth",
        turn={
            "robe": [(0, 0), (0.62, 9)],
            "head": [(0, 0), (0.62, 10)],
            "arm_a": [(0, 14), (0.62, 164)],
            "staff": [(0, 70), (0.62, 0)],
            "arm_b": [(0, -10), (0.62, -40)],
        },
        move={"robe": [(0, 0, 20), (0.62, -30, 52)]},
    );
    d.clip(
        "slam",
        0.75,
        False,
        "smooth",
        marks={"land": [0.09]},
        turn={
            "robe": [(0, 9), (0.09, -20), (0.55, -18), (0.75, 0)],
            "head": [(0, 6), (0.09, 14), (0.75, 0)],
            "arm_a": [(0, 164), (0.09, 62), (0.55, 60), (0.75, 14)],
            "staff": [(0, 0), (0.09, -58), (0.55, -58), (0.75, 70)],
            "arm_b": [(0, -40), (0.09, 30), (0.75, -10)],
        },
        move={"robe": [(0, -30, 50), (0.09, 44, -6), (0.55, 40, 0), (0.75, 0, 10)]},
    );
    d.clip(
        "draw",
        0.55,
        False,
        "smooth",
        turn={
            "robe": [(0, 0), (0.55, 12)],
            "head": [(0, 0), (0.55, -8)],
            "arm_a": [(0, 14), (0.55, -84)],
            "staff": [(0, 70), (0.55, 76)],
            "arm_b": [(0, -10), (0.55, 20)],
        },
        move={"robe": [(0, 0, 20), (0.55, -40, 0)]},
    );
    d.clip(
        "sweep",
        0.6,
        False,
        "smooth",
        turn={
            "robe": [(0, 12), (0.12, -16), (0.42, -14), (0.6, 0)],
            "head": [(0, 0), (0.12, 12), (0.6, 0)],
            "arm_a": [(0, -84), (0.12, 76), (0.42, 82), (0.6, 14)],
            "staff": [(0, 60), (0.12, -70), (0.42, -74), (0.6, 70)],
            "arm_b": [(0, 20), (0.12, -40), (0.6, -10)],
        },
        move={"robe": [(0, -40, 0), (0.12, 60, 0), (0.6, 0, 10)]},
    );
    d.clip(
        "call",
        1.3,
        False,
        "smooth",
        marks={"call": [0.6]},
        turn={
            "robe": [(0, 0), (0.5, 4), (1.3, 0)],
            "head": [(0, 0), (0.5, 20), (1.0, 18), (1.3, 0)],
            "arm_a": [(0, 14), (0.5, 120), (1.0, 124), (1.3, 14)],
            "arm_b": [(0, -10), (0.5, -128), (1.0, -132), (1.3, -10)],
            "staff": [(0, 70), (0.5, -10), (1.0, -8), (1.3, 70)],
        },
        move={"robe": [(0, 0, 10), (0.5, 0, 70), (1.3, 0, 10)]},
    );
    d.clip(
        "stagger",
        0.5,
        False,
        "smooth",
        turn={
            "robe": [(0, 14), (0.5, 0)],
            "head": [(0, 24), (0.5, 0)],
            "arm_a": [(0, 60), (0.5, 14)],
            "staff": [(0, 40), (0.5, 70)],
        },
    );
    d.clip(
        "fall",
        2.6,
        False,
        "smooth",
        turn={
            "robe": [(0, 0), (0.3, 12), (0.6, -8), (2.6, -34)],
            "head": [(0, 0), (0.3, 30), (0.8, -20), (2.6, -64)],
            "arm_a": [(0, 14), (0.4, 120), (2.6, 30)],
            "arm_b": [(0, -10), (0.4, -120), (2.6, -20)],
            "staff": [(0, 70), (0.4, 10), (2.6, 110)],
        },
        move={"robe": [(0, 0, 20), (0.4, 0, 60), (2.6, 60, -260)]},
    );
    d.write();
    moves(
        "boss/snuffer",
        "idle",
        {
            "idle": ("idle", True),
            "lift": ("lift", False),
            "slam": ("slam", False),
            "draw": ("draw", False),
            "sweep": ("sweep", False),
            "call": ("call", False),
            "stagger": ("stagger", False),
            "fall": ("fall", False),
        },
        [
            (None, "fall", "fall", 0.1),
            (None, "stagger", "stagger", 0.0),
            (None, "lift", "lift", 0.12),
            (None, "draw", "draw", 0.12),
            (None, "call", "call", 0.15),
            ("lift", "slam", "done", 0.0),
            ("draw", "sweep", "done", 0.0),
            ("slam", "idle", "done", 0.2),
            ("sweep", "idle", "done", 0.2),
            ("call", "idle", "done", 0.2),
            ("stagger", "idle", "done", 0.12),
        ],
    );
}

impl run(want: list[str]) {
    for (n, f) in ALL.items() {
        if not want or n in want {
            f();
        }
    }
}
