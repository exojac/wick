impl tone(color: int, alpha: float) -> int {
    return color & 0xffffff00 | int(max(0.0, min(1.0, alpha)) * (color & 255));
}

impl Screen.draw(panel: Panel, near: str, ask: bool, boss: float, begun: float) {
    tale = self.tale;
    s = panel.height / 720.0;
    seen = min(1.0, max(0.0, begun * 1.4 - 0.6));
    if tale.health != self.shown {
        (self.shown, self.since) = (tale.health, 0.0);
    }
    self.since += 1.0 / 60.0;
    self.wax += (tale.wax / MOST_WAX - self.wax) * 0.12;
    if int(self.counted + 0.5) != tale.embers {
        self.fresh = 0.0;
        gap = tale.embers - self.counted;
        self.counted += gap * 0.14 if abs(gap) > 0.6 else gap;
    }
    self.fresh += 1.0 / 60.0;
    panel.picture(
        "fx/glow",
        -230.0 * s,
        -190.0 * s,
        760.0 * s,
        440.0 * s,
        tone(0x03050aff, seen * 0.85),
    );
    pop = max(0.0, 1.0 - self.since * 3.2);
    (x0, y0) = (34.0 * s, 26.0 * s);
    for k in range(6) {
        full = k < round(self.wax * 6.0 + 0.2);
        turn = k / 6.0 * math.tau - math.pi / 2.0;
        (cx, cy) = (x0 + 30.0 * s, y0 + 34.0 * s);
        (px, py) = (cx + math.cos(turn) * 27.0 * s, cy + math.sin(turn) * 27.0 * s);
        size = (9.0 if full else 6.0) * s;
        panel.canvas.circle(
            px, py, size / 2.0, tone(0xffe6b0ff if full else 0xa99abf66, seen)
        );
    }
    panel.picture(
        "ui/flame",
        x0 + 13.0 * s,
        y0 + 12.0 * s,
        34.0 * s,
        42.0 * s,
        tone(0xffffffff, seen * (1.0 if tale.wax >= HEAL else 0.55)),
    );
    for k in range(tale.most) {
        lit = k < tale.health;
        jump = pop * (1.0 if k == tale.health or k == tale.health - 1 else 0.0);
        beat = 1.0 + 0.05 * math.sin(tale.clock * 5.0 + k * 1.3) if lit else 1.0;
        (w, h) = (30.0 * s * (1.0 + jump * 0.5), 38.0 * s * beat * (1.0 + jump * 0.5));
        panel.picture(
            "ui/flame" if lit else "ui/spent",
            x0 + (84.0 + k * 34.0) * s - w / 2.0 + 15.0 * s,
            y0 + 40.0 * s - h,
            w,
            h,
            tone(0xffffffff, seen),
        );
    }
    glow = 0.62 + 0.38 * max(0.0, 1.0 - self.fresh * 0.6);
    panel.picture(
        "props/ember",
        x0 + 84.0 * s,
        y0 + 52.0 * s,
        15.0 * s,
        18.0 * s,
        tone(0xffffffff, seen * glow),
    );
    panel.text(
        str(int(self.counted + 0.5)),
        x0 + 107.0 * s,
        y0 + 48.0 * s,
        25.0 * s,
        tone(0xfff0d0ff, seen * glow),
    );
    if boss > 0.0 {
        (w, x, y) = (520.0 * s, panel.width / 2.0, panel.height - 62.0 * s);
        panel.text("The Snuffer", x, y - 32.0 * s, 24.0 * s, 0xe8d8ffff, "center");
        panel.box(
            x - w / 2.0 - 3.0 * s,
            y - 3.0 * s,
            w + 6.0 * s,
            12.0 * s,
            0x0a0612cc,
            6.0 * s,
        );
        panel.box(x - w / 2.0, y, w * boss, 6.0 * s, 0xc88cffff, 3.0 * s);
    }
    said = near;
    if ask {
        said = "Rest     E";
    }
    if tale.worded < 3.0 and tale.words and not said {
        self._words(panel, s, tale.words);
    } elif said {
        self._words(panel, s, said);
    }
    self._title(panel, s);
    if tale.dark > 0.0 {
        panel.canvas.rect(
            0.0,
            0.0,
            float(panel.width),
            float(panel.height),
            tone(0x05040aff, tale.dark),
        );
    }
}

impl Screen._words(panel: Panel, s: float, said: str) {
    (w, h) = panel.measure(said, 24.0 * s);
    (x, y) = (panel.width / 2.0, panel.height * 0.80);
    panel.box(
        x - w / 2.0 - 28.0 * s,
        y - 13.0 * s,
        w + 56.0 * s,
        h + 26.0 * s,
        0x080610b0,
        20.0 * s,
    );
    panel.text(said, x, y, 24.0 * s, 0xf6ead2ff, "center");
}

impl Screen._title(panel: Panel, s: float) {
    tale = self.tale;
    if tale.shown > 3.6 or not tale.title {
        return;
    }
    a = min(1.0, tale.shown * 1.1) * min(1.0, max(0.0, (3.6 - tale.shown) * 0.9));
    (x, y) = (panel.width / 2.0, 34.0 * s);
    (w, _) = panel.measure(tale.title, 46.0 * s);
    (under, _) = panel.measure(tale.under, 22.0 * s) if tale.under else (0.0, 0.0);
    wide = max(w, under) * 1.5 + 420.0 * s;
    panel.picture(
        "fx/glow",
        x - wide * 0.7,
        y - 190.0 * s,
        wide * 1.4,
        470.0 * s,
        tone(0x04060cff, a * 0.97),
    );
    panel.text(tale.title, x, y, 46.0 * s, tone(0xfff3dcff, a), "center");
    line = (w * 0.5 + 34.0 * s) * min(1.0, tale.shown * 0.9);
    panel.canvas.line(
        x - line,
        y + 58.0 * s,
        x + line,
        y + 58.0 * s,
        1.5 * s,
        tone(0xffc878ff, a * 0.9),
    );
    if tale.under {
        panel.text(
            tale.under, x, y + 67.0 * s, 22.0 * s, tone(0xe6d8c4ff, a), "center"
        );
    }
}
