impl cell_of(x: float, y: float) -> str {
    return f"{math.floor(x / CELL[0])},{math.floor(y / CELL[1])}";
}

impl ink_of(x: float, y: float) -> int {
    if y < -5.0 and 104.0 < x < 192.0 {
        return INKS[1][2];
    }
    return next((ink for (right, _, ink) in INKS if x < right), INKS[0][2]);
}

impl Opening.offered -> list[str] {
    return ["Carry on", "Begin anew"]
        if self.tale.home or self.tale.skills
        else ["Begin"];
}

impl Opening.tick(stage: Stage, pad: Pad) {
    self.since += STEP;
    if self.leaving > 0.0 {
        self.leaving += STEP;
        self.over = self.leaving > 1.1;
        return;
    }
    if self.since < 0.6 {
        return;
    }
    many = len(self.offered());
    self.moved = max(0.0, self.moved - STEP);
    if abs(pad.move_y) > 0.5 and self.moved <= 0.0 and many > 1 {
        self.chosen = (self.chosen + (1 if pad.move_y < 0.0 else many - 1)) % many;
        self.moved = 0.22;
        stage.sound("sfx/step1", volume=0.5);
    } elif abs(pad.move_y) < 0.2 {
        self.moved = 0.0;
    }
    if pad.pressed("jump") or pad.pressed("strike") or pad.pressed("use") {
        (self.leaving, self.anew) = (STEP, self.offered()[self.chosen] == "Begin anew");
        stage.sound("sfx/ember", volume=0.8);
        stage.puff(stage.effect("fx/healed"), stage.joint("hero", "fire"));
    }
}

impl Opening.draw(panel: Panel) {
    s = panel.height / 720.0;
    (w, h) = (float(panel.width), float(panel.height));
    seen = min(1.0, self.since * 0.9) * max(0.0, 1.0 - self.leaving * 1.4);
    panel.picture(
        "ui/plain", -0.1 * w, -0.1 * h, 1.2 * w, 1.2 * h, tone(0x04060cff, 0.55 * seen)
    );
    x = w / 2.0;
    beat = 1.0 + 0.05 * math.sin(self.since * 5.0);
    panel.picture(
        "ui/flame",
        x - 20.0 * s,
        h * 0.17 + 50.0 * s * (1.0 - beat),
        40.0 * s,
        50.0 * s * beat,
        tone(0xffffffff, seen),
    );
    panel.text("Wick", x, h * 0.25, 128.0 * s, tone(0xfff3dcff, seen), "center");
    line = 210.0 * s * min(1.0, self.since * 0.7);
    y = h * 0.25 + 146.0 * s;
    panel.canvas.line(x - line, y, x + line, y, 1.8 * s, tone(0xffc878ff, seen * 0.9));
    panel.text(
        "a small light, going down into the dark",
        x,
        y + 14.0 * s,
        25.0 * s,
        tone(0xd8d0c4ff, seen),
        "center",
    );
    for (k, said) in enumerate(self.offered()) {
        lit = k == self.chosen;
        top = h * 0.66 + 46.0 * s * k;
        (wide, _) = panel.measure(said, 30.0 * s);
        panel.text(
            said,
            x,
            top,
            30.0 * s,
            tone(0xfff0d0ff, seen * (1.0 if lit else 0.45)),
            "center",
        );
        if lit {
            for way in [-1.0, 1.0] {
                panel.picture(
                    "ui/flame",
                    x + way * (wide / 2.0 + 26.0 * s) - 8.0 * s,
                    top + 5.0 * s,
                    16.0 * s,
                    21.0 * s,
                    tone(0xffffffff, seen),
                );
            }
        }
    }
    panel.text(
        "A D  walk      Space  leap      J  strike      E  rest      M  map",
        x,
        h * 0.92,
        18.0 * s,
        tone(0xc8c0b4ff, seen * 0.75),
        "center",
    );
}

impl Chart.begin(stage: Stage) {
    self.lines = [];
    self.rests = {actor.id: actor.at[:2] for actor in stage.having("Perch")};
    for actor in stage.having("Bank") {
        part = actor.parts["Bank"];
        if not isinstance(part, Bank)
            or abs(actor.at[2]) > 0.6
            or "Body" not in actor.parts
        {
            continue;
        }
        ring = outlined(part.points, part.closed, part.smooth);
        step = max(1, len(ring) // 48);
        spots = [(actor.at[0] + x, actor.at[1] + y) for (x, y) in ring[::step]];
        area = sum([
            ax * by_ - bx * ay
            for ((ax, ay), (bx, by_)) in zip(spots, spots[1:] + spots[:1])
        ]);
        self.lines.append(
            (spots if area > 0.0 else spots[::-1])
                + (spots if area > 0.0 else spots[::-1])[:1],
        );
    }
}

impl Chart.tread(x: float, y: float) {
    self.feet = (x, y);
    for dx in [-1.0, 0.0, 1.0] {
        for dy in [-1.0, 0.0, 1.0] {
            self.tale.trod.add(cell_of(x + dx * CELL[0], y + dy * CELL[1]));
        }
    }
}

impl Chart.tick(stage: Stage, pad: Pad) {
    if pad.pressed("map") or self.shown and pad.pressed("jump") {
        self.shown = not self.shown;
        self.middle = self.feet;
        stage.sound("sfx/step2", volume=0.5);
    }
    self.ease += ((1.0 if self.shown else 0.0) - self.ease) * 0.2;
    if self.shown {
        (x, y) = self.middle;
        self.middle = (x + pad.move_x * 0.9, y + pad.move_y * 0.9);
    }
}

impl Chart.draw(panel: Panel) {
    if self.ease < 0.02 {
        return;
    }
    s = panel.height / 720.0;
    (w, h, a) = (float(panel.width), float(panel.height), self.ease);
    panel.picture(
        "ui/plain", -0.1 * w, -0.1 * h, 1.2 * w, 1.2 * h, tone(0x070611ff, 0.985 * a)
    );
    unit = 11.0 * s * (0.9 + 0.1 * a);
    (mx, my) = self.middle;
    (cx, cy) = (w / 2.0, h / 2.0 + 14.0 * s);
    trod = self.tale.trod;
    for line in self.lines {
        for k in range(len(line) - 1) {
            ((ax, ay), (bx, by_)) = (line[k], line[k + 1]);
            if cell_of((ax + bx) / 2.0, (ay + by_) / 2.0) not in trod {
                continue;
            }
            (x1, y1) = (cx + (ax - mx) * unit, cy - (ay - my) * unit);
            (x2, y2) = (cx + (bx - mx) * unit, cy - (by_ - my) * unit);
            if max(x1, x2) < 0.0
                or min(x1, x2) > w
                or max(y1, y2) < 0.0
                or min(y1, y2) > h
            {
                continue;
            }
            ink = ink_of(ax, ay);
            long = max(0.001, math.hypot(x2 - x1, y2 - y1));
            (nx, ny) = ((y2 - y1) / long, -(x2 - x1) / long);
            deep = 5.5 * s;
            panel.canvas.line(
                x1 + nx * deep,
                y1 + ny * deep,
                x2 + nx * deep,
                y2 + ny * deep,
                11.0 * s,
                tone(ink, 0.17 * a),
            );
            panel.canvas.line(x1, y1, x2, y2, 2.4 * s, tone(ink, 0.95 * a));
        }
    }
    for (id, (x, y)) in self.rests.items() {
        if cell_of(x, y + 0.5) in trod {
            size = (34.0 if id == self.tale.home else 26.0) * s;
            (px, py) = (cx + (x - mx) * unit, cy - (y - my) * unit);
            panel.canvas.circle(
                px, py - size * 0.3, size * 0.7, tone(0xffc878ff, 0.12 * a)
            );
            panel.picture(
                "props/perch",
                px - size * 0.5,
                py - size * 0.66,
                size,
                size * 0.7,
                tone(0xffffffff, a),
            );
        }
    }
    beat = 1.0 + 0.12 * math.sin(self.tale.clock * 6.0);
    (px, py) = (cx + (self.feet[0] - mx) * unit, cy - (self.feet[1] - my) * unit);
    for (far, share) in [(26.0, 0.10), (19.0, 0.14), (12.0, 0.2)] {
        panel.canvas.circle(
            px, py - 8.0 * s, far * s * beat, tone(0xffb458ff, share * a)
        );
    }
    panel.picture(
        "ui/flame",
        px - 13.0 * s,
        py - 26.0 * s * beat,
        26.0 * s,
        33.0 * s * beat,
        tone(0xffffffff, a),
    );
    panel.text(
        "The way so far", w / 2.0, 34.0 * s, 38.0 * s, tone(0xfff3dcff, a), "center"
    );
    found = len(self.tale.taken);
    panel.text(
        f"{found} of {self.tale.gifts} lights found",
        w / 2.0,
        80.0 * s,
        21.0 * s,
        tone(0xd8d0c4ff, a * 0.9),
        "center",
    );
    panel.text(
        "Look about  W A S D      Put away  M",
        w / 2.0,
        h - 48.0 * s,
        18.0 * s,
        tone(0xc8c0b4ff, a * 0.8),
        "center",
    );
}
