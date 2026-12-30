impl rgba(s) -> any {
    return (
        np.concatenate(
            [np.clip(spread(s.rgb, s.a), 0, 1), np.clip(s.a, 0, 1)[..., None]], -1
        )
            * 255
        + 0.5
    ).astype(np.uint8);
}

impl aseprite -> any {
    body: any;
    (w, h, n) = (96, 84, 8);
    frames: any = [];
    for f in range(n) {
        t = f / 6;
        open_ = 0.42 + 0.58 * abs(math.cos(math.pi * t))
            if f < 6
            else (0.52, 0.46)[f - 6];
        wing = Sheet(w, h);
        blue = [hexc(c) for c in ("#173a78", "#3f93d8", "#a4e6fb", "#f4ffff")];
        for shared sd in (-1, 1) {
            at = (
                lambda (q) -> any { (48 + sd * q[0] * open_, 42 + q[1]) }
            ) as Callable;
            for (outline, veins) in (
                (
                    [
                        (1, 2),
                        (12, 4),
                        (24, 6),
                        (27, 15),
                        (20, 27),
                        (15, 24),
                        (8, 18),
                        (3, 10),
                    ],
                    [(22, 11), (18, 22), (10, 16)],
                ),
                (
                    [
                        (0, -4),
                        (10, -22),
                        (26, -35),
                        (42, -34),
                        (38, -22),
                        (33, -10),
                        (20, -1),
                        (6, 3),
                    ],
                    [(38, -31), (34, -18), (24, -5)],
                ),
            ) {
                o = curve([at(q) for q in outline]);
                wing.solid(o, blue, round_=9, brush=1, rough=0, up=0.6);
                strokes(
                    wing,
                    [
                        stroke(
                            [at((1, 0)), at(((q)[0] * 0.55, (q)[1] * 0.55 - 1)), at(q)],
                            1.8,
                            (1, 0.5),
                        )
                        for q in veins
                    ],
                    [blue[0]] * 3,
                    1,
                );
                ring = np.vstack([o, o[:1]]);
                strokes(
                    wing,
                    [stroke([`tuple(v) for v in ring[::4]], 3.2, (1, 1))],
                    [blue[0]],
                    1,
                );
            }
        }
        body = Sheet(w, h);
        body.solid(
            stroke(
                [(48, 26), (48, 44), (48, 60)],
                7,
                (
                    lambda (v) -> any { math.sin(math.pi * min(1, 0.2 + v * 0.8)) }
                ) as Callable,
            ),
            [hexc("#122038"), hexc("#2a4468"), hexc("#7fb0d8")],
            round_=4,
            brush=0,
            rough=0,
        );
        for shared sd in (-1, 1) {
            strokes(
                body,
                [
                    stroke(
                        [(48, 28), (48 + sd * 5, 18), (48 + sd * 10, 14)], 2, (1, 0.5)
                    ),
                ],
                [hexc("#2a4468")],
            );
        }
        frames.append((wing, body));
    }
    def chunk(kind, data) -> any {
        return struct.pack("<IH", len(data) + 6, kind) + data;
    }
    def text(t) -> any {
        b = t.encode();
        return struct.pack("<H", len(b)) + b;
    }
    out = b"";
    for (f, layers) in enumerate(frames) {
        ch: any = [];
        if f == 0 {
            for name in ("wings", "body") {
                ch.append(
                    chunk(
                        8196,
                        struct.pack("<HHHHHHB3x", 1, 0, 0, 0, 0, 0, 255) + text(name),
                    ),
                );
            }
            tags = [("fly", 0, 5), ("rest", 6, 7)];
            ch.append(
                chunk(
                    8216,
                    struct.pack("<H8x", len(tags))
                        + (b"").join(
                            struct.pack("<HHBH6x3xx", a, b, 0, 0) + text(t)
                            for (t, a, b) in tags,
                        ),
                ),
            );
            ch.append(
                chunk(
                    8226,
                    struct.pack("<III", 1, 2, 0)
                        + text("pivot")
                        + struct.pack("<IiiII", 0, 0, 0, w, h)
                        + struct.pack("<ii", 48, 44),
                ),
            );
            ch.append(
                chunk(
                    8226,
                    struct.pack("<III", 1, 0, 0)
                        + text("body")
                        + struct.pack("<IiiII", 0, 38, 20, 20, 44),
                ),
            );
        }
        for (k, s) in enumerate(layers) {
            px = rgba(s);
            (ys, xs) = np.where(px[..., 3] > 0);
            (y0, y1, x0, x1) = (ys.min(), ys.max() + 1, xs.min(), xs.max() + 1);
            c = px[y0:y1, x0:x1];
            ch.append(
                chunk(
                    8197,
                    struct.pack("<HhhBHh5x", k, `int(x0), `int(y0), 255, 2, 0)
                        + struct.pack("<HH", c.shape[1], c.shape[0])
                        + zlib.compress(c.tobytes()),
                ),
            );
            if f == 3 and k == 0 {
                ch.append(chunk(8224, struct.pack("<I", 1) + text("flap")));
            }
        }
        body = (b"").join(ch);
        out += struct.pack(
            "<IHHH2xI", len(body) + 16, 61946, len(ch), 60 if f < 6 else 700, len(ch)
        )
            + body;
    }
    head = struct.pack(
        "<IHHHHHIH8xB3xHBBhhHH84x",
        128 + len(out),
        42464,
        n,
        w,
        h,
        32,
        1,
        60,
        0,
        0,
        1,
        1,
        0,
        0,
        0,
        0,
    );
    open(os.path.join(RAW, "flutter.aseprite"), "wb").write(head + out);
}

impl packbits(row) -> any {
    (out, i) = (b"", 0);
    row = `bytes(row);
    while i < len(row) {
        j = i;
        while j + 1 < len(row) and row[j + 1] == row[i] and j - i < 127 {
            j += 1;
        }
        if j - i >= 2 {
            out += `bytes([257 - (j - i + 1), row[i]]);
            i = j + 1;
            continue;
        }
        k = i;
        while k < len(row)
            and k - i < 128
            and not (k + 2 < len(row) and row[k] == row[k + 1] == row[k + 2])
        {
            k += 1;
        }
        out += `bytes([k - i - 1]) + row[i:k];
        i = k;
    }
    return out;
}

impl psd -> any {
    (w, h) = (900, 640);
    pal = [hexc(c) for c in ("#0a1530", "#1a3360", "#3a6a98", "#7fb4cc", "#dff6ee")];
    gold = [hexc(c) for c in ("#4a2c10", "#a06a24", "#e8b454", "#fff0b8")];
    slab = Sheet(w, h);
    slab.solid(
        curve([
            (20, 40),
            (450, 14),
            (880, 40),
            (890, 330),
            (872, 612),
            (450, 630),
            (28, 608),
            (10, 320),
        ]),
        pal[:4],
        round_=36,
        grain=60,
        rough=0.3,
        seed=3,
        brush=5,
        up=0.2,
        tone=-0.1,
    );
    frame_ = Sheet(w, h);
    for (inset, wd) in ((44, 16), (74, 6)) {
        o = [
            (inset, inset + 10),
            (w - inset, inset + 10),
            (w - inset, h - inset),
            (inset, h - inset),
            (inset, inset + 10),
        ];
        for (a, b) in zip(o, o[1:]) {
            frame_.solid(
                stroke([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], wd, (1, 1)),
                gold,
                round_=wd / 2,
                brush=1,
                rough=0.1,
                tone=-0.08,
            );
        }
    }
    figures = Sheet(w, h);
    crowd = [
        (150, 0.98, 1),
        (262, 0.76, 1),
        (384, 1.16, 1),
        (508, 0.88, 0),
        (622, 1.05, 1),
        (748, 0.66, 1),
    ];
    for (k, (x, s_, lit)) in enumerate(crowd) {
        head = 540 - 236 * s_;
        lean = 10 * math.sin(k * 2.1);
        figures.solid(
            curve([
                (x + lean, head + 8),
                (x + lean + 32 * s_, head + 74 * s_),
                (x + 54 * s_, 540),
                (x - 54 * s_, 540),
                (x + lean - 32 * s_, head + 74 * s_),
            ]),
            [pal[0], pal[1], pal[2]],
            round_=20,
            brush=2,
            rough=0.1,
            seed=k,
        );
        figures.solid(
            curve([
                (x + lean + 26 * s_ * math.cos(q), head + 30 * s_ * math.sin(q))
                for q in np.linspace(0, 6.28, 10)[:-1]
            ]),
            [pal[2], pal[3], pal[4]] if lit else [pal[0], pal[1], pal[2]],
            round_=16,
            brush=1,
            rough=0,
        );
        for d in (-1, 1) {
            figures.lay(
                fill(
                    h,
                    w,
                    curve([
                        (
                            x + lean + d * 9 * s_ + 4 * math.cos(q),
                            head + 3 + 7 * s_ * math.sin(q),
                        )
                        for q in np.linspace(0, 6.28, 8)[:-1]
                    ]),
                ),
                pal[0],
            );
        }
    }
    for ((x, s_, lit), (x2, s2, _)) in zip(crowd, crowd[1:]) {
        (y, y2) = (540 - 120 * s_, 540 - 120 * s2);
        figures.solid(
            stroke(
                [
                    (x + 24 * s_, y),
                    (x + 42 * s_, y + 24),
                    ((x + x2) / 2, max(y, y2) + 30),
                ],
                17,
                (1, 0.6),
            ),
            [pal[0], pal[1], pal[2]],
            round_=7,
            brush=1,
            rough=0.1,
        );
        figures.solid(
            stroke(
                [
                    (x2 - 24 * s2, y2),
                    (x2 - 42 * s2, y2 + 24),
                    ((x + x2) / 2, max(y, y2) + 30),
                ],
                17,
                (1, 0.6),
            ),
            [pal[0], pal[1], pal[2]],
            round_=7,
            brush=1,
            rough=0.1,
        );
    }
    flames = Sheet(w, h);
    for (k, (x, s_, lit)) in enumerate(crowd) {
        if lit {
            x += 10 * math.sin(k * 2.1);
            y = 540 - 236 * s_ - 30 * s_;
            flames.solid(
                curve([
                    (x + 5, y - 74 * s_),
                    (x + 20 * s_, y - 22 * s_),
                    (x + 15 * s_, y + 6),
                    (x - 15 * s_, y + 6),
                    (x - 20 * s_, y - 22 * s_),
                ]),
                [hexc(c) for c in ("#c8480c", "#ff9a34", "#ffd878", "#fffbe0")],
                round_=14,
                brush=1,
                rough=0,
            );
        }
    }
    for (k, (x, s_, lit)) in enumerate(crowd) {
        for d in (-0.5, 0.0, 0.5) {
            strokes(
                figures,
                [
                    stroke(
                        [
                            (x + d * 20 * s_, 540 - 160 * s_),
                            (x + d * 60 * s_, 540 - 70 * s_),
                            (x + d * 84 * s_, 538),
                        ],
                        5,
                        (0.3, 1),
                    ),
                ],
                [pal[0]],
                3,
            );
            strokes(
                figures,
                [
                    stroke(
                        [
                            (x + d * 20 * s_ - 5, 540 - 150 * s_),
                            (x + d * 60 * s_ - 6, 540 - 70 * s_),
                            (x + d * 84 * s_ - 7, 536),
                        ],
                        2.4,
                        (0.3, 1),
                    ),
                ],
                [pal[3]],
                4,
            );
        }
    }
    worn = noise(h, w, 90, 41, 4) + 0.7 * noise(h, w, 16, 42, 3);
    chips = smooth(0.46, 0.4, worn);
    edge_ = np.minimum(
        np.minimum(np.arange(w)[None, :], w - np.arange(w)[None, :]),
        np.minimum(np.arange(h)[:, None], h - np.arange(h)[:, None]),
    );
    frame_.a = frame_.a * smooth(0.22, 0.12, worn);
    figures.a = figures.a * (0.35 + 0.65 * chips);
    slab.a = slab.a * smooth(-4, 4, edge_ - 26 - 50 * np.maximum(0, worn));
    for c in (
        [(880, 90), (760, 150), (700, 250), (560, 300), (520, 430)],
        [(20, 420), (120, 400), (180, 480), (300, 520)],
        [(700, 250), (740, 360), (700, 470), (760, 600)],
    ) {
        strokes(slab, [stroke(c, 7, (1, 0.3))], [pal[0] * 0.5], 2);
        strokes(
            slab, [stroke([(x + 4, y + 4) for (x, y) in c], 2.5, (1, 0.3))], [pal[3]], 2
        );
    }
    light = Sheet(w, h);
    (yy, xx) = np.mgrid[0:h, 0:w];
    g = np.zeros((h, w));
    for (x, s_, lit) in crowd {
        g += lit
            * np.exp(
                -(
                    ((xx - x) / (60 * s_)) ** 2
                    + ((yy - 540 + 290 * s_) / (64 * s_)) ** 2
                ),
            );
    }
    light.rgb[:] = hexc("#ffb050");
    light.a = np.clip(g * 0.26, 0, 0.4);
    layers = [
        ("Slab", slab, 255, b"norm"),
        ("Frame", frame_, 255, b"norm"),
        ("Carriers", figures, 235, b"norm"),
        ("Flames", flames, 255, b"norm"),
        ("Glow", light, 200, b"scrn"),
    ];
    (recs, chans) = (b"", b"");
    for (name, s, op, blend) in layers {
        px = rgba(s);
        (ys, xs) = np.where(px[..., 3] > 0);
        (y0, y1, x0, x1) = (
            `int(ys.min()),
            `int(ys.max()) + 1,
            `int(xs.min()),
            `int(xs.max()) + 1,
        );
        c = px[y0:y1, x0:x1];
        parts: any = [];
        for (cid, lane) in ((-1, 3), (0, 0), (1, 1), (2, 2)) {
            rows = [packbits(r) for r in (c)[..., lane]];
            parts.append((
                cid,
                struct.pack(">H", 1)
                    + (b"").join(struct.pack(">H", len(r)) for r in rows)
                    + (b"").join(rows),
            ));
        }
        nm = name.encode();
        nm = `bytes([len(nm)]) + nm;
        nm += b"\x00" * (-len(nm) % 4);
        uni = name.encode("utf-16-be");
        luni = b"8BIMluni"
            + struct.pack(">I", 4 + len(uni) + (len(uni) % 4 and 2))
            + struct.pack(">I", len(name))
            + uni
            + (b"\x00\x00" if len(uni) % 4 else b"");
        extra = struct.pack(">I", 0) + struct.pack(">I", 0) + nm + luni;
        recs += struct.pack(">iiiiH", y0, x0, y1, x1, 4)
            + (b"").join(struct.pack(">hI", cid, len(d)) for (cid, d) in parts)
            + b"8BIM"
            + blend
            + `bytes([op, 0, 0, 0])
            + struct.pack(">I", len(extra))
            + extra;
        chans += (b"").join(d for (_, d) in parts);
    }
    info = struct.pack(">h", len(layers)) + recs + chans;
    info += b"\x00" * (len(info) % 2);
    mask = struct.pack(">I", len(info)) + info + struct.pack(">I", 0);
    flat = np.zeros((h, w, 3), np.uint8);
    out = b"8BPS"
        + struct.pack(">H6xHIIHH", 1, 3, h, w, 8, 3)
        + struct.pack(">I", 0)
        + struct.pack(">I", 0)
        + struct.pack(">I", len(mask))
        + mask
        + struct.pack(">H", 0)
        + flat.transpose(2, 0, 1).tobytes();
    open(os.path.join(RAW, "mural.psd"), "wb").write(out);
}

impl spine -> any {
    x: any;
    y: any;
    (L, H, N) = (760, 130, 9);
    s = Sheet(L, H);
    prof = (
        lambda (v) -> any {
            math.sin(math.pi * min(1, 0.1 + v * 0.9)) ** 0.6 * (1 - 0.55 * v)
        }
    ) as Callable;
    skin = [hexc(c) for c in ("#081226", "#12304e", "#235d78", "#4fa3a8", "#b8ece0")];
    back = [
        (150, 26),
        (200, 6),
        (262, 18),
        (330, 8),
        (400, 22),
        (470, 16),
        (540, 34),
        (610, 36),
        (680, 52),
        (758, 64),
    ];
    crest = curve(back + [(680, 66), (400, 62), (160, 56)], steps=6);
    s.solid(
        crest, [skin[1], skin[2], skin[3]], stuff="wing", round_=16, brush=0, rough=0.1
    );
    s.a *= 0.8;
    for q in range(22) {
        x = 164 + q * 26;
        strokes(
            s,
            [
                stroke(
                    [(x, 60), (x + 6, 40 + q * 0.6), (x + 16, 18 + q * 1.9)],
                    3,
                    (1, 0.3),
                ),
            ],
            [skin[1]],
            2,
        );
    }
    cut = s.a * fill(H, L, crest);
    s.a = np.minimum(s.a, cut);
    body = [
        (10, 62),
        (30, 40),
        (74, 27),
        (128, 27),
        (250, 33),
        (400, 40),
        (560, 50),
        (754, 63),
        (560, 78),
        (400, 92),
        (250, 101),
        (150, 102),
        (96, 100),
        (60, 90),
        (26, 84),
        (16, 74),
    ];
    s.solid(
        curve(body),
        skin,
        stuff="flesh",
        light=(-0.2, -0.95),
        round_=38,
        grain=40,
        rough=0.1,
        up=0.7,
    );
    for q in range(30) {
        x = 130 + q * 20 + 5 * math.sin(q * 2.3);
        y = 50 + 6 * math.sin(q * 1.7) + q * 0.4;
        rr = 5.5 - q * 0.13;
        m = fill(
            H,
            L,
            curve([
                (x + rr * 1.4 * math.cos(a), y + rr * math.sin(a))
                for a in np.linspace(0, 6.28, 9)[:-1]
            ]),
        )
            * s.a;
        s.lay(m * 0.6, skin[4]);
    }
    maw = curve([(8, 66), (40, 70), (92, 66), (70, 82), (34, 88), (16, 80)], steps=6);
    s.lay(fill(H, L, maw) * s.a, hexc("#3a0f22"));
    for q in range(8) {
        x = 16 + q * 9;
        s.lay(
            fill(
                H,
                L,
                np.array(
                    [
                        (x, 66 + q * 0.35),
                        (x + 3.4 + q % 3, 76 - q * 0.5),
                        (x + 6.5, 67 + q * 0.2),
                    ],
                    `float,
                ),
            ),
            hexc("#dff4ea"),
        );
        s.lay(
            fill(
                H,
                L,
                np.array(
                    [
                        (x + 3, 85 - q * 0.9),
                        (x + 6, 76 - q * 0.3),
                        (x + 9, 84 - q * 1.2),
                    ],
                    `float,
                ),
            )
                * s.a,
            hexc("#b4d4d0"),
        );
    }
    for q in range(3) {
        strokes(
            s,
            [
                stroke(
                    [(112 + q * 13, 52), (120 + q * 13, 66), (112 + q * 13, 82)],
                    4,
                    (0.3, 0.3),
                ),
            ],
            [skin[0]],
            2,
        );
    }
    s.shaded("#4a6a9a", 0.7, (-3, -13), 2.5);
    import from foes { eye }
    eye(s, 62, 54, 9, hexc("#ffe08a"));
    s.lay(
        fill(
            H,
            L,
            curve([
                (62 + 2.6 * math.cos(a), 54 + 6.4 * math.sin(a))
                for a in np.linspace(0, 6.28, 9)[:-1]
            ]),
        ),
        skin[0],
    );
    s.ink(4.0);
    fin = Sheet(120, 110);
    fin.solid(
        curve([(10, 100), (40, 30), (100, 6), (92, 54), (60, 96)]),
        [hexc(c) for c in ("#123a66", "#2c86a8", "#a8f0e8")],
        round_=12,
        brush=1,
        rough=0.1,
    );
    for k in range(5) {
        strokes(
            fin,
            [stroke([(16, 98), (50, 60 - k * 4), (96, 14 + k * 16)], 3, (1, 0.3))],
            [hexc("#123a66")],
            3,
        );
    }
    page = np.zeros((256, 1024, 4), np.uint8);
    page[4:4 + H, 4:4 + L] = rgba(s);
    f = rgba(fin);
    turned = np.rot90(f, 1);
    page[4:4 + turned.shape[0], 800:800 + turned.shape[1]] = turned;
    Image.fromarray(page, "RGBA").save(os.path.join(RAW, "eel.png"));
    open(os.path.join(RAW, "eel.atlas"), "w").write(
        f"eel.png\n"
        f"size:1024,256\n"
        f"filter:Linear,Linear\n"
        f"body\n"
        f"bounds:4,4,{L},{H}\n"
        f"fin\n"
        f"bounds:800,4,120,110\n"
        f"rotate:90\n",
    );
    seg = (L - 60) / N;
    bones: list[any] = [{"name": "root"}];
    for k in range(N) {
        bone: dict[str, any] = {
            "name": f"seg{k}",
            "parent": "root" if k == 0 else f"seg{k - 1}",
        };
        bone["x"] = L / 2 - 30 if k == 0 else -seg;
        bones.append(bone);
    }
    bones.append({"name": "fin", "parent": "seg2", "y": 20});
    bones.append({"name": "fin_low", "parent": "seg3", "y": -16, "scaleY": -1});
    (cols, rows) = (19, 3);
    (uvs, verts, tris) = ([], [], []);
    for i in range(cols) {
        for j in range(rows) {
            (u, v) = (i / (cols - 1), j / (rows - 1));
            uvs += [round(u, 4), round(v, 4)];
            (x, y) = (L / 2 - u * L, H / 2 - v * H);
            t = max(0, min(N - 1.001, (L / 2 - 30 - x) / seg));
            k = `int(t);
            fr = t - k;
            row: any = [];
            for (joint, sh) in ((k, 1 - fr), (k + 1, fr)) {
                if sh > 0.001 and joint < N {
                    row += [
                        joint + 1,
                        round(x - (L / 2 - 30 - joint * seg), 2),
                        round(y, 2),
                        round(sh, 4),
                    ];
                }
            }
            verts += [len(row) // 4] + row;
        }
    }
    for i in range(cols - 1) {
        for j in range(rows - 1) {
            a = i * rows + j;
            tris += [a, a + 1, a + rows, a + rows, a + 1, a + rows + 1];
        }
    }
    def swim(length, amp) -> any {
        out: any = {};
        for k in range(N) {
            keys: any = [];
            for q in range(5) {
                t = q / 4 * length;
                keys.append({
                    "time": round(t, 4),
                    "value": round(
                        amp
                            * (0.4 + k * 0.13)
                            * math.sin(q / 4 * 2 * math.pi - k * 0.85),
                        3,
                    ),
                });
            }
            for (before, after) in zip(keys, keys[1:]) {
                d = after["time"] - before["time"];
                before["curve"] = [
                    before["time"] + d * 0.36,
                    before["value"],
                    after["time"] - d * 0.36,
                    after["value"],
                ];
            }
            out[f"seg{k}"] = {"rotate": keys};
        }
        out["fin"] = {
            "rotate": [
                {"value": -12},
                {"time": length / 2, "value": 16},
                {"time": length, "value": -12},
            ],
        };
        return out;
    }
    data = {
        "skeleton": {"spine": "4.1.0", "width": L, "height": H},
        "bones": bones,
        "slots": [
            {"name": "fin_low", "bone": "fin_low", "attachment": "fin"},
            {"name": "body", "bone": "root", "attachment": "body"},
            {"name": "fin", "bone": "fin", "attachment": "fin"},
        ],
        "skins": [
            {
                "name": "default",
                "attachments": {
                    "body": {
                        "body": {
                            "type": "mesh",
                            "uvs": uvs,
                            "vertices": verts,
                            "triangles": tris,
                            "hull": 2 * cols,
                            "width": L,
                            "height": H,
                        },
                    },
                    "fin": {"fin": {"x": 20, "y": 36, "width": 120, "height": 110}},
                    "fin_low": {
                        "fin": {
                            "x": 20,
                            "y": 36,
                            "scaleX": 0.8,
                            "scaleY": 0.8,
                            "width": 120,
                            "height": 110,
                        },
                    },
                },
            },
        ],
        "animations": {
            "swim": {
                "bones": swim(1.8, 13),
                "events": [{"time": 0.9, "name": "Turn Over"}],
            },
            "dart": {"bones": swim(0.7, 20)},
        },
        "events": {"Turn Over": {}},
    };
    json.dump(data, open(os.path.join(RAW, "eel.json"), "w"));
}

impl run(want: list[str]) {
    os.makedirs(RAW, exist_ok=True);
    aseprite();
    psd();
    spine();
}
