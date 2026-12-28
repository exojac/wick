impl Boss.begin(stage: Stage, id: str, left: float, right: float, gates: str) {
    (x, y, _) = stage.now[id].at;
    (self.id, self.left, self.right, self.gates) = (id, x + left, x + right, gates);
    (self.at, self.ground) = ((x, y), y);
    (self.health, self.woken) = (LIFE, 0.0);
    (self.awake, self.mood, self.fallen, self.gone) = (False, "still", 0.0, 0.0);
    if self.tale.won {
        stage.hide(id);
    }
}

impl Boss.angry -> bool {
    return self.health * 2 <= LIFE;
}

impl Boss.gloom -> float {
    if not self.awake or self.fallen > 0.0 {
        return 0.0;
    }
    return 1.0 if self.angry() else 0.6;
}

impl Boss._choose(stage: Stage) {
    (hx, _, _) = self.hero.middle();
    (x, _) = self.at;
    self.way = 1.0 if hx > x else -1.0;
    self.count += 1;
    doll = stage.perform(self.id);
    far = abs(hx - x);
    pick = self.count % 5;
    if pick == 0 or (far > 9.0 and pick != 3) {
        (self.mood, self.spell) = ("fade", 0.42);
        stage.sound("sfx/snuff", volume=0.6);
    } elif pick == 3 {
        (self.mood, self.spell) = ("call", 1.3);
        doll.cue("call");
        stage.sound("sfx/toll", volume=0.7);
    } elif far < 4.2 and pick != 2 {
        (self.mood, self.spell) = ("draw", 0.55 if not self.angry() else 0.55);
        doll.cue("draw");
    } else {
        (self.mood, self.spell) = ("lift", 0.62);
        doll.cue("lift");
    }
}

impl Boss._wave(stage: Stage, x: float) {
    for way in [-1.0, 1.0] {
        self.foes.shoot(
            stage,
            (x + way * 0.6, self.ground),
            (way * (8.6 if self.angry() else 7.0), 0.0),
            size=0.34,
            clings=True,
            life=2.4,
        );
    }
    for name in ["fx/slam", "fx/heave", "fx/turf"] {
        stage.puff(stage.effect(name), (x, self.ground + 0.1, -0.1));
    }
    stage.picture(
        "shock",
        {
            "Sprite": Sprite(
                sheet=SheetRef("fx/shock"),
                clip="burst",
                lit=0.0,
                haze=0.0,
                shine=1.4,
                order=2,
            ),
            "Animator": Animator(clip="burst"),
        },
        (x, self.ground - 0.1, -0.04),
    );
    stage.ripple((x, self.ground + 0.3, 0.0), 5.0, 0.11, 0.4);
    stage.sound("sfx/slam", volume=0.95);
    self.tale.shake = 0.7;
    stage.rumble(1.0, 0.4, 0.28);
}

impl Boss._wound(stage: Stage) {
    hero = self.hero;
    if self.id in hero.hit or self.fallen > 0.0 or self.mood == "fade" {
        return;
    }
    self.health -= 1;
    self.flash = 0.12;
    self.hits += 1;
    (hx, hy, _) = hero.middle();
    (x, _) = self.at;
    stage.puff(
        stage.effect("fx/blow"),
        ((hx + x) / 2.0, hy + (1.0 if hero.side == "up" else 0.2), -0.1),
        (0.0, 0.0, -90.0 * hero.way),
    );
    stage.sound(f"sfx/hit{1 + self.hits % 2}", volume=0.95);
    if self.hits % 3 == 0 {
        self.tale.wax = min(MOST_WAX, self.tale.wax + 1);
    }
    hero.landed(stage, self.id, self.health <= 0);
    if self.health == LIFE // 2 {
        stage.sound("sfx/toll");
        stage.perform(self.id).cue("stagger");
        (self.mood, self.spell) = ("rest", 1.1);
        self.tale.shake = 0.9;
        stage.ripple((x, self.ground + 3.0, 0.0), 9.0, 0.34, 0.9);
    }
    if self.health <= 0 {
        self.fallen = 0.001;
        self.falls = [];
        stage.halt(0.5);
        stage.perform(self.id).cue("fall");
        stage.sound("sfx/toll");
        stage.music("", fade=1.0);
        for id in list(self.foes.shots) {
            self.foes.shots[id].left = 0.0;
        }
    }
}

impl Boss.tick(stage: Stage) {
    if self.id == "" or self.tale.won {
        return;
    }
    hero = self.hero;
    (hx, hy, _) = hero.middle();
    self.flash = max(0.0, self.flash - STEP);
    if not self.awake {
        if self.left + 1.5 < hx < self.right - 1.5 and abs(hy - self.ground) < 6.0 {
            self.awake = True;
            (self.mood, self.spell) = ("rest", 2.0);
            self.tale.shown = 99.0;
            stage.music("music/boss", 0.6, 0.6);
            stage.sound("sfx/toll");
            stage.sound("sfx/gate", volume=0.8);
            self.tale.shake = 0.8;
        }
        self._pose(stage);
        return;
    }
    self.woken += STEP;
    (x, y) = self.at;
    if self.fallen > 0.0 {
        self.fallen += STEP;
        beat = int(self.fallen * 6.0);
        if self.fallen < 2.6 and beat != int((self.fallen - STEP) * 6.0) {
            self.tale.shake = 0.4;
            blast = (
                x + math.sin(beat * 2.4) * 1.6,
                self.ground + 1.5 + beat % 5 * 0.8,
                -0.1,
            );
            stage.puff(stage.effect("fx/burst"), blast);
            stage.sound("sfx/burst", volume=0.5, pitch=0.8 + beat % 4 * 0.12);
            stage.ripple(blast, 2.6, 0.136, 0.4);
        }
        if self.fallen >= 3.4 {
            self.tale.won = True;
            self.foes.strew(stage, (x, self.ground + 1.5), 14);
            stage.puff(stage.effect("fx/dawn"), (x, self.ground + 2.0, -0.1));
            stage.ripple((x, self.ground + 2.0, 0.0), 14.0, 0.544, 1.4);
            stage.sound("sfx/won");
            stage.hide(self.id);
            self.tale.keep(stage);
            return;
        }
        self._pose(stage);
        return;
    }
    self.spell -= STEP;
    pace = 1.0;
    if self.mood == "rest" {
        self.way = 1.0 if hx > x else -1.0;
        want = hx - self.way * 3.4;
        step = max(-1.6, min(1.6, want - x)) * STEP;
        self.at = (max(self.left + 2.0, min(self.right - 2.0, x + step)), y);
        if self.spell <= 0.0 {
            self._choose(stage);
        }
    } elif self.mood == "lift" and self.spell <= 0.0 {
        (self.mood, self.spell) = ("slam", 0.75);
        stage.sound("sfx/whoosh", volume=0.8, pitch=0.7);
    } elif self.mood == "slam" {
        if stage.happened(self.id, "land") {
            self._wave(stage, x + self.way * 4.7);
        }
        if self.spell <= 0.0 {
            (self.mood, self.spell) = ("rest", 0.5 if self.angry() else 0.95);
        }
    } elif self.mood == "draw" and self.spell <= 0.0 {
        (self.mood, self.spell) = ("sweep", 0.6);
        stage.sound("sfx/whoosh", volume=0.9);
    } elif self.mood == "sweep" {
        if self.spell > 0.42 {
            self.at = (
                max(self.left + 2.0, min(self.right - 2.0, x + self.way * 9.0 * STEP)),
                y,
            );
        }
        if self.spell <= 0.0 {
            (self.mood, self.spell) = ("rest", 0.45 if self.angry() else 0.9);
        }
    } elif self.mood == "call" {
        if stage.happened(self.id, "call") {
            count = 7 if self.angry() else 5;
            for k in range(count) {
                share = (k + 0.5) / count;
                spot = self.left + 1.0 + (self.right - self.left - 2.0) * share;
                self.falls.append((
                    spot + math.sin(self.count + k * 2.1) * 0.8,
                    0.9 + k % 3 * 0.32,
                ));
            }
            self.falls.append((hx, 0.95));
            self.tale.shake = 0.4;
        }
        if self.spell <= 0.0 {
            (self.mood, self.spell) = ("rest", 1.2);
        }
    } elif self.mood == "fade" {
        self.gone = min(1.0, 1.0 - self.spell / 0.42);
        if self.spell <= 0.0 {
            side = -1.0 if hx > (self.left + self.right) / 2.0 else 1.0;
            spot = hx + side * 4.4;
            self.at = (max(self.left + 2.2, min(self.right - 2.2, spot)), y);
            self.way = 1.0 if hx > self.at[0] else -1.0;
            (self.mood, self.spell) = ("form", 0.42);
            stage.puff(stage.effect("fx/soot"), (self.at[0], self.ground + 2.0, -0.1));
        }
    } elif self.mood == "form" {
        self.gone = max(0.0, self.spell / 0.42);
        if self.spell <= 0.0 {
            self.gone = 0.0;
            (self.mood, self.spell) = ("draw", 0.55);
            stage.perform(self.id).cue("draw");
        }
    }
    left: list[tuple[float, float]] = [];
    for (spot, until_) in self.falls {
        until_ -= STEP;
        stage.puff(stage.effect("fx/omen"), (spot, self.ground + 0.05, -0.1));
        if until_ <= 0.0 {
            self.foes.shoot(
                stage, (spot, self.ground + 8.5), (0.0, -9.0), 14.0, 0.34, life=2.0
            );
        } else {
            left.append((spot, until_));
        }
    }
    self.falls = left;
    if hero.striking > 0.0 and self.mood not in ["fade", "form"] {
        if any([one.id == self.id for one in stage.struck("hero", "blade", "Tyrant")]) {
            self._wound(stage);
        }
    }
    if self.mood not in ["fade", "form"] and self.fallen <= 0.0 {
        for name in ["blade", "body"] {
            for box in stage.boxes(self.id, name) {
                if meets(hero.bounds(), box) {
                    hero.harmed(stage, self.at[0]);
                }
            }
        }
    }
    self._pose(stage);
}

impl Boss._pose(stage: Stage) {
    (x, y) = self.at;
    if self.gone >= 0.98 {
        stage.hide(self.id);
    } else {
        stage.place(
            self.id, (x, y, 0.12), (0.0 if self.way > 0.0 else 180.0, 0.0, 0.0)
        );
    }
    burn = max(self.gone, max(0.0, self.fallen - 1.6) / 1.8);
    if burn > 0.0 {
        stage.dye(
            self.id,
            Dye(
                look=stage.painter.look("burnt"), values=(min(1.0, burn), 0.0, 0.0, 0.0)
            ),
        );
    } elif self.flash > 0.0 {
        stage.dye(self.id, Dye(wash=(1.0, 0.95, 0.9), washed=self.flash * 6.0));
    } else {
        stage.dye(self.id, Dye(shine=0.8) if self.angry() else None);
    }
    power = 0.0
        if not self.awake
        else (26.0 if self.angry() else 14.0) * (1.0 - self.gone);
    stage.light(
        "gloom", Lamp(x, y + 4.6, -1.2, 11.0, 0.72 * power, 0.32 * power, 1.0 * power)
    );
}
