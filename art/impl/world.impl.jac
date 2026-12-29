impl val(v) -> any {
    if isinstance(v, `bool) {
        return "true" if v else "false";
    }
    if isinstance(v, (`list, `tuple)) {
        return "[" + ", ".join(val(x) for x in v) + "]";
    }
    if isinstance(v, `str) {
        return json.dumps(v);
    }
    if isinstance(v, `int) {
        return `str(v);
    }
    return repr(round(`float(v), 4));
}

impl Scene.init(path: str) {
    self.path = path;
    self.rows = [];
    self.count = {};
}

impl Scene.add(
    id, at := (0, 0, 0), turn := None, size := None, name := None, **parts
) -> any {
    if id in self.count {
        self.count[id] += 1;
        id = f"{id}-{self.count[id]}";
    } else {
        self.count[id] = 1;
    }
    out = [
        "[[entity]]",
        f"id = {val(id)}",
        f"name = {val(name or id)}",
        f"at = {val([`float(v) for v in at])}",
    ];
    if turn {
        out.append(f"turn = {val([`float(v) for v in turn])}");
    }
    if size {
        out.append(f"size = {val([`float(v) for v in size])}");
    }
    for (kind, fields) in parts.items() {
        out += ["", f"[entity.{kind}]"] + [
            f"{k} = {val(v)}"
            for (k, v) in fields.items()
        ];
    }
    self.rows.append(("\n").join(out) + "\n");
    return id;
}

impl Scene.write -> any {
    p = os.path.join(ROOT, self.path);
    os.makedirs(os.path.dirname(p), exist_ok=True);
    open(p, "w").write("format = 1\n\n" + ("\n").join(self.rows));
}

impl z_of(more) -> any {
    return `float(more.get("z", 0.0)) + 0.01;
}

impl pts(*xy as tuple) -> any {
    return [`float(v) for p in xy for v in p];
}

impl bank(
    s, id, kind, points, z := 0.0, solid := True, grows := True, art := True, **more
) -> any {
    fields = {
        "points": pts(*points),
        "fill": f"ground/{kind}_in",
        "top": f"ground/{kind}_top",
        "side": f"ground/{kind}_side",
        "dots": 110.0,
        "lip": 0.3125,
        "inside": [0.62, 0.68, 0.76],
        "fade": 2.4,
    };
    if not art {
        for name in ("fill", "top", "side") {
            del fields[name];
        }
    }
    if grows {
        fields.update(
            grows=[f"flora/{kind}_grass{k}" for k in (1, 2, 3, 4, 1, 2)] + [
                f"flora/{kind}_fern2",
            ],
            every=0.42,
            vary=0.45,
            sway=0.09,
            spread=0.35,
        );
    }
    fields.update(more);
    parts = {"Bank": fields};
    if solid {
        parts["Body"] = {};
    }
    return s.add(id, (0, 0, z), **parts);
}

impl World.back(land, id, at, turn := None, **sprite) -> any {
    self.add(id, at, turn=turn, Sprite={"order": -20, **sprite}, Back={"land": land});
}

impl World.deep(
    land, x0, x1, y, seed, art := None, far_y := None, tall := 76.0, density := 1.0
) -> any {
    art = art or land;
    air = KIND_AIR[land];
    r = rng(seed);
    mid = (x0 + x1) / 2;
    half = (x1 - x0) / 2 * 0.19 + 60;
    wide = tall * 2048 / 1152;
    n = `int(math.ceil(half * 2 / wide)) + 1;
    for k in range(n) {
        x = mid - wide * (n - 1) / 2 + k * wide;
        self.back(
            land,
            f"{land}-far",
            (x, far_y if far_y is not None else y + 3, 60),
            image=f"back/{art}_far",
            wide=wide * 1.002,
            lit=0.0,
            haze=0.0,
            blur=2.5,
            mirror=`bool(k % 2),
        );
    }
    for (z, step, size, a) in (
        (34, 11.0, 1.75, 0.95),
        (23, 13.0, 1.35, 1.0),
        (15, 17.0, 1.0, 1.0),
    ) {
        z0 = z;
        (span0, span1) = (mid + (x0 - mid - 12) * 1.0, mid + (x1 - mid + 12) * 1.0);
        lo = mid - ((x1 - x0) / 2 + 12 * (13 + z) / 13);
        hi = mid + ((x1 - x0) / 2 + 12 * (13 + z) / 13);
        x = lo + r.uniform(0, step);
        while x < hi {
            name = f"trunk{`int(r.integers(1, 5 if art == "root" else 3))}";
            sz = size * r.uniform(0.85, 1.2);
            self.back(
                land,
                f"{land}-trunk",
                (x, y - 5.0 - z * 0.1, z0 + r.uniform(-2, 2)),
                image=f"back/{art}_{name}",
                dots=62.0 / sz,
                pivot_y=0.0,
                mirror=`bool(r.integers(0, 2)),
                lit=0.95,
                color=[0.74, 0.68, 0.98] if land == "kiln" else [1.0, 1.0, 1.0],
            );
            x += step * r.uniform(0.7, 1.35) / density;
        }
        x = lo + r.uniform(0, 30);
        while x < hi {
            self.back(
                land,
                f"{land}-fog",
                (x, y - 1.0 + r.uniform(-1, 1.5), z0 - 3.4),
                image="fx/fog",
                wide=r.uniform(26, 44),
                color=air["fog"],
                alpha=0.42,
                lit=0.0,
                haze=0.0,
            );
            x += r.uniform(16, 28);
        }
    }
    x = x0;
    while x < x1 {
        self.back(
            land,
            f"{land}-arch",
            (x + r.uniform(0, 6), y - 4.6, 9 + r.uniform(-1, 1)),
            image=f"back/{art}_arch" + ("2" if art == "root" and `int(x) % 2 else ""),
            dots=70.0 / r.uniform(0.85, 1.15),
            pivot_y=0.0,
            mirror=`bool(r.integers(0, 2)),
        );
        x += r.uniform(38, 58) / density;
    }
    x = x0 - 4;
    while x < x1 {
        self.back(
            land,
            f"{land}-crag",
            (x + r.uniform(0, 6), y - 4.4, 6.2 + r.uniform(-0.8, 0.8)),
            image=f"back/{art}_crag"
                + ("2" if art != "kiln" and r.random() < 0.45 else ""),
            dots=r.uniform(78, 98),
            pivot_y=0.0,
            mirror=`bool(r.integers(0, 2)),
        );
        x += r.uniform(15, 26) / density;
    }
    x = x0 - 4;
    while x < x1 {
        self.back(
            land,
            f"{land}-ray",
            (x + r.uniform(0, 5), y + 14, r.uniform(3.0, 13.0)),
            turn=(0.0, 0.0, -19.0),
            image="fx/ray",
            wide=r.uniform(4, 8),
            tall=r.uniform(16, 20),
            pivot_y=1.0,
            color=air["ray"],
            alpha=r.uniform(0.16, 0.42),
            add=1.0,
            lit=0.0,
            haze=0.15,
        );
        x += r.uniform(5, 11);
    }
}

impl World.ground(id, kind, line, deep := 12.0, **more) -> any {
    (a, b) = (line[0], line[-1]);
    low = min(p[1] for p in line) - deep;
    if deep >= 5 and b[0] - a[0] > 9 and more.get("solid", True) {
        r = rng(`int(a[0] * 13) % 9999);
        x = a[0] + r.uniform(2.6, 5.0);
        while x < b[0] - 2.6 {
            near = [(p, q) for (p, q) in zip(line, line[1:]) if p[0] <= x <= q[0]];
            if near
                and abs(near[0][1][1] - near[0][0][1])
                    < 0.34 * (near[0][1][0] - near[0][0][0])
            {
                (p, q) = near[0];
                y = p[1] + (q[1] - p[1]) * (x - p[0]) / max(0.01, q[0] - p[0]);
                self.add(
                    "relic",
                    (x, y - r.uniform(1.35, 1.85), more.get("z", 0.0) - 0.012),
                    Sprite={
                        "image": f"ground/{kind}_relic{1 + self.count.get("relic", 0) % 4}",
                        "dots": r.uniform(120, 165),
                        "mirror": `bool(r.integers(0, 2)),
                        "order": 1,
                    },
                    turn=(0.0, 0.0, r.uniform(-24, 24)),
                );
            }
            x += r.uniform(5.5, 10.0);
        }
    }
    return bank(self, id, kind, `list(line) + [(b[0], low), (a[0], low)], **more);
}

impl World.roof(id, kind, line, high := 10.0, **more) -> any {
    (a, b) = (line[0], line[-1]);
    top = max(p[1] for p in line) + high;
    return bank(
        self,
        id,
        kind,
        [(a[0], top), (b[0], top)] + `list(line)[::-1],
        grows=False,
        **more,
    );
}

impl World.isle(id, kind, x, y, wide, thick := 1.0, seed := 0, **more) -> any {
    r = rng(`int(x * 7 + y * 13 + seed) % 9999);
    w = wide / 2;
    p = [
        (x - w, y - 0.1),
        (x - w * 0.5, y + 0.06),
        (x + w * 0.5, y + 0.06),
        (x + w, y - 0.1),
        (x + w * 0.86, y - thick * r.uniform(0.6, 0.9)),
        (x + w * 0.2, y - thick * r.uniform(0.9, 1.25)),
        (x - w * 0.4, y - thick * r.uniform(0.8, 1.2)),
        (x - w * 0.9, y - thick * r.uniform(0.5, 0.8)),
    ];
    which = ([1, 2, 3])[`int(abs(x) * 3) % 3]
        if wide < 2.9
        else (([4, 5])[`int(abs(x) * 3) % 2] if wide < 4.4 else 6);
    across = ({1: 330, 2: 330, 3: 330, 4: 480, 5: 480, 6: 760})[which];
    self.add(
        "isleart",
        (x, y, z_of(more)),
        Sprite={
            "image": f"ground/{kind}_isle{which}",
            "dots": across / wide,
            "pivot_y": 1
                - 60
                    / (({1: 170, 2: 200, 3: 150, 4: 190, 5: 170, 6: 210})[which] + 130),
            "order": 0,
            "mirror": `bool(`int(abs(x) * 7) % 2),
        },
    );
    return bank(self, id, kind, p, art=False, **more);
}

impl World.plant(kind, x, y, what, size := 1.0, z := 0.3, lamp := None) -> any {
    if what == "shroom1" {
        what = ("shroom1", "shroom3", "shroom4")[`int(abs(x) * 1.7) % 3];
    }
    if what == "bloom1" {
        what = ("bloom1", "bloom3")[`int(abs(x) * 1.3) % 2];
    }
    glow = "bloom" in what or "shroom" in what;
    self.add(
        what,
        (x, y, z),
        Sprite={
            "image": f"flora/{kind}_{what}",
            "dots": 110.0 / size,
            "pivot_y": 0.03,
            "color": [0.74, 0.76, 0.82],
            "sway": 0.0 if "shroom" in what else 0.05,
            "shine": (1.3 if kind == "kiln" else 2.2) if glow else 0.0,
            "order": -1,
            "mirror": `bool(`int(x * 10) % 2),
        },
    );
    if glow {
        self.add(
            "glow",
            (x, y + 1.2 * size, z - 0.8),
            Light={
                "color": lamp or KIND_AIR.get(kind, KIND_AIR["root"])["lamp"],
                "power": 9.0 * size,
                "reach": 5.0,
            },
        );
    }
}

impl World.lantern(x, y, drop := 1.0, power := 16.0) -> any {
    self.add(
        "lantern",
        (x, y, 0.35),
        Sprite={
            "image": "props/lantern",
            "dots": 150.0,
            "pivot_y": 1.0,
            "shine": 1.5,
            "sway": 0.0,
            "order": -2,
        },
    );
    self.add(
        "lanternlight",
        (x, y - 1.2, -0.7),
        Light={"color": [1.0, 0.66, 0.3], "power": power, "reach": 7.0},
    );
    self.add(
        "halo",
        (x, y - 1.2, 0.5),
        Sprite={
            "image": "fx/glow",
            "wide": 4.2,
            "tall": 4.2,
            "color": [1.0, 0.55, 0.2],
            "alpha": 0.22,
            "add": 1.0,
            "lit": 0.0,
            "haze": 0.0,
        },
    );
}

impl World.jar(x, y, embers := 3, kind := 1) -> any {
    self.add(
        "jar",
        (x, y, 0.1),
        Sprite={"image": f"props/jar{kind}", "dots": 165.0, "pivot_y": 0.0, "order": 1},
        Jar={"embers": embers},
    );
}

impl World.foe(kind, x, y, roam := 4.0, id := None) -> any {
    doll = f"foes/{kind}";
    return self.add(
        id or kind,
        (x, y, 0.0),
        Puppet={"puppet": doll, "lit": 0.92, "shine": 1.3, "order": 2},
        Animator={"moves": doll},
        Foe={"kind": kind, "roam": roam},
    );
}

impl World.thorns(kind, x, y, wide, turn := None, tall := 0.95) -> any {
    self.add(
        "thorns",
        (x, y - 0.12, 0.12),
        Sprite={
            "image": f"props/{kind}_thorns",
            "wide": wide,
            "tall": 1.08,
            "tiled": True,
            "dots": 120.0,
            "pivot_y": 0.0,
            "order": 1,
        },
        Thorn={"wide": wide - 0.3, "tall": tall},
    );
}

impl World.gate(id, x, y, opens, tall := 3.2) -> any {
    self.add(
        id,
        (x, y, 0.05),
        Sprite={
            "image": "props/gate",
            "tall": tall + 0.9,
            "pivot_y": 0.06,
            "shine": 1.6,
            "order": -1,
        },
        Body={},
        Gate={"opens": opens, "tall": tall},
    );
}

impl World.perch(id, x, y, land) -> any {
    self.add(
        id,
        (x, y - 0.03, 0.02),
        Sprite={"image": "props/perch", "dots": 170.0, "pivot_y": 0.0, "order": 1},
        Perch={"land": land},
    );
    for sd in (-1, 1) {
        self.add(
            "wick",
            (x + sd * 0.935, y + 1.72, 0.2),
            size=(0.42, 0.42, 1),
            Sprite={
                "sheet": "hero/flame",
                "clip": "burn",
                "lit": 0.0,
                "haze": 0.0,
                "add": 0.5,
                "order": 0,
            },
            Animator={},
        );
    }
    self.add(
        "perchlight",
        (x, y + 1.9, -0.8),
        Light={"color": [1.0, 0.68, 0.34], "power": 22.0, "reach": 8.0},
    );
    self.add(
        "halo",
        (x, y + 1.5, 0.5),
        Sprite={
            "image": "fx/glow",
            "wide": 6.0,
            "tall": 5.0,
            "color": [1.0, 0.55, 0.2],
            "alpha": 0.25,
            "add": 1.0,
            "lit": 0.0,
            "haze": 0.0,
        },
    );
}

impl World.gift(id, x, y, skill, title, words) -> any {
    self.add(
        id,
        (x, y, 0),
        Sprite={
            "image": "props/gift",
            "dots": 230.0,
            "lit": 0.2,
            "shine": 1.6,
            "haze": 0.0,
            "order": 3,
        },
        Gift={"skill": skill, "title": title, "words": words},
    );
    self.add(
        id + "-light",
        (x, y, -1.0),
        Light={"color": [1.0, 0.72, 0.35], "power": 34.0, "reach": 9.0},
    );
    self.add(
        id + "-halo",
        (x, y, 0.4),
        Sprite={
            "image": "fx/glow",
            "wide": 6.4,
            "tall": 6.4,
            "color": [1.0, 0.6, 0.25],
            "alpha": 0.5,
            "add": 1.0,
            "lit": 0.0,
            "haze": 0.0,
        },
    );
}

impl World.sign(x, y, words, reach := 3.2) -> any {
    self.add("sign", (x, y, 0), Lens={}, Sign={"words": words, "reach": reach});
}

impl World.region(name, x0, x1, y0, y1) -> any {
    self.add(
        f"land-{name}",
        ((x0 + x1) / 2, (y0 + y1) / 2, 0),
        Lens={},
        Land={"name": name, "wide": `float(x1 - x0), "tall": `float(y1 - y0)},
    );
}

impl World.frame(x0, x1, y0, y1, away := 0.0) -> any {
    self.add(
        "frame",
        ((x0 + x1) / 2, (y0 + y1) / 2, 0),
        Lens={},
        Frame={"wide": `float(x1 - x0), "tall": `float(y1 - y0), "away": away},
    );
}

impl World.motes(land, x, y, wide := 11.0) -> any {
    self.add(
        "motes",
        (x, y, 0.6),
        Particles={
            "rate": 12.0,
            "life": 7.0,
            "speed": 0.16,
            "vary": 0.8,
            "spread": 180.0,
            "radius": wide,
            "size": 0.034,
            "color": KIND_AIR[land]["mote"],
            "glow": 1.7,
        },
    );
}

impl World.near(
    kind, x, y, what := "near1", z := -2.7, size := 1.0, mirror := False
) -> any {
    self.add(
        "near",
        (x, y, z),
        Sprite={
            "image": f"flora/{kind}_{what}",
            "dots": 88.0 / size,
            "blur": 3.5,
            "lit": 0.0,
            "haze": 0.0,
            "sway": 0.06,
            "mirror": mirror,
            "color": [0.55, 0.6, 0.7],
        },
    );
}

impl World.lift(id, x, y, path, wide := 2.8) -> any {
    keys: any = [];
    for (t, dx, dy) in path {
        keys += [t, x + dx, y + dy, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0];
    }
    self.add(
        id,
        (x, y, 0),
        Sprite={
            "image": "props/lift",
            "wide": wide,
            "pivot_y": 0.86,
            "shine": 1.4,
            "order": 1,
        },
        Body={},
        Sequence={"keys": keys, "loop": True},
    );
}

impl World.plank(x, y, wide := 2.8) -> any {
    self.add(
        "plank",
        (x, y, 0),
        Sprite={"image": "props/plank", "wide": wide, "pivot_y": 0.84, "order": 1},
        Body={"oneway": True},
    );
}

impl flutter(s, x, y, roam := 2.2, z := -0.15, size := 0.5) -> any {
    s.add(
        "flutter",
        (x, y, z),
        size=(size, size, 1),
        Sprite={
            "sheet": "kept/flutter",
            "clip": "fly",
            "lit": 0.25,
            "shine": 0.35,
            "haze": 0.2,
            "order": 7,
        },
        Animator={},
        Critter={"kind": "flutter", "roam": roam},
    );
}

impl `root(s) -> any {
    k = "root";
    for (x, y) in [
        (-6.4, 3.4),
        (-2.5, 1.9),
        (3.6, 1.8),
        (13.6, 3.2),
        (31, 2.4),
        (35.2, 5.2),
        (58.8, 2.8),
        (63.6, 3.0),
        (75, 2.4),
        (102, 2.6),
    ] {
        flutter(s, x, y);
    }
    s.deep(k, -26, 104, 1.0, 11);
    s.region(k, -30, 107.5, -14, 40);
    s.frame(-22, 107, -3.0, 13.0);
    s.ground(
        "floor",
        k,
        [
            (-34, 7),
            (-23, 6.5),
            (-20.5, 1.2),
            (-14, 0.3),
            (-7, 0.0),
            (0, 0.0),
            (5, -0.1),
            (7.4, 0.5),
            (9.4, 1.5),
            (13, 1.7),
            (18, 1.6),
            (21, 1.0),
            (23.2, 0.9),
        ],
    );
    s.roof(
        "roof",
        k,
        [
            (-34, 9),
            (-22, 9.6),
            (-14, 10.8),
            (-4, 11.4),
            (6, 10.7),
            (14, 11.3),
            (24, 10.6),
            (34, 11.6),
            (46, 10.9),
            (58, 11.4),
            (70, 10.4),
            (84, 11.0),
            (97, 10.6),
            (104, 11.2),
            (118, 10.8),
        ],
    );
    s.isle("shelf", k, -5.4, 3.0, 5.2, 1.2);
    s.isle("ledge", k, 3.2, 3.7, 3.8, 1.1);
    s.sign(-1.0, 1.0, "Walk    A  D        Leap    Space", 4.5);
    s.jar(-5.6, 3.0, 4, 2);
    s.jar(-4.4, 3.0, 3);
    s.jar(11.6, 1.62, 3);
    s.jar(12.5, 1.66, 3, 2);
    s.sign(12.0, 2.5, "Strike    J        Hold  W  or  S  to strike up or down", 3.4);
    s.foe("mite", 18.0, 1.7, 3.0);
    s.ground(
        "floor2",
        k,
        [(27.6, 0.6), (30, 0.8), (35, 0.6), (40, 1.1), (43.5, 1.0)],
        deep=13,
    );
    s.thorns(k, 25.4, -4.2, 5.4);
    s.ground("pit", k, [(22, -4.6), (25, -4.2), (29, -4.5)], deep=6, grows=False);
    s.foe("mite", 32.5, 0.8, 3.4);
    s.foe("moth", 38.0, 4.6, 5.0);
    s.isle("ledge2", k, 36.5, 3.6, 3.4, 1.0);
    s.jar(36.4, 3.6, 5, 2);
    s.ground("pit2", k, [(42, -4.4), (48, -4.1), (57, -4.5)], deep=6, grows=False);
    s.thorns(k, 49.4, -4.2, 13.0);
    s.isle("stone1", k, 46.2, 1.7, 2.2, 1.1);
    s.isle("stone2", k, 49.8, 3.0, 2.2, 1.1);
    s.isle("stone3", k, 53.3, 1.9, 2.2, 1.1);
    s.foe("moth", 50.0, 6.2, 5.0);
    s.ground(
        "floor3",
        k,
        [
            (55.6, 1.2),
            (58, 1.3),
            (63, 1.1),
            (69, 1.2),
            (73, 0.7),
            (80, 0.6),
            (88, 0.7),
            (92.6, 0.9),
        ],
        deep=13,
    );
    s.perch("rest-root", 61.5, 1.18, k);
    s.sign(61.5, 2.0, "", 0.1);
    s.foe("bulb", 71.0, 0.95);
    s.jar(66.2, 1.15, 3);
    s.jar(67.0, 1.18, 3, 2);
    s.foe("mite", 80.0, 0.7, 4.0, "guard1");
    s.foe("acolyte", 84.5, 0.7, 4.0, "guard2");
    s.foe("moth", 82.0, 5.0, 5.0, "guard3");
    s.gate("gate-draft", 88.6, 0.6, "guard1,guard2,guard3", 3.4);
    s.roof(
        "lintel",
        k,
        [(86.6, 7.8), (87.4, 4.2), (88.6, 3.95), (89.9, 4.2), (90.8, 7.6)],
        high=5.0,
    );
    s.gift("gift-draft", 91.4, 2.1, "draft", "Draft", "Dash    K  or  Shift");
    s.sign(93.0, 1.6, "", 0.1);
    s.ground("pit3", k, [(91, -5.0), (96, -4.6), (103, -5.0)], deep=6, grows=False);
    s.thorns(k, 97.0, -4.7, 7.6);
    s.ground(
        "floor4", k, [(100.6, 1.0), (103, 1.0), (105.6, 0.9), (106.6, 0.2)], deep=26
    );
    s.sign(95.0, 2.0, "Leap, then dash", 3.6);
    for (x, y, what, size) in [
        (-3.4, 0.0, "shroom1", 1.0),
        (2.6, -0.02, "bloom1", 1.0),
        (-19.2, 1.0, "fern1", 1.2),
        (6.6, 0.25, "fern1", 1.2),
        (-17.0, 0.6, "shroom1", 1.5),
        (15.4, 1.68, "bloom1", 1.0),
        (20.6, 1.1, "shroom2", 1.2),
        (29.2, 0.75, "bloom2", 1.1),
        (34.4, 0.65, "shroom1", 1.1),
        (41.4, 1.08, "fern1", 1.2),
        (57.4, 1.28, "bloom1", 1.1),
        (64.4, 1.12, "shroom1", 1.3),
        (69.6, 1.12, "fern1", 1.3),
        (75.6, 0.65, "bloom1", 1.2),
        (77.8, 0.62, "shroom2", 1.4),
        (86.0, 0.68, "bloom2", 1.1),
        (102.0, 1.0, "shroom1", 1.2),
    ] {
        s.plant(k, x, y, what, size);
    }
    r = rng(31);
    for n in range(17) {
        x = -20 + n * 7.4 + r.uniform(-2, 2);
        s.add(
            "vines",
            (x, 11.4, 0.7),
            Sprite={
                "image": f"flora/{k}_vines{1 + n % 2}",
                "dots": r.uniform(105, 140),
                "pivot_y": 1.0,
            },
        );
        if n % 2 == 0 {
            s.add(
                "hang",
                (x + 2.5, 16.4, 3.4 + r.uniform(0, 3)),
                Sprite={
                    "image": f"back/{k}_hang",
                    "dots": r.uniform(56, 72),
                    "pivot_y": 1.0,
                    "order": -10,
                },
            );
        }
        if n % 5 == 2 {
            s.near(k, x + 3, 9.2, mirror=`bool(n % 2));
        }
        if n % 3 == 1 {
            s.add(
                "nearfern",
                (x, -3.0, -2.6),
                Sprite={
                    "image": f"flora/{k}_fern1",
                    "dots": 66.0,
                    "pivot_y": 0.0,
                    "blur": 5.0,
                    "color": [0.05, 0.08, 0.1],
                    "lit": 0.0,
                    "haze": 0.0,
                },
            );
        }
        s.motes(k, x, 4.0);
    }
    for (x, y) in [
        (-19.0, 11.0),
        (10.0, 11.2),
        (44.0, 11.0),
        (63.5, 11.2),
        (74.6, 10.9),
    ] {
        s.add(
            "chain",
            (x, y, 0.35),
            Sprite={
                "wide": 0.05,
                "tall": y - 6.2,
                "pivot_y": 1.0,
                "color": [0.06, 0.08, 0.1],
                "lit": 0.3,
                "order": -3,
            },
        );
        s.lantern(x, 6.4);
    }
}

impl drown(s) -> any {
    x: any;
    k = "drown";
    s.deep(k, 104, 192, -23.0, 23, far_y=-19);
    s.region(k, 107.5, 200, -48, -7.5);
    s.frame(106.4, 191.5, -31.5, -12.0);
    s.frame(106.4, 113.6, -32, 14.0);
    s.ground(
        "shaft-l",
        k,
        [
            (98, -9.8),
            (103, -10),
            (106.4, -11.5),
            (106.9, -16),
            (106.5, -21),
            (107.4, -22.6),
            (111, -23.0),
            (118, -23.1),
            (125, -22.9),
            (131, -23.0),
            (134.4, -23.2),
            (135.2, -26.6),
            (139, -28.6),
            (146, -28.8),
            (150, -27.6),
            (151.4, -23.8),
            (153.4, -22.9),
            (159, -22.8),
            (162.4, -23.0),
            (163.4, -27.0),
            (166.5, -30.4),
            (173, -30.8),
            (179, -30.5),
            (181.6, -26.2),
            (183, -23.2),
            (186.6, -22.8),
            (187.0, -18),
            (186.4, -11),
            (187.2, -4),
            (186.8, 2.2),
            (188.2, 3.9),
            (192, 4.0),
        ],
        deep=14,
        order=10,
    );
    s.roof(
        "shaft-r",
        k,
        [
            (113.6, 12),
            (113.8, 2),
            (113.2, -5),
            (113.8, -11.6),
            (116, -14.4),
            (124, -13.8),
            (133, -14.6),
            (142, -13.6),
            (150, -14.5),
            (160, -14.0),
            (170, -15.0),
            (178, -14.2),
            (180.4, -15.0),
            (181.0, -17.6),
            (181.9, -18.2),
            (182.6, -17.0),
            (182.4, -9),
            (182.0, -2),
            (182.4, 6),
            (182.2, 12),
        ],
        high=6.0,
    );
    s.add(
        "pool",
        (143.4, -23.35, 0),
        Pool={
            "wide": 19.4,
            "deep": 6.4,
            "color": [0.035, 0.15, 0.36],
            "low": [0.006, 0.02, 0.09],
            "alpha": 0.2,
            "gleam": [0.45, 0.75, 1.0],
            "bend": 0.012,
        },
    );
    s.add(
        "pool",
        (172.6, -23.3, 0),
        Pool={
            "wide": 22.4,
            "deep": 8.6,
            "color": [0.05, 0.13, 0.38],
            "low": [0.008, 0.015, 0.08],
            "alpha": 0.2,
            "gleam": [0.55, 0.68, 1.0],
            "bend": 0.012,
        },
    );
    for (x, y, z, a) in [
        (140, -22.6, 0.9, 0.35),
        (146, -22.6, 0.7, 0.28),
        (168, -22.6, 0.9, 0.3),
        (177, -22.6, 0.8, 0.34),
    ] {
        s.add(
            "shaft",
            (x, y, z),
            turn=(0, 0, 9),
            Sprite={
                "image": "fx/ray",
                "wide": 5.0,
                "tall": 9.0,
                "pivot_y": 1.0,
                "color": [0.5, 0.78, 1.0],
                "alpha": a,
                "add": 1.0,
                "lit": 0.0,
                "haze": 0.0,
                "look": "flowing",
                "values": [0.0, 0.0, 0.03],
            },
        );
    }
    s.add(
        "bubbles",
        (143, -28.4, 0.2),
        Particles={
            "rate": 7.0,
            "life": 4.0,
            "speed": 1.1,
            "vary": 0.6,
            "spread": 8.0,
            "radius": 5.0,
            "size": 0.045,
            "color": [0.6, 0.85, 1.0],
            "alpha": 0.6,
            "alphas": [0.0, 1.0, 1.0, 1.0, 0.0],
        },
    );
    s.add(
        "bubbles",
        (172, -30.2, 0.2),
        Particles={
            "rate": 8.0,
            "life": 5.0,
            "speed": 1.1,
            "vary": 0.6,
            "spread": 8.0,
            "radius": 6.0,
            "size": 0.045,
            "color": [0.6, 0.85, 1.0],
            "alpha": 0.6,
            "alphas": [0.0, 1.0, 1.0, 1.0, 0.0],
        },
    );
    s.perch("rest-drown", 116.5, -23.08, k);
    s.add(
        "mural",
        (122.2, -18.6, 2.6),
        size=(0.72, 0.72, 0.1),
        Instance={"scene": "kept/mural"},
    );
    s.add(
        "muralglow",
        (122.2, -17.6, 1.2),
        Light={"color": [1.0, 0.7, 0.35], "power": 14.0, "reach": 5.0},
    );
    for (x, y, roam) in [(143, -26.6, 5.6), (174.5, -27.9, 4.6)] {
        s.add(
            "eel",
            (x, y, 0.5),
            size=(0.62, 0.62, 1),
            Puppet={
                "puppet": "kept/eel",
                "lit": 0.75,
                "shine": 0.0,
                "color": [0.72, 0.82, 0.95],
                "order": -1,
            },
            Animator={"clip": "swim"},
            Critter={"kind": "eel", "roam": roam},
        );
    }
    s.sign(136.0, -22.0, "The water holds you. Swim with  A  D  W  S", 4.2);
    s.foe("chime", 128.0, -19.6, 4.0);
    s.foe("acolyte", 130.0, -22.9, 3.0);
    s.isle("reef1", k, 141.0, -21.2, 2.8, 1.0);
    s.isle("reef2", k, 147.0, -20.4, 2.6, 1.0);
    s.foe("chime", 143.5, -26.4, 4.0);
    s.foe("moth", 146.5, -17.2, 4.0);
    s.jar(141.0, -21.2, 5, 2);
    s.jar(146.6, -28.75, 6, 1);
    s.foe("acolyte", 157.5, -22.8, 3.0);
    s.foe("mite", 160.5, -22.9, 2.0);
    s.jar(154.6, -22.85, 3);
    s.jar(155.5, -22.85, 3, 2);
    s.roof(
        "tongue",
        k,
        [
            (166.2, -14.8),
            (167.4, -20),
            (168.4, -26.6),
            (170.4, -27.6),
            (172.4, -26.6),
            (173.2, -20),
            (174.6, -14.6),
        ],
        high=1.0,
    );
    s.foe("chime", 176.5, -27.6, 3.0);
    s.gift(
        "gift-drip",
        178.4,
        -20.6,
        "drip",
        "Drip",
        "Hold against a wall, and leap from it",
    );
    s.isle("altar", k, 178.4, -22.0, 3.0, 1.1);
    for (x, y) in [
        (190.0, -6.4),
        (190.6, -12.6),
        (189.6, -18.6),
        (178.9, -9.6),
        (178.6, -3.0),
    ] {
        s.add(
            "niche",
            (x, y, -0.02),
            Sprite={
                "image": "props/drown_niche",
                "dots": 150.0,
                "pivot_y": 0.0,
                "order": 11,
            },
        );
        s.add(
            "nichelight",
            (x, y + 0.8, -0.8),
            Light={"color": [1.0, 0.62, 0.3], "power": 7.0, "reach": 4.2},
        );
    }
    s.back(
        "drown",
        "drown-landmark",
        (152.0, -26.4, 5.0),
        image="back/drown_bell",
        dots=118.0,
        pivot_y=0.0,
    );
    s.back(
        "drown",
        "drown-landmark",
        (128.0, -25.4, 5.4),
        image="back/drown_statue",
        dots=112.0,
        pivot_y=0.0,
        mirror=True,
    );
    for (x, y, wide) in [(143.4, -28.2, 8.0), (172.6, -30.2, 9.0)] {
        s.add(
            "bubbles",
            (x, y, -0.2),
            Particles={
                "rate": 9.0,
                "life": 4.6,
                "speed": 0.9,
                "vary": 0.6,
                "spread": 16.0,
                "radius": wide,
                "pull": [0.0, 0.25, 0.0],
                "size": 0.07,
                "sizes": [0.5, 1.0, 1.1],
                "color": [0.62, 0.86, 1.0],
                "alpha": 0.55,
            },
        );
        for q in range(4) {
            s.add(
                "shaft",
                (x - wide * 0.8 + q * wide * 0.52, y + 5.0, 0.5 + 0.4 * (q % 2)),
                Sprite={
                    "image": "fx/ray",
                    "wide": 2.4 + q % 2,
                    "tall": 7.5,
                    "pivot_y": 1.0,
                    "color": [0.55, 0.85, 1.0],
                    "alpha": 0.34,
                    "add": 1.0,
                    "lit": 0.0,
                    "haze": 0.0,
                    "order": -1,
                },
            );
        }
    }
    s.sign(184.4, -20.0, "Leap from wall to wall", 3.6);
    s.jar(191.0, 4.0, 5, 2);
    for (x, y, what, size) in [
        (109.6, -22.9, "shroom1", 1.2),
        (113.4, -23.05, "bloom1", 1.1),
        (121.5, -23.0, "bloom2", 1.2),
        (130.6, -23.0, "shroom2", 1.4),
        (132.8, -23.1, "fern1", 1.1),
        (140.0, -28.65, "shroom1", 1.1),
        (144.6, -28.8, "bloom1", 1.3),
        (153.0, -22.9, "bloom1", 1.0),
        (158.6, -22.8, "shroom1", 1.2),
        (168.6, -30.55, "bloom1", 1.4),
        (175.4, -30.7, "shroom1", 1.4),
        (184.9, -22.95, "bloom2", 1.1),
    ] {
        s.plant(k, x, y, what, size);
    }
    r = rng(37);
    for n in range(11) {
        x = 112 + n * 7.2 + r.uniform(-2, 2);
        if 118 < x < 174 {
            s.add(
                "vines",
                (x, -13.2, 0.7),
                Sprite={
                    "image": f"flora/{k}_vines{1 + n % 2}",
                    "dots": r.uniform(110, 150),
                    "pivot_y": 1.0,
                },
            );
        }
        if n % 2 == 0 and 120 < x < 172 {
            s.add(
                "hang",
                (x + 2.5, -8.6, 3.4 + r.uniform(0, 3)),
                Sprite={
                    "image": f"back/{k}_hang",
                    "dots": r.uniform(58, 74),
                    "pivot_y": 1.0,
                    "order": -10,
                },
            );
        }
        if n % 5 == 2 {
            s.near(k, x + 2, -15.4, mirror=`bool(n % 2));
        }
        s.motes(k, x, -20.0);
    }
    for x in (119.6, 137.4, 160.4, 180.4) {
        s.add(
            "chain",
            (x, -13.4, 0.35),
            Sprite={
                "wide": 0.05,
                "tall": 4.4,
                "pivot_y": 1.0,
                "color": [0.05, 0.06, 0.12],
                "lit": 0.3,
                "order": -3,
            },
        );
        s.lantern(x, -17.6, power=13.0);
    }
}

impl tiles(s, id, x, y, rows, deep := 2.0) -> any {
    line: any;
    across = max(len(r) for r in rows);
    cells: any = [];
    for (j, row) in enumerate(rows) {
        row = row.ljust(across, ".");
        for (i, c) in enumerate(row) {
            if c == "." {
                cells.append(-1.0);
                continue;
            }
            above = 0;
            while j - above - 1 >= 0
                and i < len(rows[j - above - 1])
                and rows[j - above - 1][i] != "."
            {
                above += 1;
            }
            line = min(3, above);
            cells.append(`float(line * 8 + (i * 5 + j * 3) % 8));
        }
    }
    def there(i, j) -> any {
        return 0 <= j < len(rows) and 0 <= i < len(rows[j]) and rows[j][i] != ".";
    }
    steps: any = {};
    for (j, row) in enumerate(rows) {
        for i in range(len(row)) {
            if not there(i, j) {
                continue;
            }
            for (a, b, on) in (
                ((i, j), (i + 1, j), there(i, j - 1)),
                ((i + 1, j), (i + 1, j + 1), there(i + 1, j)),
                ((i + 1, j + 1), (i, j + 1), there(i, j + 1)),
                ((i, j + 1), (i, j), there(i - 1, j)),
            ) {
                if not on {
                    steps[a] = b;
                }
            }
        }
    }
    start = min(steps);
    (line, now) = ([start], steps[start]);
    while now != start {
        line.append(now);
        now = steps[now];
    }
    corners = [
        p
        for (k, p) in enumerate(line)
        if (line[k - 1][0] - p[0]) * (line[(k + 1) % len(line)][1] - p[1])
            != (line[k - 1][1] - p[1]) * (line[(k + 1) % len(line)][0] - p[0])
    ];
    s.add(
        id,
        (0, 0, 0),
        Bank={
            "points": pts(*[(x + i, y - j) for (i, j) in corners]),
            "smooth": False,
            "fill": "ground/brick_in",
            "top": "ground/brick_top",
            "side": "ground/brick_side",
            "dots": 96.0,
            "lip": 0.31,
            "inside": [0.92, 0.88, 0.9],
            "fade": 2.2,
            "deep": deep,
        },
        Body={},
    );
    caps(s, x, y, rows);
}

impl caps(s, x, y, rows) -> any {
    def there(i, j) -> any {
        return 0 <= j < len(rows) and 0 <= i < len(rows[j]) and rows[j][i] != ".";
    }
    for (j, row) in enumerate(rows) {
        for i in range(len(row)) {
            if there(i, j) and not there(i, j - 1) {
                for (beside, at, m) in (
                    (i - 1, x + i, False),
                    (i + 1, x + i + 1, True),
                ) {
                    if not there(beside, j) and not there(beside, j - 1) {
                        s.add(
                            "cap",
                            (at, y - j + 0.13, -0.012),
                            Sprite={
                                "image": f"ground/brick_cap{1 + `int(abs(at) * 3) % 2}",
                                "dots": 118.0,
                                "pivot_x": 0.42,
                                "pivot_y": 1.0,
                                "mirror": m,
                                "order": 2,
                            },
                        );
                    }
                }
            }
        }
    }
}

impl wall(s, x, y, z, across, down, seed) -> any {
    r = rng(seed);
    cells: any = [];
    for j in range(down) {
        for i in range(across) {
            worn = j == 0 and r.random() < 0.5;
            cells.append(
                -1.0 if worn else `float(min(3, 1 + j // 2) * 8 + (i * 5 + j * 3) % 8)
            );
        }
    }
    s.add(
        "wall",
        (x, y, z),
        Tiles={
            "image": "ground/bricks",
            "cell": 96,
            "dots": 72.0,
            "across": across,
            "cells": cells,
            "color": [0.46, 0.4, 0.44],
            "order": -8,
        },
    );
}

impl landmarks(s) -> any {
    for (x, y, m) in [(55.0, -1.8, False), (93.6, -1.6, True)] {
        s.back(
            "root",
            "root-landmark",
            (x, y, 5.2),
            image="back/root_statue",
            dots=112.0,
            pivot_y=0.0,
            mirror=m,
        );
    }
}

impl kiln(s) -> any {
    k = "kiln";
    for (n, (x, y)) in enumerate([
        (200.5, 0),
        (204.5, 2 / 3),
        (224.5, 2),
        (229.5, -2 / 3),
        (237.5, 0),
        (243.0, 14 / 3),
        (243.0, 0),
        (257.5, 8 / 3),
        (272.5, 4),
        (278.0, 4 / 3),
    ]) {
        s.add(
            "crack",
            (x, y, -0.02),
            Sprite={
                "image": f"props/crack{n % 3 + 1}",
                "dots": 96.0,
                "pivot_x": 0.0,
                "pivot_y": 0.0,
                "lit": 0.0,
                "haze": 0.0,
                "order": 1,
            },
        );
        s.add(
            "cracklight",
            (x + 2.0, y + 1.4, -0.7),
            Light={"color": [1.0, 0.4, 0.12], "power": 6.0, "reach": 3.2},
        );
    }
    s.deep(k, 184, 284, 5.0, 41, far_y=9);
    for (x, y, z, w, t) in [
        (197, 9, 12, 9, 26),
        (210, 13, 18, 14, -40),
        (226, 10, 11, 8, 20),
        (238, 15, 20, 15, 44),
        (251, 9, 12, 9, -24),
        (263, 14, 17, 13, 38),
        (276, 11, 11, 8, -20),
    ] {
        s.add(
            "wheel",
            (x, y, z),
            Sprite={"image": "back/kiln_wheel", "wide": `float(w), "order": -20},
            Back={"land": k},
            Sequence={
                "keys": [
                    0.0,
                    x,
                    y,
                    z,
                    0.0,
                    0.0,
                    0.0,
                    1.0,
                    1.0,
                    1.0,
                    `float(abs(t)),
                    x,
                    y,
                    z,
                    0.0,
                    0.0,
                    360.0 if t > 0 else -360.0,
                    1.0,
                    1.0,
                    1.0,
                ],
                "eases": ["linear", "linear"],
                "loop": True,
            },
        );
    }
    s.region(k, 188.0, 282.5, -10, 40);
    s.frame(182.6, 190.5, -30, 14.5);
    s.frame(187.5, 284.0, 0.0, 19.5);
    s.ground("lip", k, [(188.6, 3.7), (190, 4.0), (196, 4.0), (199, 4.05)], deep=5);
    tiles(
        s,
        "bricks1",
        199.0,
        4.0,
        [
            "##########",
            "##########",
            "##########",
            "##########",
            "##########",
            "##########",
        ],
    );
    s.perch("rest-kiln", 202.0, 4.0, k);
    s.foe("cinder", 206.6, 4.0, 2.0);
    s.add(
        "fire1",
        (216.0, 0.42, -0.07),
        Sprite={
            "image": "fx/lava",
            "wide": 13.96,
            "tall": 3.0,
            "tiled": True,
            "dots": 100.0,
            "pivot_y": 1.0,
            "lit": 0.0,
            "shine": 0.0,
            "haze": 0.0,
            "order": 2,
            "look": "flowing",
            "values": [0.012, 0.0, 0.0],
        },
    );
    s.thorns(k, 216.0, 0.0, 14.0);
    s.add(
        "firelight",
        (212.6, 1.0, -0.6),
        Light={"color": [1.0, 0.42, 0.12], "power": 40.0, "reach": 9.0},
    );
    s.add(
        "firelight",
        (219.4, 1.0, -0.6),
        Light={"color": [1.0, 0.42, 0.12], "power": 40.0, "reach": 9.0},
    );
    s.add(
        "shimmer",
        (216.0, 3.4, -0.3),
        Sprite={"wide": 14.0, "tall": 7.0, "warp": 0.018, "order": 40},
    );
    s.add(
        "sparks",
        (216.0, 0.4, 0.1),
        Particles={
            "rate": 26.0,
            "life": 2.6,
            "speed": 2.6,
            "vary": 0.7,
            "spread": 24.0,
            "radius": 6.0,
            "pull": [0.2, 0.7, 0.0],
            "size": 0.045,
            "color": [1.0, 0.5, 0.16],
            "glow": 4.0,
        },
    );
    s.plank(211.4, 5.2, 2.6);
    s.plank(214.6, 6.6, 2.6);
    s.lift(
        "lift1",
        218.0,
        5.6,
        [
            (0.0, 0.0, 0.0),
            (0.6, 0.0, 0.0),
            (3.2, 3.2, 1.4),
            (3.8, 3.2, 1.4),
            (6.4, 0.0, 0.0),
        ],
    );
    s.foe("moth", 214.0, 9.6, 4.0);
    tiles(s, "bricks2", 223.0, 6.0, ["#" * 7] * 3 + ["#" * 20] * 6);
    for (x, y, d) in [
        (201.6, 1.9, 140.0),
        (228.6, 4.5, 135.0),
        (234.4, 1.6, 140.0),
        (245.2, 7.7, 130.0),
        (259.5, 6.1, 135.0),
        (275.4, 5.0, 110.0),
        (281.0, 4.6, 120.0),
    ] {
        s.add(
            "vent",
            (x, y, -0.02),
            Sprite={
                "image": "props/vent",
                "dots": d,
                "shine": 0.55,
                "lit": 0.7,
                "order": 2,
            },
        );
        s.add(
            "ventlight",
            (x, y, -0.7),
            Light={"color": [1.0, 0.42, 0.14], "power": 5.0, "reach": 3.0},
        );
    }
    s.jar(224.0, 6.0, 5, 2);
    s.foe("bulb", 227.6, 6.0);
    s.foe("cinder", 232.6, 3.0, 2.0);
    s.jar(234.6, 3.0, 4);
    s.plank(238.2, 5.2, 2.6);
    s.plank(240.8, 7.6, 2.6);
    s.plank(238.2, 10.0, 2.6);
    tiles(
        s,
        "tower",
        243.0,
        9.6,
        [
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
            "####",
        ],
    );
    s.gift("gift-updraft", 245.0, 11.4, "updraft", "Updraft", "Leap again in the air");
    s.foe("acolyte", 240.0, 3.0, 2.0);
    s.ground(
        "fallsoot",
        k,
        [(246.5, 3.0), (249, 2.4), (254, 2.2), (257, 2.4)],
        deep=8,
        z=0.03,
    );
    s.foe("cinder", 250.6, 2.3, 1.4);
    s.foe("acolyte", 255.4, 2.4, 0.9);
    s.sign(256.6, 4.0, "Leap, and leap again", 4.0);
    tiles(
        s,
        "bricks4",
        257.0,
        7.4,
        [
            "#####",
            "#####",
            "#####",
            "#####",
            "#####",
            "#####",
            "#####",
            "#####",
            "#####",
        ],
    );
    s.jar(258.0, 7.4, 6, 2);
    s.thorns(k, 266.4, 0.4, 9.0);
    s.add(
        "fire2",
        (266.5, 0.82, -0.07),
        Sprite={
            "image": "fx/lava",
            "wide": 8.96,
            "tall": 3.0,
            "tiled": True,
            "dots": 100.0,
            "pivot_y": 1.0,
            "lit": 0.0,
            "shine": 0.0,
            "haze": 0.0,
            "order": 2,
            "look": "flowing",
            "values": [0.012, 0.0, 0.0],
        },
    );
    s.add(
        "firelight",
        (266.4, 1.4, -0.6),
        Light={"color": [1.0, 0.42, 0.12], "power": 46.0, "reach": 9.0},
    );
    s.add(
        "shimmer",
        (266.4, 3.8, -0.3),
        Sprite={"wide": 9.4, "tall": 7.0, "warp": 0.018, "order": 40},
    );
    s.add(
        "sparks",
        (266.4, 0.8, 0.1),
        Particles={
            "rate": 20.0,
            "life": 2.6,
            "speed": 2.6,
            "vary": 0.7,
            "spread": 24.0,
            "radius": 4.0,
            "pull": [0.2, 0.7, 0.0],
            "size": 0.045,
            "color": [1.0, 0.5, 0.16],
            "glow": 4.0,
        },
    );
    s.plank(266.0, 9.2, 2.2);
    s.foe("moth", 266.0, 12.0, 4.0);
    tiles(
        s,
        "bricks5",
        271.0,
        7.4,
        [
            "##############",
            "##############",
            "##############",
            "##############",
            "##############",
            "##############",
            "##############",
            "##############",
            "##############",
        ],
    );
    s.foe("acolyte", 276.0, 7.4, 3.0, "guard4");
    s.foe("cinder", 279.0, 7.4, 2.0, "guard5");
    s.gate("gate-hall", 282.0, 7.4, "guard4,guard5", 3.4);
    tiles(
        s,
        "lintel2",
        280.6,
        20.0,
        ["###", "###", "###", "###", "###", "###", "###", "###", "###"],
    );
    s.roof(
        "kilnroof",
        k,
        [
            (181, 15.5),
            (190, 15.2),
            (200, 16.6),
            (214, 17.2),
            (228, 16.4),
            (240, 17.4),
            (252, 17.0),
            (264, 17.6),
            (278, 16.8),
            (290, 17.2),
        ],
        high=8.0,
    );
    for (x, y, what, size) in [
        (194.4, 4.0, "bloom1", 1.0),
        (192.4, 4.0, "fern1", 1.0),
        (248.6, 2.5, "shroom1", 1.2),
        (253.4, 2.2, "bloom1", 1.1),
    ] {
        s.plant(k, x, y, what, size);
    }
    r = rng(43);
    for n in range(13) {
        x = 191 + n * 7.4 + r.uniform(-2, 2);
        if n % 2 == 0 {
            s.add(
                "hang",
                (x, 22.4, 3.4 + r.uniform(0, 3)),
                Sprite={
                    "image": f"back/{k}_hang",
                    "dots": r.uniform(56, 72),
                    "pivot_y": 1.0,
                    "order": -10,
                },
            );
        }
        if n % 5 == 2 {
            s.near(k, x + 2, 15.2, mirror=`bool(n % 2));
        }
        s.motes(k, x, 8.0);
    }
    for (x, y) in [(196.6, 15.6), (229.6, 16.2), (249.6, 16.8), (275.4, 16.6)] {
        s.add(
            "chain",
            (x, y, 0.35),
            Sprite={
                "wide": 0.05,
                "tall": 4.4,
                "pivot_y": 1.0,
                "color": [0.08, 0.05, 0.06],
                "lit": 0.3,
                "order": -3,
            },
        );
        s.lantern(x, y - 4.2);
    }
}

impl hall(s) -> any {
    x: any;
    k = "hall";
    s.deep(k, 280, 330, 8.0, 53, art="drown", far_y=12, density=0.9);
    s.region(k, 282.5, 327.4, -10, 40);
    s.region("dawn", 327.4, 380, -10, 40);
    for n in range(3) {
        s.back(
            "dawn",
            "dawn-far",
            (266 + n * 113.5, 14, 60),
            image="back/dawn_far",
            wide=113.8,
            lit=0.0,
            haze=0.0,
            mirror=`bool(n % 2),
        );
    }
    for (x, z, sz, m) in [
        (326, 22, 1.5, 2),
        (339, 26, 1.7, 3),
        (352, 20, 1.3, 0),
        (366, 25, 1.6, 2),
        (333, 12, 1.0, 3),
        (358, 11, 1.05, 1),
    ] {
        s.back(
            "dawn",
            "dawn-tree",
            (x, 1.0 - z * 0.1, z),
            image=f"back/root_trunk{1 + m}",
            dots=62.0 / sz,
            pivot_y=0.0,
            mirror=`bool(m % 2),
            color=[0.86, 0.66, 0.62],
            haze=0.62,
        );
    }
    for (x, z, w) in [(334, 16, 30), (350, 14, 34), (366, 18, 30)] {
        s.back(
            "dawn",
            "dawn-mist",
            (x, 6.5, z),
            image="fx/fog",
            wide=`float(w),
            color=[1.0, 0.82, 0.62],
            alpha=0.5,
            lit=0.0,
            haze=0.0,
        );
    }
    for (n, x) in enumerate(range(328, 368, 5)) {
        s.back(
            "dawn",
            "dawn-dusk",
            (x, 8.3 + 0.075 * (x - 328), 1.6 + 0.3 * (n % 2)),
            image="fx/fog",
            wide=15.0,
            tall=6.4,
            color=[0.3, 0.22, 0.42],
            alpha=0.42,
            lit=0.0,
            haze=0.0,
            order=-3,
        );
    }
    s.back(
        "dawn",
        "dawn-sun",
        (349.0, 13.5, 44),
        image="fx/glow",
        wide=46.0,
        tall=46.0,
        color=[1.0, 0.78, 0.42],
        alpha=0.95,
        add=1.0,
        lit=0.0,
        haze=0.0,
    );
    for (n, x) in enumerate([331, 348, 361]) {
        s.back(
            "dawn",
            "dawn-bank",
            (x, 2.4 + 0.09 * (x - 329), 4.4),
            image="back/root_crag",
            dots=110.0,
            pivot_y=0.0,
            color=[0.44, 0.38, 0.52],
            lit=0.6,
            haze=0.8,
            mirror=`bool(n % 2),
        );
    }
    for (x, z, a) in [
        (331, 5, 0.5),
        (338, 9, 0.6),
        (345, 4, 0.5),
        (353, 8, 0.6),
        (361, 5, 0.5),
    ] {
        s.back(
            "dawn",
            "dawn-ray",
            (x, 22, z),
            image="fx/ray",
            wide=7.0,
            tall=18.0,
            pivot_y=1.0,
            color=[1.0, 0.86, 0.56],
            alpha=a,
            add=1.0,
            lit=0.0,
            haze=0.0,
        );
    }
    s.frame(281.5, 299.0, 3.4, 20.0);
    s.frame(299.0, 326.0, 5.6, 21.0, 15.0);
    s.frame(326.0, 362.0, 3.4, 20.0);
    s.ground(
        "hallfloor",
        "root",
        [
            (284.4, 7.0),
            (285.6, 7.38),
            (290, 7.4),
            (298, 7.4),
            (312, 7.4),
            (327, 7.4),
            (334, 7.45),
            (342, 8.0),
            (350, 8.6),
            (358, 9.0),
            (372, 9.4),
        ],
        deep=12,
        grows=False,
        order=1,
    );
    for (n, (x, y, d)) in enumerate([
        (284.9, 3.9, 215.0),
        (285.5, 1.4, 190.0),
        (284.5, -0.9, 200.0),
    ]) {
        s.add(
            "rubble",
            (x, y, -0.02 - 0.01 * n),
            Sprite={
                "image": "back/root_crag",
                "dots": d,
                "pivot_y": 0.0,
                "mirror": `bool(n % 2),
                "order": 1,
            },
        );
    }
    s.ground(
        "morning",
        "root",
        [(328.2, 7.44), (334, 7.47), (342, 8.02), (350, 8.62), (358, 9.02), (371, 9.4)],
        deep=2,
        solid=False,
        order=1,
        color=[1.25, 1.02, 0.62],
    );
    s.perch("rest-hall", 291.0, 7.4, k);
    for (x, y) in [
        (333, 9.6),
        (338, 10.2),
        (341, 9.4),
        (348, 11.0),
        (351, 10.2),
        (356, 11.4),
    ] {
        flutter(s, x, y, 2.6, size=0.6);
    }
    s.gate("gate-in", 299.4, 7.35, "arena", 4.6);
    s.gate("gate-out", 325.6, 7.35, "won", 4.6);
    s.roof(
        "hallroof",
        "root",
        [
            (281, 18.4),
            (290, 17.6),
            (298.4, 17.0),
            (299.2, 12.6),
            (300.4, 12.4),
            (301.6, 17.4),
            (312, 18.6),
            (323.4, 17.6),
            (324.6, 12.4),
            (326.4, 12.4),
            (327.2, 14.0),
            (328.4, 22.0),
        ],
        high=8.0,
    );
    s.add(
        "snuffer",
        (318.0, 7.4, 0.0),
        Puppet={"puppet": "boss/snuffer", "lit": 0.95, "shine": 1.5, "order": 2},
        Animator={"moves": "boss/snuffer"},
        Tyrant={"left": -17.4, "right": 6.4, "gates": "gate-in"},
    );
    s.add(
        "gloom",
        (318.0, 12.0, -1.2),
        Light={"color": [0.72, 0.4, 1.0], "power": 0.1, "reach": 11.0},
    );
    for x in (303.4, 308.4, 316.6, 321.6) {
        s.add(
            "pillar",
            (x, 6.4 - x % 3 * 0.9, 2.2),
            Sprite={
                "image": "back/drown_trunk%d" % (1 + `int(x) % 2),
                "dots": 104.0 - x % 2 * 9,
                "pivot_y": 0.0,
                "color": [0.36, 0.32, 0.52],
                "mirror": `int(x * 10) % 4 < 2,
                "order": -10,
            },
        );
    }
    for x in (287.0, 295.0, 305.8, 312.5, 319.2) {
        s.add(
            "chain",
            (x, 17.4, 0.35),
            Sprite={
                "wide": 0.05,
                "tall": 3.2,
                "pivot_y": 1.0,
                "color": [0.06, 0.05, 0.1],
                "lit": 0.3,
                "order": -3,
            },
        );
        s.lantern(x, 14.4, power=11.0);
    }
    for (n, x) in enumerate((305.0, 312.6, 320.2)) {
        s.back(
            "hall",
            "hall-pool",
            (x, 11.2, 4.4 + 0.2 * n),
            image="fx/fog",
            wide=15.0,
            tall=11.0,
            color=[0.62, 0.56, 0.92],
            alpha=0.42,
            add=0.5,
            lit=0.0,
            haze=0.0,
            order=-12,
        );
    }
    s.add(
        "greatlight",
        (346.0, 13.4, -2.4),
        Light={"color": [1.0, 0.78, 0.5], "power": 60.0, "reach": 22.0},
    );
    for (x, y, what, size) in [
        (331.0, 7.4, "bloom1", 1.0),
        (339.0, 7.8, "bloom2", 1.1),
        (343.0, 8.1, "bloom1", 1.2),
        (350.6, 8.6, "shroom1", 1.0),
        (353.0, 8.75, "bloom1", 1.2),
        (287.4, 7.4, "shroom2", 1.2),
    ] {
        s.plant("root", x, y, what, size);
    }
    for n in range(10) {
        s.motes(k, 286 + n * 7.4, 11.0);
    }
}

impl fore(s) -> any {
    r = rng(909);
    def put(image, x, y, dots, color, pivot := 0.0, order := 60) -> any {
        s.add(
            "fore",
            (x, y, -3.0 + r.uniform(-0.4, 0.3)),
            Sprite={
                "image": image,
                "dots": dots,
                "pivot_y": pivot,
                "blur": 4.5,
                "color": color,
                "lit": 0.0,
                "haze": 0.0,
                "mirror": `bool(r.integers(0, 2)),
                "order": order,
            },
        );
    }
    for x in range(-12, 104, 17) {
        put("flora/root_fern1", x + r.uniform(-3, 3), -3.3, 52.0, [0.1, 0.2, 0.2]);
    }
    for x in range(112, 134, 16) {
        put("back/drown_crag2", x + r.uniform(-3, 3), -28.6, 190.0, [0.12, 0.16, 0.34]);
    }
    for x in range(200, 280, 22) {
        put("back/kiln_crag", x + r.uniform(-3, 3), -3.4, 200.0, [0.2, 0.1, 0.14]);
    }
    for x in range(290, 330, 13) {
        put("back/drown_crag2", x + r.uniform(-3, 3), 1.6, 190.0, [0.14, 0.11, 0.26]);
    }
    for x in range(334, 368, 11) {
        put(
            "flora/root_fern1",
            x + r.uniform(-2, 2),
            4.0 + 0.045 * (x - 334),
            52.0,
            [0.16, 0.2, 0.24],
        );
    }
}

impl build -> any {
    s = World("world.scene");
    s.add("air", Ambience={"light": [0.5, 0.62, 0.72]});
    s.add(
        "hero",
        (-15.0, 0.6, 0),
        Puppet={"puppet": "hero/wick", "lit": 0.42, "shine": 0.4, "order": 3},
        Animator={"moves": "hero/wick"},
    );
    s.add(
        "hero-flame",
        (-15.0, 2.0, 0),
        Sprite={
            "sheet": "hero/flame",
            "clip": "burn",
            "lit": 0.0,
            "haze": 0.0,
            "add": 0.45,
            "shine": 0.5,
            "order": 2,
        },
        Animator={},
    );
    s.add(
        "hero-lamp",
        (-15.0, 2.0, -0.9),
        Light={"color": [1.0, 0.62, 0.27], "power": 30.0, "reach": 9.5},
    );
    s.add(
        "hero-halo",
        (-15.0, 2.0, 0.3),
        Sprite={
            "image": "fx/glow",
            "wide": 5.2,
            "tall": 5.2,
            "color": [1.0, 0.58, 0.24],
            "alpha": 0.27,
            "add": 1.0,
            "lit": 0.0,
            "haze": 0.0,
            "order": -1,
        },
    );
    `root(s);
    drown(s);
    landmarks(s);
    fore(s);
    kiln(s);
    hall(s);
    s.write();
    print(len(s.rows), "entities");
}

impl run(want: list[str]) {
    build();
}
