impl Finds.begin(stage: Stage) {
    self.gates = {};
    self.shut = {};
    for actor in stage.having("Gate") {
        (x, y, _) = stage.now[actor.id].at;
        self.gates[actor.id] = (x, y);
        self.shut[actor.id] = 0.0 if actor.id in self.tale.opened else 1.0;
    }
    for actor in stage.having("Gift") {
        if actor.id in self.tale.taken {
            stage.hide(actor.id);
            stage.hide(actor.id + "-light");
            stage.hide(actor.id + "-halo");
        }
    }
}

impl Finds._jars(stage: Stage) {
    hero = self.hero;
    if hero.striking <= 0.0 {
        return;
    }
    cuts = stage.boxes("hero", "blade");
    if not cuts {
        return;
    }
    for actor in stage.having("Jar") {
        if actor.id in stage.hidden or actor.id in hero.hit {
            continue;
        }
        (x, y, _) = stage.now[actor.id].at;
        if any([meets(cut, (x - 0.35, y, x + 0.35, y + 0.9)) for cut in cuts]) {
            stage.hide(actor.id);
            hero.hit.add(actor.id);
            stage.puff(stage.effect("fx/shards"), (x, y + 0.4, -0.1));
            stage.puff(stage.effect("fx/dust"), (x, y + 0.2, -0.1));
            stage.sound("sfx/jar", (x, y, 0.0), 0.8, 6.0);
            self.tale.shake = max(self.tale.shake, 0.14);
            self.foes.strew(stage, (x, y + 0.5), int(actor.parts["Jar"].embers));
        }
    }
}

impl Finds._gates(stage: Stage) {
    for (id, (x, y)) in self.gates.items() {
        part: any = stage.actors[id].parts["Gate"];
        opens = str(part.opens);
        want = 1.0;
        if opens in ["draft", "drip", "updraft"] {
            want = 0.0 if opens in self.tale.skills else 1.0;
        } elif opens == "arena" {
            want = 1.0 if self.locked else 0.0;
        } elif opens == "won" {
            want = 0.0 if self.tale.won else 1.0;
        } elif opens {
            want = 1.0 if self.foes.alive(opens) else 0.0;
        }
        if id in self.tale.opened and opens != "arena" {
            want = 0.0;
        }
        now = self.shut[id];
        if want != now {
            if now in [0.0, 1.0] {
                stage.sound("sfx/gate", (x, y, 0.0), 0.8, 9.0);
                self.tale.shake = max(self.tale.shake, 0.2);
            }
            now = max(want, now - STEP * 1.1)
                if want < now
                else min(want, now + STEP * 4.0);
            self.shut[id] = now;
            if now == 0.0 and opens not in ["arena"] {
                self.tale.opened.add(id);
            }
        }
        stage.place(
            id, (x, y + (1.0 - now) * float(part.tall) * 0.98, stage.now[id].at[2])
        );
    }
}

impl Finds._rest(stage: Stage, pad: Pad) {
    hero = self.hero;
    (hx, hy, _) = hero.middle();
    self.ask = False;
    for actor in stage.having("Perch") {
        (x, y, _) = stage.now[actor.id].at;
        if abs(x - hx) > 1.1 or abs(y + 0.6 - hy) > 1.0 or not hero.body().grounded {
            continue;
        }
        self.ask = hero.resting == "";
        if pad.pressed("use") and hero.resting == "" {
            hero.resting = actor.id;
            hero.body().place((x, hero.body().at[1], 0.0));
            tale = self.tale;
            (tale.health, tale.home) = (tale.most, actor.id);
            tale.keep(stage);
            tale.say("Your light is kept here.");
            stage.sound("sfx/rest", volume=0.8);
            stage.puff(stage.effect("fx/healed"), (x, y + 0.7, -0.1));
            stage.ripple((x, y + 0.6, 0.0), 4.0, 0.068, 0.7);
        }
    }
}

impl Finds._gifts(stage: Stage) {
    self.gifted = max(0.0, self.gifted - STEP);
    self.hero.still = self.gifted > 0.0;
    (hx, hy, _) = self.hero.middle();
    for actor in stage.having("Gift") {
        if actor.id in self.tale.taken {
            continue;
        }
        (x, y, z) = actor.at;
        bob = y + 0.12 * math.sin(self.tale.clock * 2.0);
        stage.place(actor.id, (x, bob, z), (0.0, 0.0, self.tale.clock * 24.0));
        if math.hypot(x - hx, y - hy) < 1.15 {
            part: any = actor.parts["Gift"];
            tale = self.tale;
            tale.taken.add(actor.id);
            if part.skill {
                tale.skills.add(str(part.skill));
            } else {
                tale.most += 1;
            }
            tale.health = tale.most;
            tale.announce(str(part.title), str(part.words));
            tale.keep(stage);
            self.gifted = 1.6;
            stage.hide(actor.id);
            stage.hide(actor.id + "-light");
            stage.hide(actor.id + "-halo");
            stage.sound("sfx/gift");
            stage.halt(0.2);
            stage.puff(stage.effect("fx/dawn"), (x, y, -0.1));
            stage.ripple((x, y, 0.0), 8.0, 0.272, 1.0);
            stage.rumble(0.3, 0.7, 0.5);
        }
    }
}

impl Finds._thorns(stage: Stage) {
    hero = self.hero;
    if hero.falling > 0.0 or hero.dead > 0.0 {
        return;
    }
    mine = hero.bounds();
    cuts = stage.boxes("hero", "blade")
        if hero.striking > 0.0 and hero.side == "down"
        else [];
    for actor in stage.having("Thorn") {
        part: any = actor.parts["Thorn"];
        (x, y, _) = stage.now[actor.id].at;
        box = (x - part.wide / 2.0, y, x + part.wide / 2.0, y + part.tall * 0.7);
        if actor.id not in hero.hit and any([meets(cut, box) for cut in cuts]) {
            hero.landed(stage, actor.id);
            stage.sound("sfx/clang", volume=0.45);
            stage.puff(stage.effect("fx/clang"), (mine[0] + 0.24, box[3], -0.1));
        } elif meets(mine, box) {
            if hero.safe > 0.0 {
                hero.safe = 0.0;
            }
            hero.harmed(stage, x, True);
        }
    }
}

impl Finds.tick(stage: Stage, pad: Pad) {
    self._jars(stage);
    self._gates(stage);
    self._rest(stage, pad);
    self._gifts(stage);
    self._thorns(stage);
    (hx, hy, _) = self.hero.middle();
    self.near = "";
    for actor in stage.having("Sign") {
        part: any = actor.parts["Sign"];
        (x, y, _) = stage.now[actor.id].at;
        if math.hypot(x - hx, y - hy) < part.reach {
            self.near = str(part.words);
        }
    }
}
