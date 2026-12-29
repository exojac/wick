impl tune(name, tempo, voices, echo := 0.45, gain := 0.9) -> any {
    out = ["format = 1", f"tempo = {tempo}", f"echo = {echo}", f"gain = {gain}", ""];
    for v in voices {
        out.append("[[voice]]");
        for (k, x) in v.items() {
            out.append(f"{k} = \"{x}\"" if isinstance(x, `str) else f"{k} = {x}");
        }
        out.append("");
    }
    open(os.path.join(OUT, "music", name + ".tune"), "w").write(("\n").join(out));
}

impl chords(rows, beats) -> any {
    return " | ".join(f"{"+".join(r.split())}:{beats}" for r in rows);
}

impl arps(rows, step, order := (0, 1, 2, 3, 2, 1)) -> any {
    out: any = [];
    for r in rows {
        n = r.split();
        out.append(" ".join(f"{n[k % len(n)]}:{step}" for k in order));
    }
    return " | ".join(out);
}

impl make -> any {
    os.makedirs(os.path.join(OUT, "music"), exist_ok=True);
    `root: any = [
        "a2 e3 c4",
        "f2 c3 a3",
        "d2 a2 f3",
        "e2 b2 g#3",
        "a2 e3 c4",
        "f2 c3 a3",
        "g2 d3 b3",
        "e2 b2 g#3",
    ];
    tune(
        "root",
        66,
        [
            {
                "wave": "pad",
                "volume": 0.22,
                "bright": 1400,
                "attack": 0.8,
                "release": 1.6,
                "notes": chords(`root, 6),
            },
            {
                "wave": "pluck",
                "volume": 0.2,
                "bright": 3000,
                "notes": arps(
                    [
                        "a3 c4 e4 a4",
                        "f3 a3 c4 f4",
                        "d3 f3 a3 d4",
                        "e3 g#3 b3 e4",
                        "a3 c4 e4 a4",
                        "f3 a3 c4 f4",
                        "g3 b3 d4 g4",
                        "e3 g#3 b3 e4",
                    ],
                    1,
                ),
            },
            {
                "wave": "flute",
                "volume": 0.24,
                "bright": 2600,
                "attack": 0.08,
                "release": 0.5,
                "notes": "e5:2 a5:2 c6:1 b5:1 | a5:4 .:2 | f5:2 a5:2 d6:1 c6:1 | b5:5 "
                    ".:1 | e5:2 a5:2 c6:1 b5:1 | c6:3 a5:3 | b5:2 g5:2 d5:2 | e5:5 .:1 "
                    "| .:48",
            },
            {
                "wave": "bell",
                "volume": 0.1,
                "notes": ".:48 | a5:3 e6:3 | c6:6 | f5:3 a5:3 | g#5:6 | c6:3 b5:3 | "
                    "a5:6 | d6:3 b5:3 | g#5:6",
            },
            {
                "wave": "noise",
                "volume": 0.035,
                "bright": 420,
                "sway": 9,
                "echo": 0,
                "notes": "x:48",
            },
        ],
    );
    drown = ["d2 a2 f3", "c2 g2 eb3", "bb1 f2 d3", "a1 e2 c#3"];
    tune(
        "drown",
        54,
        [
            {
                "wave": "pad",
                "volume": 0.26,
                "bright": 900,
                "attack": 1.2,
                "release": 2.4,
                "notes": chords(drown, 8),
            },
            {
                "wave": "bell",
                "volume": 0.15,
                "notes": "d5:1.5 a5:1.5 f6:3 e6:2 | eb5:1.5 g5:1.5 d6:5 | d5:1.5 "
                    "f5:1.5 c6:3 bb5:2 | c#5:3 e5:3 a5:2",
            },
            {
                "wave": "flute",
                "volume": 0.17,
                "bright": 1500,
                "attack": 0.3,
                "release": 1.2,
                "notes": ".:32 | a5:3 d6:3 f6:1 e6:1 | d6:6 .:2 | f5:3 bb5:3 d6:2 | "
                    "c#6:6 .:2",
            },
            {"wave": "sine", "volume": 0.22, "notes": "d2:8 | c2:8 | bb1:8 | a1:8"},
            {
                "wave": "noise",
                "volume": 0.05,
                "bright": 260,
                "sway": 11,
                "echo": 0,
                "notes": "x:32",
            },
        ],
        0.65,
    );
    kiln = ["c2 g2 eb3", "ab1 eb2 c3", "f2 c3 ab3", "g2 d3 b3"];
    tune(
        "kiln",
        88,
        [
            {
                "wave": "pad",
                "volume": 0.2,
                "bright": 1100,
                "attack": 0.4,
                "release": 1.0,
                "notes": chords(kiln, 8),
            },
            {
                "wave": "bass",
                "volume": 0.3,
                "notes": "c2:1.5 c2:0.5 .:1 g2:1 c2:2 eb2:1 d2:1 | ab1:1.5 ab1:0.5 .:1 "
                    "eb2:1 ab1:2 c2:1 bb1:1 | f1:1.5 f1:0.5 .:1 c2:1 f1:2 ab1:1 g1:1 | "
                    "g1:1.5 g1:0.5 .:1 d2:1 g1:2 b1:1 d2:1",
            },
            {"wave": "kick", "volume": 0.34, "notes": "x .:1 x:0.5 x:0.5 .:1"},
            {
                "wave": "marimba",
                "volume": 0.2,
                "notes": arps(
                    ["c4 eb4 g4 c5", "ab3 c4 eb4 ab4", "f3 ab3 c4 f4", "g3 b3 d4 g4"],
                    0.5,
                    (0, 2, 1, 2, 3, 2, 1, 2, 0, 2, 1, 2, 3, 2, 1, 2),
                ),
            },
            {
                "wave": "flute",
                "volume": 0.17,
                "bright": 1800,
                "attack": 0.1,
                "notes": ".:32 | g5:3 c6:3 eb6:1 d6:1 | c6:6 .:2 | ab5:3 c6:3 f6:2 | "
                    "d6:4 b5:4",
            },
            {
                "wave": "noise",
                "volume": 0.05,
                "bright": 500,
                "sway": 5,
                "echo": 0,
                "notes": "x:32",
            },
        ],
        0.4,
    );
    boss = [
        "a2 e3 c4",
        "a2 e3 c4",
        "f2 c3 a3",
        "g2 d3 b3",
        "a2 e3 c4",
        "c3 g3 e4",
        "d3 a3 f4",
        "e3 b3 g#4",
    ];
    tune(
        "boss",
        148,
        [
            {
                "wave": "pad",
                "volume": 0.2,
                "bright": 2200,
                "attack": 0.05,
                "release": 0.4,
                "notes": chords(boss, 4),
            },
            {
                "wave": "saw",
                "volume": 0.13,
                "bright": 900,
                "notes": " | ".join(
                    " ".join(f"{b}:0.5" for b in (n, n, n, u, n, n, u, n))
                    for (n, u) in (
                        ("a1", "a2"),
                        ("a1", "c2"),
                        ("f1", "f2"),
                        ("g1", "g2"),
                        ("a1", "a2"),
                        ("c2", "c3"),
                        ("d2", "d3"),
                        ("e2", "e3"),
                    ),
                ),
            },
            {"wave": "kick", "volume": 0.42, "notes": "x x:0.5 x:0.5 x x"},
            {"wave": "snare", "volume": 0.2, "notes": ".:1 x .:1 x:0.75 x:0.25"},
            {"wave": "hat", "volume": 0.08, "notes": "x:0.5"},
            {
                "wave": "bell",
                "volume": 0.19,
                "notes": ".:32 | e5:1 a5:1 c6:1 b5:1 | a5:3 .:1 | a5:1 c6:1 f6:1 e6:1 "
                    "| d6:3 .:1 | e6:1 c6:1 a5:1 e5:1 | g5:2 e6:2 | f6:1 e6:1 d6:1 "
                    "a5:1 | b5:2 g#5:2",
            },
            {
                "wave": "flute",
                "volume": 0.22,
                "bright": 2600,
                "notes": ".:64 | e5:1 a5:1 c6:1 b5:1 | a5:4 | a5:1 c6:1 f6:1 e6:1 | "
                    "d6:4 | e6:2 c6:2 | g6:4 | f6:2 d6:2 | e6:4",
            },
        ],
        0.3,
    );
    tune(
        "quiet",
        58,
        [
            {
                "wave": "pad",
                "volume": 0.24,
                "bright": 1100,
                "attack": 1.2,
                "release": 2.4,
                "notes": chords(["a2 e3 b3", "f2 c3 a3", "c3 g3 e4", "g2 d3 b3"], 8),
            },
            {
                "wave": "pluck",
                "volume": 0.16,
                "notes": "e4:1.5 a4:1.5 c5:1 b4:4 | a4:2 c5:2 f5:4 | e5:1.5 g5:1.5 "
                    "c6:1 b5:4 | d5:2 b4:2 g4:4",
            },
            {
                "wave": "bell",
                "volume": 0.07,
                "notes": ".:6 e6:2 | .:6 c6:2 | .:4 g6:4 | .:6 d6:2",
            },
        ],
        0.6,
    );
    tune(
        "dawn",
        72,
        [
            {
                "wave": "pad",
                "volume": 0.25,
                "bright": 2000,
                "attack": 0.6,
                "release": 1.6,
                "notes": chords(
                    ["a2 e3 c#4", "f#2 c#3 a3", "d2 a2 f#3", "e2 b2 g#3"], 8
                ),
            },
            {
                "wave": "pluck",
                "volume": 0.2,
                "notes": arps(
                    ["a3 c#4 e4 a4", "f#3 a3 c#4 f#4", "d3 f#3 a3 d4", "e3 g#3 b3 e4"],
                    0.5,
                    (0, 1, 2, 3) * 4,
                ),
            },
            {
                "wave": "flute",
                "volume": 0.27,
                "bright": 2800,
                "notes": "e5:2 a5:2 c#6:2 b5:2 | a5:6 .:2 | f#5:2 a5:2 d6:2 c#6:2 | "
                    "b5:4 e6:4",
            },
            {
                "wave": "bell",
                "volume": 0.12,
                "notes": "a5:4 e6:4 | c#6:8 | f#5:4 d6:4 | g#5:4 b5:4",
            },
        ],
        0.55,
    );
}

impl run(want: list[str]) {
    make();
}
