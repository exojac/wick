impl Wick.begin(stage: Stage) {
    self.tale = Tale();
    self.tale.read(stage.saved);
    self.tale.gifts = len(stage.having("Gift"));
    (self.begun, self.ending, self.hushed) = (0.0, 0.0, 0.0);
    self.opening = Opening(self.tale);
    self.chart = Chart(self.tale);
    self.chart.begin(stage);
    self._start(stage);
    self.camera.rise = 3.1;
    self.camera.rooms = [];
    for actor in stage.having("Frame") {
        part: any = actor.parts["Frame"];
        (x, y, _) = actor.at;
        self.camera.rooms.append(
            Room(
                x - part.wide / 2.0,
                y - part.tall / 2.0,
                x + part.wide / 2.0,
                y + part.tall / 2.0,
                part.away,
            ),
        );
    }
    self.behind = {};
    for actor in stage.having("Back") {
        land = str(actor.parts["Back"].land);
        if land not in self.behind {
            self.behind[land] = [];
        }
        self.behind[land].append(actor.id);
    }
    self.shares = {};
    hero = self.hero;
    if hero is not None {
        self.camera.room = None;
        self.camera.place(hero.body().at);
        self._where(stage);
        self.shares = {self.land: 1.0};
        self._seasons(stage);
    }
}

impl Wick._start(stage: Stage) {
    tale = self.tale;
    hero = Hero(tale);
    spot = stage.now["hero"].at;
    if tale.home and tale.home in stage.now {
        (x, y, _) = stage.now[tale.home].at;
        spot = (x, y + 0.1, 0.0);
    }
    hero.begin(stage, spot);
    foes = Foes(tale, hero);
    for actor in stage.having("Foe") {
        part: any = actor.parts["Foe"];
        foes.arrive(stage, actor.id, str(part.kind), float(part.roam));
    }
    boss = Boss(tale, hero, foes);
    for actor in stage.having("Tyrant") {
        part: any = actor.parts["Tyrant"];
        boss.begin(stage, actor.id, part.left, part.right, str(part.gates));
    }
    finds = Finds(tale, hero, foes);
    finds.begin(stage);
    (self.hero, self.foes, self.boss, self.finds) = (hero, foes, boss, finds);
    self.screen = Screen(tale, tale.health);
    self.life = Life(hero);
    self.life.begin(stage);
    if tale.home {
        hero.resting = tale.home;
    }
    (tale.dark, tale.going) = (1.0, -0.8);
}

impl Wick._again(stage: Stage) {
    foes = self.foes;
    if foes is not None {
        for id in list(foes.shots) + list(foes.coins) {
            stage.erase(id);
        }
        for id in list(foes.held) {
            foes.leave(id);
        }
    }
    hero = self.hero;
    if hero is not None {
        hero.body().close();
    }
    for part in ["Foe", "Jar", "Tyrant"] {
        for actor in stage.having(part) {
            stage.place(actor.id, actor.at, actor.turn, actor.size);
            stage.dye(actor.id, None);
        }
    }
    self.tale.health = self.tale.most;
    self.tale.wax = 0;
    self.tale.embers = self.tale.embers * 2 // 3;
    self._start(stage);
    again = self.hero;
    if again is not None {
        self.camera.gaze = None;
        self.camera.place(again.body().at);
    }
}

impl Wick.settle(stage: Stage, at: tuple[float, float, float]) {
    hero = self.hero;
    if hero is not None {
        hero.resting = "";
        hero.body().place(at);
        hero.firm = at;
        self.camera.place(at);
        self._where(stage);
        self.shares = {self.land: 1.0};
        self.tale.shown = 99.0;
        self._seasons(stage);
    }
}

impl Wick._where(stage: Stage) {
    hero = self.hero;
    if hero is None {
        return;
    }
    (x, y, _) = hero.body().at;
    for actor in stage.having("Land") {
        part: any = actor.parts["Land"];
        (lx, ly, _) = actor.at;
        if abs(x - lx) <= part.wide / 2.0 and abs(y - ly) <= part.tall / 2.0 {
            name = str(part.name);
            if name != self.land or self.begun < 0.05 {
                self.land = name;
                place = PLACES[name];
                if name not in self.tale.seen or self.begun < 0.05 {
                    self.tale.announce(place.title, place.under);
                    self.tale.seen.add(name);
                }
                stage.music(place.music, 0.42, 2.5);
            }
            return;
        }
    }
}

impl Wick._seasons(stage: Stage) {
    total = 0.0;
    light: Mood | None = None;
    view: Look | None = None;
    for (name, share) in list(self.shares.items()) {
        aim = 1.0 if name == self.land else 0.0;
        share += max(-0.9 * STEP, min(0.9 * STEP, aim - share));
        if share <= 0.0 and aim == 0.0 {
            del self.shares[name];
            for id in self.behind.get(name, []) {
                stage.hide(id);
            }
            continue;
        }
        self.shares[name] = share;
        total += share;
        place = PLACES[name];
        (light, view) = (
            place.mood if light is None else light.mixed(place.mood, share / total),
            place.look if view is None else view.mixed(place.look, share / total),
        );
    }
    if self.land not in self.shares {
        self.shares[self.land] = 0.0;
    }
    if light is not None and view is not None {
        (self.light, self.view) = (light, view);
    }
    for (name, ids) in self.behind.items() {
        share = self.shares.get(name, 0.0);
        for id in ids {
            if share <= 0.0 {
                if id not in stage.hidden {
                    stage.hide(id);
                }
                continue;
            }
            if id in stage.hidden {
                stage.show(id);
            }
            held = stage.dyes.get(id);
            if share >= 1.0 {
                if held is not None {
                    stage.dye(id, None);
                }
            } elif held is None or abs(held.alpha - share) > 0.004 {
                stage.dye(id, Dye(alpha=share));
            }
        }
    }
}

impl Wick.tick(stage: Stage, pad: Pad) {
    (hero, foes, boss, finds) = (self.hero, self.foes, self.boss, self.finds);
    if hero is None or foes is None or boss is None or finds is None {
        return;
    }
    if self.opening is not None {
        self._opens(stage, pad);
        return;
    }
    tale = self.tale;
    chart = self.chart;
    if chart is not None {
        (x, y, _) = hero.body().at;
        chart.tread(x, y);
        chart.tick(stage, pad);
        if chart.shown {
            tale.clock += STEP;
            return;
        }
    }
    self.begun += STEP;
    tale.tick();
    hero.tick(stage, pad);
    finds.locked = boss.awake and not tale.won;
    finds.tick(stage, pad);
    foes.tick(stage);
    boss.tick(stage);
    self._lit(stage);
    if self.life is not None {
        self.life.tick(stage);
    }
    self.near = finds.near;
    self._where(stage);
    self._seasons(stage);
    run = hero.body();
    camera = self.camera;
    if tale.shake > 0.0 {
        camera.shake(tale.shake);
    }
    camera.peek = hero.lean;
    camera.gaze = None;
    if boss.awake and not tale.won {
        (hx, hy, _) = hero.middle();
        camera.gaze = (hx * 0.6 + boss.at[0] * 0.4, boss.ground + 3.6);
    }
    camera.follow(run.at, run.velocity, hero.way, run.grounded, STEP);
    under = 0.75 if hero.under else 0.0;
    self.hushed = max(self.hushed - 1.6 * STEP, 0.8 if hero.dazed > 0.2 else 0.0);
    stage.muffle(max(under, self.hushed));
    if hero.dead > 0.0 {
        if hero.dead > 1.3 {
            tale.going = 1.6;
        }
        if hero.dead > 2.3 {
            self._again(stage);
        }
    } elif hero.falling > 0.0 {
        tale.going = 4.0;
    } elif tale.dark > 0.0 {
        tale.going = -1.5;
    } else {
        tale.going = 0.0;
    }
    if tale.won and self.land == "dawn" {
        self.ending += STEP;
        if self.ending > 3.0 and "end" not in tale.seen {
            tale.seen.add("end");
            tale.announce("The light is kept", "thank you for carrying it");
            tale.keep(stage);
        }
    }
}

impl Wick.eye -> Perspective {
    return self.camera.eye();
}

impl Wick.sun -> Sun {
    return Sun(power=0.0, haze=0.0, sky=0.0, fill=0.0);
}

impl Wick.look -> Look {
    return self.view;
}

impl Wick.mood(scene: Mood) -> Mood {
    boss = self.boss;
    if boss is None {
        return self.light;
    }
    dim = boss.gloom() * 0.42;
    (r, g, b) = self.light.light;
    held = Mood(
        (r * (1.0 - dim), g * (1.0 - dim), b * (1.0 - dim)),
        self.light.beam,
        self.light.slant,
        self.light.behind,
        self.light.haze,
        self.light.thick,
        self.light.start,
        self.light.wind,
    );
    return held;
}

impl Wick.treads -> list[tuple[float, float, float, float]] {
    hero = self.hero;
    if hero is None {
        return [];
    }
    (x, y, _) = hero.body().at;
    out = [(x, y, 0.0, 0.55)];
    foes = self.foes;
    if foes is not None {
        near_by = sorted([
            (abs(one.at[0] - x), one.id)
            for one in foes.held.values()
            if one.dead <= 0.0 and one.run is not None
        ]);
        for (_, id) in near_by[:3] {
            (fx, fy) = foes.held[id].at;
            out.append((fx, fy, 0.0, 0.6));
        }
    }
    return out;
}

impl Wick.goal -> str {
    if self.tale.won {
        return "The light is kept. Walk into the morning.";
    }
    return "Find the Snuffer, and take the light back.";
}

impl Wick.hud(panel: Panel) {
    (screen, finds, boss) = (self.screen, self.finds, self.boss);
    if screen is None or finds is None or boss is None {
        return;
    }
    if self.opening is not None {
        self.opening.draw(panel);
        return;
    }
    left = boss.health / LIFE if boss.awake and not self.tale.won else 0.0;
    if self.chart is None or not self.chart.shown {
        screen.draw(panel, self.near, finds.ask, max(0.0, left), self.begun);
    }
    if self.chart is not None {
        self.chart.draw(panel);
    }
}

impl Wick._opens(stage: Stage, pad: Pad) {
    (opening, hero, tale) = (self.opening, self.hero, self.tale);
    if opening is None or hero is None {
        return;
    }
    tale.clock += STEP;
    tale.dark = max(0.0, tale.dark - 0.9 * STEP);
    opening.tick(stage, pad);
    run = hero.body();
    run.run((0.0, 0.0), STEP);
    hero._pose(stage);
    hero._burn(stage);
    if self.life is not None {
        self.life.tick(stage);
    }
    self._seasons(stage);
    (x, y, _) = run.at;
    drift = max(0.0, 1.0 - opening.leaving * 1.2);
    self.camera.gaze = (
        x + (3.6 + 0.5 * math.sin(tale.clock * 0.16)) * drift,
        y + (2.2 + 0.5 * math.sin(tale.clock * 0.23)) * drift + 1.1,
    );
    self.camera.follow(run.at, (0.0, 0.0, 0.0), 1.0, True, STEP);
    if not opening.over {
        return;
    }
    self.opening = None;
    if opening.anew {
        for id in tale.taken {
            for part in ["", "-light", "-halo"] {
                stage.show(id + part);
            }
        }
        tale.read({});
        tale.keep(stage);
        self._again(stage);
    }
    self._where(stage);
}

impl Wick._lit(stage: Stage) {
    boss = self.boss;
    if boss is None {
        return;
    }
    if not self.lanterns {
        self.lanterns = [
            actor.id
            for actor in stage.having("Sprite")
            if actor.id.startswith("lantern")
                and boss.left - 1.0 < actor.at[0] < boss.right + 1.0
                and abs(actor.at[1] - boss.ground) < 9.0
        ];
        self.lanterns.sort(
            key=lambda (id: str) -> float { return stage.actors[id].at[0]; }
        );
    }
    for (k, id) in enumerate(self.lanterns) {
        out = 0.0;
        if boss.awake {
            out = max(0.0, min(1.0, (boss.woken - 0.5 - 0.45 * k) * 5.0));
            if boss.fallen > 0.0 or self.tale.won {
                out = max(0.0, 1.0 - max(0.0, boss.fallen - 1.8 - 0.3 * k) * 3.0);
            }
        }
        if out == self.outs.get(id, 0.0) {
            continue;
        }
        if out > 0.0 and self.outs.get(id, 0.0) == 0.0 {
            stage.puff(
                stage.effect("fx/snuffed"),
                (stage.now[id].at[0], stage.now[id].at[1] - 1.3, -0.1),
            );
            stage.sound("sfx/snuff", volume=0.7);
        }
        self.outs[id] = out;
        stage.dye(
            id,
            Dye(
                tint=(1.0 - 0.6 * out, 1.0 - 0.6 * out, 1.0 - 0.5 * out),
                shine=-1.5 * out,
            ),
        );
        glow = id.replace("lantern", "lanternlight");
        if glow in stage.actors {
            part: any = stage.actors[glow].parts["Light"];
            (x, y, z) = stage.actors[glow].at;
            power = float(part.power) * (1.0 - out);
            (r, g, b) = part.color;
            stage.light(
                glow, Lamp(x, y, z, float(part.reach), r * power, g * power, b * power)
            );
        }
    }
}
