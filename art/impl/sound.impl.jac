impl t_(s) -> any {
    return np.arange(`int(SR * s)) / SR;
}

impl white(s, seed := 1) -> any {
    return rng(seed).uniform(-1, 1, `int(SR * s));
}

impl band(x, lo, hi) -> any {
    f = np.fft.rfft(x);
    fr = np.fft.rfftfreq(len(x), 1 / SR);
    k = 1 / (1 + (lo / np.maximum(fr, 1)) ** 4) / (1 + (fr / hi) ** 4);
    return np.fft.irfft(f * k, len(x));
}

impl swept(x, freqs, width) -> any {
    n = len(x);
    out = np.zeros(n);
    win = 1024;
    w = np.hanning(win);
    for at in range(0, n - win, win // 2) {
        f0 = np.interp(at / n, np.linspace(0, 1, len(freqs)), freqs);
        fr = np.fft.rfftfreq(win, 1 / SR);
        k = np.exp(-(np.log2(np.maximum(fr, 20) / f0) / width) ** 2);
        out[at:at + win] += np.fft.irfft(np.fft.rfft(x[at:at + win] * w) * k, win);
    }
    return out;
}

impl env(n, a, d, curve_ := 4.0) -> any {
    t = np.arange(n) / SR;
    return np.minimum(1, t / max(a, 0.0001))
        * np.exp(-np.maximum(0, t - a) / d * curve_ / 4);
}

impl glide(s, f0, f1, power := 1.0) -> any {
    t = t_(s);
    f = f0 + (f1 - f0) * (t / s) ** power;
    return np.sin(2 * np.pi * np.cumsum(f) / SR);
}

impl bell(
    s,
    f,
    partials := (
        (1, 1, 1),
        (2.0, 0.5, 0.7),
        (2.76, 0.4, 0.5),
        (4.07, 0.25, 0.35),
        (5.4, 0.18, 0.22),
    ),
    d := 0.9,
) -> any {
    t = t_(s);
    return sum(
        a * np.sin(2 * np.pi * f * r * t) * np.exp(-t / (d * k))
        for (r, a, k) in partials,
    );
}

impl room(x, wet := 0.25, s := 0.9, seed := 3) -> any {
    n = `int(SR * s);
    ir = white(s, seed) * np.exp(-np.arange(n) / SR / (s * 0.24));
    ir = band(ir, 200, 5200);
    y = np.convolve(
        np.concatenate([x, np.zeros(n)]), ir / np.sqrt((ir ** 2).sum()), "full"
    )[:len(x) + n]
        if len(x) < 30000
        else np.fft.irfft(
            np.fft.rfft(x, len(x) + 2 * n)
                * np.fft.rfft(ir / np.sqrt((ir ** 2).sum()), len(x) + 2 * n),
        )[:len(x) + n];
    return np.concatenate([x, np.zeros(n)]) + y * wet;
}

impl save(name, x, peak := 0.85) -> any {
    x = x / max(1e-06, np.abs(x).max()) * peak;
    n = min(len(x), 600);
    x[-n:] *= np.linspace(1, 0, n);
    with wave.open(os.path.join(OUT, "sfx", name + ".wav"), "wb") as f {
        f.setnchannels(1);
        f.setsampwidth(2);
        f.setframerate(SR);
        f.writeframes((x * 32767).astype(np.int16).tobytes());
    }
}

impl add(*xs as tuple) -> any {
    n = max(len(x) for x in xs);
    out = np.zeros(n);
    for x in xs {
        out[:len(x)] += x;
    }
    return out;
}

impl make -> any {
    for k in range(3) {
        n = white(0.24, 10 + k);
        w = swept(n, [900 + 200 * k, 3400 + 300 * k, 5200, 1800], 0.55)
            * env(len(n), 0.035, 0.07);
        save(
            f"swing{k + 1}",
            add(
                w,
                0.1
                    * glide(0.16, 2600 + 160 * k, 3400)
                    * env(`int(SR * 0.16), 0.01, 0.05),
            ),
            0.5,
        );
    }
    for k in range(2) {
        body = glide(0.2, 260 - 30 * k, 62) * env(`int(SR * 0.2), 0.001, 0.055);
        crack = band(white(0.1, 20 + k), 900, 7000)
            * env(`int(SR * 0.1), 0.0005, 0.016);
        save(
            f"hit{k + 1}",
            room(
                add(body, 0.8 * crack, 0.22 * bell(0.2, 1500 + 300 * k, d=0.05)),
                0.12,
                0.4,
            ),
        );
    }
    save(
        "clang",
        room(
            add(
                bell(0.7, 1240, d=0.22),
                0.5 * band(white(0.05), 2000, 9000) * env(`int(SR * 0.05), 0.001, 0.01),
            ),
            0.25,
        ),
    );
    save(
        "hurt",
        room(
            add(
                glide(0.5, 330, 70, 0.4) * env(`int(SR * 0.5), 0.002, 0.16),
                0.7
                    * swept(white(0.4, 5), [4000, 600, 200], 0.7)
                    * env(`int(SR * 0.4), 0.002, 0.12),
                0.4 * bell(0.5, 392, d=0.2),
            ),
            0.3,
        ),
    );
    save(
        "death",
        room(
            add(
                swept(white(1.6, 8), [3000, 1200, 300, 120], 0.8)
                    * env(`int(SR * 1.6), 0.02, 0.5),
                0.6 * glide(1.4, 420, 52, 0.6) * env(`int(SR * 1.4), 0.01, 0.5),
            ),
            0.5,
            1.6,
        ),
    );
    save(
        "leap",
        add(
            swept(white(0.17, 6), [500, 1400, 2400], 0.6)
                * env(`int(SR * 0.17), 0.02, 0.05),
            0.25 * glide(0.14, 300, 620) * env(`int(SR * 0.14), 0.01, 0.05),
        ),
        0.35,
    );
    save(
        "wings",
        add(
            swept(white(0.3, 7), [600, 2600, 1200], 0.7)
                * env(`int(SR * 0.3), 0.03, 0.09),
            0.3 * bell(0.4, 880, d=0.12),
        ),
        0.45,
    );
    save(
        "land",
        add(
            glide(0.12, 130, 50) * env(`int(SR * 0.12), 0.001, 0.035),
            0.5 * band(white(0.1, 9), 300, 2600) * env(`int(SR * 0.1), 0.001, 0.022),
        ),
        0.4,
    );
    for k in range(3) {
        save(
            f"step{k + 1}",
            band(white(0.07, 30 + k), 500, 3000 + 500 * k)
                * env(`int(SR * 0.07), 0.002, 0.014),
            0.18,
        );
    }
    save(
        "dash",
        add(
            swept(white(0.36, 12), [700, 4200, 2600, 500], 0.8)
                * env(`int(SR * 0.36), 0.02, 0.1),
            0.5 * glide(0.3, 190, 80) * env(`int(SR * 0.3), 0.005, 0.09),
        ),
        0.6,
    );
    save(
        "ember",
        add(
            bell(0.35, 1318, d=0.1),
            0.6 * np.concatenate([np.zeros(2600), bell(0.3, 1976, d=0.09)]),
        ),
        0.35,
    );
    save(
        "jar",
        room(
            add(
                band(white(0.3, 15), 1200, 8000) * env(`int(SR * 0.3), 0.001, 0.05),
                0.5
                    * bell(
                        0.3, 720, ((1, 1, 1), (1.7, 0.8, 0.6), (2.9, 0.6, 0.4)), d=0.06
                    ),
                np.concatenate([
                    np.zeros(2000),
                    0.4
                        * band(white(0.2, 16), 2500, 9000)
                        * env(`int(SR * 0.2), 0.001, 0.03),
                ]),
            ),
            0.12,
            0.3,
        ),
        0.55,
    );
    save(
        "heal",
        room(
            add(
                *[
                    np.concatenate([
                        np.zeros(`int(SR * 0.055 * k)),
                        bell(0.9, f, d=0.4) * 0.6,
                    ])
                    for (k, f) in enumerate((523, 659, 784, 1046, 1318))
                ],
            ),
            0.5,
            1.4,
        ),
        0.5,
    );
    save(
        "charge",
        glide(0.85, 180, 720, 1.6) * np.linspace(0, 1, `int(SR * 0.85)) * 0.6
            + swept(white(0.85, 17), [500, 2200], 0.4)
                * np.linspace(0, 0.7, `int(SR * 0.85)),
        0.28,
    );
    save(
        "gift",
        room(
            add(
                *[
                    np.concatenate([np.zeros(`int(SR * 0.12 * k)), bell(1.8, f, d=0.8)])
                    for (k, f) in enumerate((392, 523, 659, 784, 1046, 1568))
                ],
            ),
            0.7,
            2.4,
        ),
        0.6,
    );
    save(
        "rest",
        room(
            add(
                bell(2.0, 294, d=0.9),
                np.concatenate([np.zeros(6000), bell(2.0, 440, d=0.9) * 0.7]),
                np.concatenate([np.zeros(12000), bell(1.8, 587, d=0.9) * 0.6]),
            ),
            0.6,
            2.0,
        ),
        0.5,
    );
    save(
        "gate",
        room(
            add(
                band(white(0.9, 18), 80, 900) * env(`int(SR * 0.9), 0.02, 0.3),
                bell(0.8, 180, ((1, 1, 1), (2.3, 0.7, 0.6), (3.7, 0.5, 0.4)), d=0.3),
                0.4 * glide(0.4, 90, 45) * env(`int(SR * 0.4), 0.002, 0.12),
            ),
            0.4,
            1.2,
        ),
    );
    save(
        "spit",
        add(
            glide(0.16, 520, 150) * env(`int(SR * 0.16), 0.004, 0.05),
            0.4 * band(white(0.1, 19), 400, 2500) * env(`int(SR * 0.1), 0.002, 0.03),
        ),
        0.45,
    );
    save(
        "ring",
        room(add(bell(1.6, 330, d=0.7), 0.5 * bell(1.6, 496, d=0.5)), 0.6, 1.8),
        0.6,
    );
    save(
        "burst",
        room(
            add(
                glide(0.7, 160, 32) * env(`int(SR * 0.7), 0.001, 0.2),
                band(white(0.6, 22), 120, 4200) * env(`int(SR * 0.6), 0.001, 0.12),
            ),
            0.35,
            1.1,
        ),
    );
    save(
        "slam",
        room(
            add(
                glide(1.0, 120, 26) * env(`int(SR * 1.0), 0.001, 0.28),
                0.8 * band(white(0.5, 23), 60, 1800) * env(`int(SR * 0.5), 0.001, 0.12),
                0.4 * bell(1.2, 220, d=0.5),
            ),
            0.5,
            1.8,
        ),
    );
    save(
        "whoosh",
        swept(white(0.7, 24), [160, 900, 2200, 500], 0.8)
            * env(`int(SR * 0.7), 0.16, 0.22),
        0.7,
    );
    save(
        "toll",
        room(
            add(
                bell(4.0, 98, d=2.6),
                0.6 * bell(4.0, 147, d=2.0),
                0.4 * glide(0.5, 90, 40) * env(`int(SR * 0.5), 0.001, 0.15),
            ),
            0.8,
            3.0,
        ),
    );
    save(
        "snuff",
        room(
            swept(white(1.2, 25), [2600, 800, 160], 0.9)
                * env(`int(SR * 1.2), 0.01, 0.4),
            0.6,
            2.0,
        ),
        0.6,
    );
    save(
        "splash",
        room(
            add(
                swept(white(0.6, 26), [1800, 900, 500], 0.9)
                    * env(`int(SR * 0.6), 0.005, 0.16),
                0.5 * glide(0.2, 380, 120) * env(`int(SR * 0.2), 0.004, 0.06),
            ),
            0.25,
            0.8,
        ),
        0.55,
    );
    save(
        "drip",
        room(glide(0.09, 700, 1500) * env(`int(SR * 0.09), 0.002, 0.03), 0.6, 1.4),
        0.22,
    );
    save(
        "fire",
        band(white(4.0, 27), 100, 900)
            * (0.6 + 0.4 * np.abs(band(white(4.0, 28), 0.5, 9)))
            + np.array([0.0] * `int(SR * 4)),
        0.4,
    );
    save("talk", glide(0.07, 420, 360) * env(`int(SR * 0.07), 0.004, 0.03), 0.25);
    save(
        "won",
        room(
            add(
                *[
                    np.concatenate([np.zeros(`int(SR * 0.16 * k)), bell(3.0, f, d=1.4)])
                    for (k, f) in enumerate((261, 392, 523, 659, 784, 1046, 1318))
                ],
            ),
            0.8,
            3.0,
        ),
        0.7,
    );
}

impl run(want: list[str]) {
    os.makedirs(os.path.join(OUT, "sfx"), exist_ok=True);
    make();
}
