impl Hero.begin(stage: Stage, at: tuple[float, float, float]) {
    run = stage.runner("hero", radius=0.26, height=1.15);
    (run.lane, run.nudge) = (0.0, 0.3);
    (run.speed, run.grip, run.drift) = (6.7, 95.0, 62.0);
    (run.jump, run.gravity, run.fall, run.cut) = (3.0, 43.0, 1.22, 2.6);
    (run.limit, run.late, run.early) = (19.0, 0.1, 0.13);
    run.place(at);
    self.run = run;
    self.firm = at;
}

impl Hero.body -> Runner {
    run = self.run;
    if run is None {
        raise ValueError("Wick is not in the world yet");
    }
    return run;
}

impl Hero.middle -> tuple[float, float, float] {
    (x, y, _) = self.body().at;
    return (x, y + 0.6, 0.0);
}

impl Hero.bounds -> tuple[float, float, float, float] {
    (x, y, _) = self.body().at;
    return (x - 0.24, y + 0.06, x + 0.24, y + 1.12);
}

impl Hero._puff(
    stage: Stage, name: str, at: tuple[float, float, float], turn: float = 0.0
) {
    stage.puff(stage.effect(name), (at[0], at[1], -0.05), (0.0, 0.0, turn));
}

impl Hero.harmed(stage: Stage, from_x: float, sent: bool = False) -> bool {
    tale = self.tale;
    if self.safe > 0.0 or self.dead > 0.0 or self.still {
        return False;
    }
    run = self.body();
    tale.health -= 1;
    self.safe = 1.25;
    self.dazed = 0.26;
    self.dashing = 0.0;
    self.striking = 0.0;
    self.healing = 0.0;
    self.resting = "";
    away = 1.0 if run.at[0] >= from_x else -1.0;
    run.push((away * 7.5, 8.5, 0.0), 0.12);
    tale.shake = 0.62;
    stage.halt(0.14);
    stage.sound("sfx/hurt", volume=0.9);
    stage.rumble(0.9, 0.6, 0.3);
    stage.ripple(self.middle(), 3.4, 0.136, 0.5);
    self._puff(stage, "fx/hurt", self.middle());
    stage.perform("hero").cue("hurt");
    if tale.health <= 0 {
        self.dead = 0.001;
        stage.sound("sfx/death");
        self._puff(stage, "fx/snuffed", self.middle());
    } elif sent {
        self.falling = 0.55;
    }
    return True;
}

impl Hero.landed(stage: Stage, id: str, hard: bool = False) {
    run = self.body();
    self.hit.add(id);
    (hx, hy, _) = self.middle();
    (dx, dy) = {"up": (0.1, 1.5), "down": (0.0, -0.8)}.get(self.side, (1.35, 0.1));
    self._puff(stage, "fx/star", (hx + dx * self.way, hy + dy, 0.0));
    stage.halt(0.085 if hard else 0.055);
    self.tale.shake = max(self.tale.shake, 0.32 if hard else 0.24);
    stage.rumble(0.25, 0.55, 0.09);
    if self.side == "down" {
        (x, _, _) = run.velocity;
        run.push((x, 12.6, 0.0));
        self.spare = True;
        self.fresh = True;
    } elif self.side == "side" {
        run.push((-self.way * 3.4, max(run.velocity[1], 0.0), 0.0), 0.07);
    }
}

impl Hero.tick(stage: Stage, pad: Pad) {
    run = self.body();
    self.safe = max(0.0, self.safe - STEP);
    self.dazed = max(0.0, self.dazed - STEP);
    self.cooled = max(0.0, self.cooled - STEP);
    self.striking = max(0.0, self.striking - STEP);
    self.since += STEP;
    if self.dead > 0.0 {
        self.dead += STEP;
        run.velocity = (0.0, 0.0, 0.0);
    } elif self.falling > 0.0 {
        self.falling -= STEP;
        if self.falling <= 0.0 {
            run.place(self.firm);
            self.safe = 1.4;
        } else {
            run.velocity = (0.0, 0.0, 0.0);
        }
    } elif self.resting {
        run.run((0.0, 0.0), STEP);
        if abs(pad.move_x) > 0.4 or pad.pressed("jump") or pad.pressed("strike") {
            self.resting = "";
        }
    } elif self.still {
        run.run((0.0, 0.0), STEP);
    } else {
        deep = stage.wet((run.at[0], run.at[1] + 0.55, 0.0));
        was = self.swims;
        self.swims = deep > 0.0;
        self.under = deep > 0.5;
        if self.swims != was {
            stage.splash(run.at, 1.6 if self.swims else 0.9);
            stage.sound("sfx/splash", volume=0.55);
            self._puff(stage, "fx/splash", (run.at[0], run.at[1] + 0.5 + deep, 0.0));
        }
        if self.swims {
            self._swim(stage, pad);
        } else {
            self._move(stage, pad);
        }
        self._strike(stage, pad);
        self._heal(stage, pad);
    }
    if "cut" in stage.actors
        and (self.since > 0.2 or self.dead > 0.0 or self.falling > 0.0)
    {
        stage.erase("cut");
    }
    self._pose(stage);
    self._burn(stage);
}

impl Hero._swim(stage: Stage, pad: Pad) {
    run = self.body();
    if abs(pad.move_x) > 0.2 {
        self.way = 1.0 if pad.move_x > 0.0 else -1.0;
    }
    (self.spare, self.fresh) = (True, True);
    rise = pad.move_y;
    if pad.held("jump") {
        rise = 1.0;
    }
    pace = 5.4;
    if pad.pressed("dash") and self.cooled <= 0.0 and "draft" in self.tale.skills {
        self.cooled = 0.6;
        run.push((self.way * 13.0, rise * 5.0, 0.0), 0.16);
        stage.sound("sfx/dash", volume=0.4, muffle=0.7);
    }
    run.swim((pad.move_x, rise), STEP, pace, 0.7);
    if not self.under and rise > 0.4 {
        run.push((run.velocity[0], 11.4, 0.0));
        self.swims = False;
        stage.sound("sfx/leap", volume=0.5);
    }
}

impl Hero._move(stage: Stage, pad: Pad) {
    run = self.body();
    skills = self.tale.skills;
    move = pad.move_x if self.dazed <= 0.0 and self.healing <= 0.0 else 0.0;
    if abs(move) > 0.2 and self.dashing <= 0.0 and self.since > 0.16 {
        self.way = 1.0 if move > 0.0 else -1.0;
    }
    if self.dashing > 0.0 {
        self.dashing -= STEP;
        run.velocity = (self.way * 19.5, 0.0, 0.0);
        self._puff(stage, "fx/draft", self.middle());
        if self.dashing <= 0.0 {
            run.velocity = (self.way * 7.0, 0.0, 0.0);
        }
    }
    asked = pad.pressed("jump") and self.dazed <= 0.0 and self.healing <= 0.0;
    if asked and pad.move_y < -0.5 and run.grounded {
        floor = stage.who(run.floor);
        body: any = stage.actors[floor].parts.get("Body") if floor else None;
        if body is not None and bool(body.oneway) {
            run.drop();
            asked = False;
        }
    }
    wall = run.wall;
    was = run.velocity[1];
    self.clinging = "drip" in skills
        and wall is not None
        and run.velocity[1] < 1.0
        and not run.grounded
        and self.dashing <= 0.0;
    if self.clinging and wall is not None {
        self.way = -1.0 if wall[0] > 0.0 else 1.0;
        run.velocity = (run.velocity[0], max(run.velocity[1], -2.4), 0.0);
        (self.spare, self.fresh) = (True, True);
        if asked {
            run.leap(2.6);
            run.push((wall[0] * 8.6, run.velocity[1], 0.0), 0.12);
            self.way = 1.0 if wall[0] > 0.0 else -1.0;
            asked = False;
            stage.sound("sfx/leap", volume=0.6);
            self._puff(stage, "fx/dust", (run.at[0], run.at[1] + 0.4, 0.0));
            stage.perform("hero").cue("leap");
        }
    }
    if asked
        and not run.grounded
        and run.air > run.late
        and self.spare
        and "updraft" in skills
    {
        run.leap(2.5);
        self.spare = False;
        asked = False;
        stage.sound("sfx/wings", volume=0.7);
        self._puff(stage, "fx/updraft", run.at);
        stage.ripple(run.at, 1.6, 0.0612, 0.3);
        stage.perform("hero").cue("leap");
    }
    if pad.pressed("dash")
        and "draft" in skills
        and self.cooled <= 0.0
        and self.dazed <= 0.0
        and (self.fresh or run.grounded)
    {
        self.dashing = 0.17;
        self.cooled = 0.5;
        self.fresh = False;
        self.safe = max(self.safe, 0.18);
        self.healing = 0.0;
        if abs(pad.move_x) > 0.2 {
            self.way = 1.0 if pad.move_x > 0.0 else -1.0;
        }
        stage.sound("sfx/dash", volume=0.7);
        stage.perform("hero").cue("dash");
        stage.ripple(self.middle(), 1.8, 0.0544, 0.25);
        stage.rumble(0.0, 0.35, 0.1);
    }
    run.run((move, 0.0), STEP, asked, pad.held("jump"));
    if self.dashing > 0.0 {
        run.velocity = (run.velocity[0], 0.0, 0.0);
    }
    if run.leapt {
        stage.sound("sfx/leap", volume=0.6);
        stage.perform("hero").cue("leap");
        self._puff(stage, "fx/dust", run.at);
    }
    if run.landed {
        hard = was < -13.0;
        stage.sound("sfx/land", volume=0.8 if hard else 0.45);
        self._puff(stage, "fx/dust", run.at);
        if hard {
            self.tale.shake = max(self.tale.shake, 0.2);
        }
    }
    if run.grounded {
        (self.spare, self.fresh) = (True, True);
        self.firmed += STEP;
        id = stage.who(run.floor);
        if self.firmed > 0.35 and id and id not in stage.tracks {
            self.firm = run.at;
        }
    } else {
        self.firmed = 0.0;
    }
    look = 0.0;
    if run.grounded and abs(move) < 0.2 and abs(pad.move_y) > 0.6 {
        self.peek += STEP;
        if self.peek > 0.45 {
            look = 2.6 if pad.move_y > 0.0 else -2.8;
        }
    } else {
        self.peek = 0.0;
    }
    self.lean = look;
}

impl Hero._strike(stage: Stage, pad: Pad) {
    run = self.body();
    if pad.pressed("strike")
        and self.striking <= 0.04
        and self.dazed <= 0.0
        and self.dashing <= 0.0
    {
        self.healing = 0.0;
        self.side = "side";
        if pad.move_y > 0.5 {
            self.side = "up";
        } elif pad.move_y < -0.5 and not run.grounded {
            self.side = "down";
        }
        if self.clinging {
            self.way = -self.way;
            self.clinging = False;
        }
        self.turn = 1 - self.turn if self.since < 0.7 else 0;
        (self.striking, self.since) = (0.36, 0.0);
        self.hit.clear();
        clip = {
            "up": "strike_up",
            "down": "strike_down",
            "side": "strike_b" if self.turn else "strike_a",
        }[self.side];
        stage.perform("hero").cue(clip);
        stage.sound(
            f"sfx/swing{1 + int(self.tale.clock * 7.0) % 3}",
            volume=0.6,
            pitch=1.0 + 0.05 * self.turn,
        );
        stage.picture(
            "cut",
            {
                "Sprite": Sprite(
                    sheet=SheetRef("fx/arc"),
                    clip="cut",
                    lit=0.0,
                    haze=0.0,
                    add=0.35,
                    color=(1.0, 0.97, 0.88),
                    order=6,
                ),
                "Animator": Animator(clip="cut"),
            },
            (run.at[0], run.at[1] + 0.6, -0.02),
        );
    }
    if "cut" in stage.actors {
        if self.since <= 0.2 {
            (dx, dy, turn) = REACHES[self.side];
            flip = -1.0 if self.turn and self.side == "side" else 1.0;
            stage.place(
                "cut",
                (
                    run.at[0]
                        + dx * self.way
                        - 0.25 * self.way * float(int(self.side == "side")),
                    run.at[1] + dy,
                    -0.02,
                ),
                (
                    0.0 if self.way > 0.0 else 180.0,
                    180.0 if flip < 0.0 else 0.0,
                    turn if self.way > 0.0 or self.side == "side" else turn,
                ),
            );
        }
    }
}

impl Hero._heal(stage: Stage, pad: Pad) {
    run = self.body();
    tale = self.tale;
    able = run.grounded
        and tale.wax >= HEAL
        and tale.health < tale.most
        and self.striking <= 0.0
        and self.dazed <= 0.0;
    if pad.held("heal") and able {
        if self.healing <= 0.0 {
            stage.sound("sfx/charge", volume=0.5);
        }
        self.healing += STEP;
        self._puff(stage, "fx/gather", self.middle());
        if self.healing > 0.85 {
            self.healing = 0.0;
            tale.wax -= HEAL;
            tale.health += 1;
            stage.sound("sfx/heal", volume=0.8);
            stage.ripple(self.middle(), 3.0, 0.068, 0.5);
            stage.rumble(0.2, 0.4, 0.2);
            self._puff(stage, "fx/healed", self.middle());
        }
    } else {
        self.healing = 0.0;
    }
}

impl Hero._pose(stage: Stage) {
    run = self.body();
    doll = stage.perform("hero");
    doll.values["speed"] = run.pace() if self.dashing <= 0.0 else 0.0;
    doll.values["air"] = 0.0 if run.grounded or self.swims else 1.0;
    for (name, on) in [
        ("sit", self.resting != ""),
        ("heal", self.healing > 0.0),
        ("cling", self.clinging),
        ("swim", self.swims),
    ] {
        doll.values[name] = 1.0 if on else 0.0;
        if on
            and doll.act() not in [
                name,
                "strike_a",
                "strike_b",
                "strike_up",
                "strike_down",
            ]
        {
            doll.cue(name);
        }
    }
    if stage.happened("hero", "step") and run.grounded {
        stage.sound(f"sfx/step{1 + int(self.tale.clock * 9.0) % 3}", volume=0.3);
    }
    (x, y, _) = run.at;
    near = -0.06 if self.clinging else 0.0;
    stage.place("hero", (x, y, near), (0.0 if self.way > 0.0 else 180.0, 0.0, 0.0));
    hot = 0.6 if self.healing > 0.0 else 0.0;
    if self.dead > 0.0 or self.falling > 0.0 {
        gone = min(1.0, self.dead / 0.9) if self.dead > 0.0 else 1.0;
        stage.dye(
            "hero",
            Dye(
                alpha=1.0 if self.dead > 0.0 else 0.0,
                look=stage.painter.look("burnt"),
                values=(gone, 0.0, 0.0, 0.0),
            ),
        );
    } elif self.dazed > 0.16 {
        stage.dye("hero", Dye(tint=(1.7, 1.2, 1.1), wash=(1.0, 0.5, 0.3), washed=0.25));
    } elif self.safe > 0.0
        and self.dashing <= 0.0
        and self.tale.clock * 11.0 % 1.0 < 0.45
    {
        stage.dye("hero", Dye(tint=(0.42, 0.36, 0.5)));
    } elif hot > 0.0 {
        stage.dye("hero", Dye(shine=hot));
    } else {
        stage.dye("hero", None);
    }
}

impl Hero._burn(stage: Stage) {
    (x, y, _) = stage.joint("hero", "fire");
    t = self.tale.clock;
    beat = 1.0
        + 0.07 * math.sin(t * 11.0)
        + 0.05 * math.sin(t * 23.0 + 1.0)
        + 0.03 * math.sin(t * 41.0);
    life = max(0.0, self.tale.health / max(1, self.tale.most));
    size = (0.62 + 0.38 * life) * (0.45 if self.under else 1.0);
    if self.dead > 0.0 or self.falling > 0.0 {
        size = 0.0;
    }
    if self.healing > 0.0 {
        size += self.healing * 0.7;
    }
    (vx, vy, _) = self.body().velocity;
    lean = max(-46.0, min(46.0, vx * 4.2));
    if size <= 0.02 {
        stage.hide("hero-flame");
    } else {
        stage.place(
            "hero-flame",
            (x, y, 0.0),
            (0.0, 0.0, lean),
            (0.62 * size * beat, 0.66 * size * (1.0 - vy * 0.012), 1.0),
        );
    }
    lamp: any = stage.actors["hero-lamp"].parts["Light"];
    stage.place("hero-lamp", (x, y + 0.25, -0.9));
    stage.light(
        "hero-lamp",
        Lamp(
            x,
            y + 0.25,
            -0.9,
            lamp.reach,
            1.0 * lamp.power * size * beat,
            0.62 * lamp.power * size * beat,
            0.27 * lamp.power * size * beat,
        ),
    );
    stage.place("hero-halo", (x, y + 0.2, 0.3), size=(size * beat, size * beat, 1.0))
        if size > 0.02
        else stage.hide("hero-halo");
}
