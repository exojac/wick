impl ready -> Bot {
    rules = Wick();
    bot = Bot(Trial(rules, world, KEYS), rules);
    bot.trial.play(40);
    bot.trial.play(1, ["jump"]);
    bot.trial.until(lambda -> bool { return rules.opening is None; }, 120);
    return bot;
}

impl Bot.reached(kind: str, x: float, y: float) -> bool {
    (hero, foes, boss) = (self.rules.hero, self.rules.foes, self.rules.boss);
    if hero is None or foes is None or boss is None {
        return False;
    }
    (hx, hy, _) = hero.body().at;
    if kind == "clear" {
        return not any([
            one.dead <= 0.0 and abs(one.at[0] - x) < 7.0 and abs(one.at[1] - y) < 7.0
            for one in foes.held.values()
        ]);
    }
    if kind == "boss" {
        return self.rules.tale.won;
    }
    if kind == "rest" {
        return hero.resting != "";
    }
    if kind == "climb" {
        return hy > y and hero.body().grounded;
    }
    if kind == "dive" {
        return math.hypot(hx - x, hy - y) < 1.2;
    }
    ground = hero.body().grounded or hero.swims;
    return abs(hx - x) < 0.8 and abs(hy - y) < 1.0 and ground;
}

impl Bot.step(kind: str, x: float, y: float) {
    rules = self.rules;
    (hero, foes, boss) = (rules.hero, rules.foes, rules.boss);
    if hero is None or foes is None or boss is None {
        return;
    }
    run = hero.body();
    (hx, hy, _) = run.at;
    if self.safe {
        rules.tale.health = rules.tale.most;
    }
    held: list[str] = [];
    (go, rise) = (0.0, 0.0);
    target = x;
    near_by: tuple[float, float] | None = None;
    best = 1.0e9;
    for one in foes.held.values() {
        far = math.hypot(one.at[0] - hx, one.at[1] - hy);
        apart = kind == "clear"
            and (abs(one.at[0] - x) > 7.0 or abs(one.at[1] - y) > 7.0);
        if one.dead <= 0.0 and far < best and not apart {
            (best, near_by) = (far, one.at);
        }
    }
    if kind == "boss" {
        (best, near_by) = (math.hypot(boss.at[0] - hx, 0.0), boss.at);
        target = boss.at[0] - (1.7 if hx < boss.at[0] else -1.7);
        if foes.shots
            and run.grounded
            and any([
                shot.clings and abs(shot.at[0] - hx) < 2.2
                for shot in foes.shots.values()
            ])
        {
            self.jumped = 16;
        }
    } elif kind == "clear" and near_by is not None {
        target = near_by[0] - (1.0 if hx < near_by[0] else -1.0);
        if near_by[1] > hy + 1.6 and best < 3.0 and run.grounded and self.jumped < -3 {
            self.jumped = 16;
        }
    }
    dx = target - hx;
    if abs(dx) > 0.3 {
        go = 1.0 if dx > 0.0 else -1.0;
    }
    if near_by is not None and best < 2.6 and self.trial.tick % 22 == 0 {
        held.append("strike");
        if near_by[1] > hy + 1.0 {
            rise = 1.0;
        }
        if best < 2.6 and abs(near_by[0] - hx) > 0.1 {
            go = 1.0 if near_by[0] > hx else -1.0;
        }
    }
    if hero.swims {
        rise = 1.0 if y > hy + 0.3 else (-1.0 if y < hy - 0.3 else 0.0);
        if kind == "go" {
            rise = 1.0;
            held.append("jump");
        }
    } elif kind == "climb" {
        go = 1.0;
        if (run.grounded or hero.clinging) and self.jumped < -3 {
            self.jumped = 15;
        }
        if hy > y {
            go = 1.0;
        }
    } elif run.grounded and kind != "clear" {
        ahead = self.trial.stage.below((hx + go * 0.75, hy + 0.3, 0.0), 1.6);
        blocked = go != 0.0 and abs(run.velocity[0]) < 0.6 and self.trial.tick % 6 == 0;
        if self.jumped < -3
            and (
                (go != 0.0 and ahead is None and y > hy - 3.0)
                or blocked
                or (y > hy + 0.9 and abs(x - hx) < 3.6)
            )
        {
            self.jumped = 18;
        }
    } elif not run.grounded {
        skills = rules.tale.skills;
        if run.velocity[1] < -1.0
            and (abs(x - hx) > 2.4 or hy < y + 0.2)
            and kind == "go"
        {
            if "updraft" in skills and hero.spare and hy < y + 1.0 {
                self.jumped = 17;
            } elif "draft" in skills
                and hero.fresh
                and abs(x - hx) > 2.6
                and abs(y - hy) < 6.0
            {
                held.append("dash");
            }
        }
    }
    if hero.clinging and self.jumped < -3 and y > hy - 0.5 {
        self.jumped = 15;
    }
    if kind in ["clear", "boss"]
        and not run.grounded
        and hy < y - 0.6
        and hero.spare
        and self.jumped < -3
        and "updraft" in rules.tale.skills
    {
        self.jumped = 17;
    }
    if kind == "go" and run.grounded and y < hy - 1.5 and abs(x - hx) < 1.0 {
        (rise, self.jumped) = (-1.0, 0);
        if self.trial.tick % 8 == 0 {
            held.append("jump");
        }
    }
    self.jumped = max(-9, self.jumped - 1);
    if self.jumped > 0 {
        held.append("jump");
    }
    if kind == "rest" and abs(x - hx) < 0.6 and self.trial.tick % 10 == 0 {
        held.append("use");
    }
    self.trial.play(1, held, (go, rise));
}

impl Bot.walk(road: list[Way]) -> int {
    for (k, (kind, x, y)) in enumerate(road) {
        start = self.trial.tick;
        limit = {"boss": 9000, "clear": 2400, "ride": 1500}.get(kind, 1100);
        while not self.reached(kind, x, y) {
            if self.trial.tick - start > limit {
                hero = self.rules.hero;
                at = hero.body().at if hero is not None else (0.0, 0.0, 0.0);
                self.said.append(
                    f"stuck on the way to {kind} {x:g} {y:g}, at {at[0]:.1f} "
                    f"{at[1]:.1f}",
                );
                return k;
            }
            self.step(kind, x, y);
        }
        self.said.append(
            f"{kind} {x:g} {y:g} after {(self.trial.tick - start) / 60.0:.1f} s"
        );
    }
    return len(road);
}
