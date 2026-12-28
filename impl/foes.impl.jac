impl meets(a: Box, b: Box) -> bool {
    return a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3];
}

impl toward(value: float, to: float, most: float) -> float {
    return to if abs(to - value) <= most else value + (most if to > value else -most);
}

impl Foes.arrive(stage: Stage, id: str, kind: str, roam: float) {
    (x, y, _) = stage.now[id].at;
    one = Grunt(id, kind, roam, (x, y), (x, y), LIVES[kind]);
    (radius, height, _) = SIZES[kind];
    if radius > 0.0 {
        run = stage.runner(id, radius=radius, height=height);
        run.lane = 0.0;
        (run.speed, run.grip) = (2.0, 60.0);
        one.run = run;
    }
    one.clock = (x * 1.37) % 3.0;
    self.held[id] = one;
}

impl Foes.leave(id: str) {
    one = self.held.pop(id, None);
    if one is not None and one.run is not None {
        one.run.close();
    }
}

impl Foes.alive(ids: str) -> bool {
    return any([
        id in self.held and self.held[id].dead <= 0.0
        for id in ids.split(",")
        if id
    ]);
}

impl Foes.shoot(
    stage: Stage,
    at: tuple[float, float],
    speed: tuple[float, float],
    fall: float = 0.0,
    size: float = 0.22,
    clings: bool = False,
    life: float = 4.0,
) {
    self.count += 1;
    id = f"shot {self.count}";
    self.shots[id] = Shot(id, at, speed, fall, life, size, clings);
    if clings {
        stage.picture(
            id,
            {
                "Sprite": Sprite(
                    sheet=SheetRef("fx/wave"),
                    lit=0.0,
                    haze=0.0,
                    add=0.3,
                    shine=0.9,
                    order=5,
                ),
                "Animator": Animator(clip="run"),
            },
            (at[0], at[1], 0.03),
            size=(1.0 if speed[0] > 0.0 else -1.0, 1.0, 1.0),
        );
    } else {
        stage.picture(
            id,
            {
                "Sprite": Sprite(
                    image=ImageRef("fx/spark"),
                    wide=size * 5.0,
                    tall=size * 5.0,
                    color=(0.85, 0.42, 1.0),
                    lit=0.0,
                    haze=0.0,
                    add=0.6,
                    shine=1.6,
                    order=5,
                ),
                "Ribbon": Ribbon(
                    life=0.28,
                    wide=size * 2.0,
                    color=(0.75, 0.3, 1.0),
                    alpha=0.8,
                    shine=0.8,
                    order=4,
                ),
            },
            (at[0], at[1], 0.0),
        );
    }
    stage.light(id, Lamp(at[0], at[1], -0.6, 3.5, 4.0, 1.6, 6.0));
}

impl Foes.strew(stage: Stage, at: tuple[float, float], worth: int) {
    for k in range(min(14, worth)) {
        self.count += 1;
        id = f"coin {self.count}";
        turn = (k + 0.5) / worth * math.pi;
        push = 3.4 + (self.count * 0.618 % 1.0) * 3.0;
        self.coins[id] = Coin(
            id, at, (math.cos(turn) * push, math.sin(turn) * push + 2.5)
        );
        stage.picture(
            id,
            {
                "Sprite": Sprite(
                    image=ImageRef("props/ember"),
                    dots=230.0,
                    lit=0.2,
                    shine=1.3,
                    haze=0.0,
                    order=4,
                ),
            },
            (at[0], at[1], 0.0),
        );
    }
}

impl Foes.wound(stage: Stage, one: Grunt, hard: bool = False) {
    if one.dead > 0.0 {
        return;
    }
    one.health -= 2 if hard else 1;
    one.flash = 0.13;
    (x, y) = one.at;
    way = self.hero.way if self.hero.side == "side" else 0.0;
    stage.sound(f"sfx/hit{1 + self.count % 2}", (x, y, 0.0), 0.95, 6.0);
    self.count += 1;
    turn = {"side": -90.0 * way, "up": 0.0, "down": 180.0}[self.hero.side];
    up = SIZES[one.kind][2] + 0.3;
    stage.puff(stage.effect("fx/blow"), (x, y + up, -0.1), (0.0, 0.0, turn));
    self.hero.landed(stage, one.id, one.health <= 0);
    if one.run is not None {
        one.run.push((way * 6.0, 2.2 if one.kind != "acolyte" else 0.0, 0.0), 0.09);
    } else {
        one.speed = (
            way * 7.0,
            one.speed[1] + (4.0 if self.hero.side == "up" else 0.0),
        );
    }
    if one.mood in ["roam", "chase", "rest"] {
        stage.perform(one.id).cue("hurt");
    }
    if one.health <= 0 {
        self._die(stage, one);
    }
}

impl Foes._die(stage: Stage, one: Grunt) {
    one.dead = 0.001;
    (x, y) = one.at;
    up = SIZES[one.kind][2] + 0.3;
    stage.halt(0.09);
    stage.sound("sfx/snuff", (x, y, 0.0), 0.6, 8.0);
    stage.ripple((x, y + up, 0.0), 2.4, 0.0884, 0.4);
    self.strew(stage, (x, y + up), WORTH[one.kind]);
    if one.run is not None {
        one.run.close();
        one.run = None;
    }
    self.tale.wax = min(MOST_WAX, self.tale.wax + 1);
}

impl Foes._walk(stage: Stage, one: Grunt, pace: float) {
    run = one.run;
    if run is None {
        return;
    }
    (x, y) = one.at;
    ahead = (x + one.way * (run.radius + 0.35), y + 0.3, 0.0);
    edge_ = stage.below(ahead, 1.1) is None and run.grounded;
    far = (x - one.home[0]) * one.way > one.roam and one.mood == "roam";
    if edge_
        or far
        or run.wall is not None
        or (run.grounded and abs(run.velocity[0]) < 0.1 and one.clock > 0.5)
    {
        if one.mood == "roam" {
            one.way = -one.way;
            one.clock = 0.0;
        } elif edge_ {
            pace = 0.0;
        }
    }
    run.speed = max(0.1, pace);
    run.run((one.way if pace > 0.0 else 0.0, 0.0), STEP);
}

impl Foes._think(stage: Stage, one: Grunt) {
    (hx, hy, _) = self.hero.middle();
    (x, y) = one.at;
    (_, _, up) = SIZES[one.kind];
    (dx, dy) = (hx - x, hy - (y + up));
    far = math.hypot(dx, dy);
    seen = far < 9.0 and self.hero.dead <= 0.0;
    doll = stage.perform(one.id);
    one.clock += STEP;
    one.left -= STEP;
    side = 1.0 if dx > 0.0 else -1.0;
    if one.kind == "mite" {
        if one.mood == "roam" {
            self._walk(stage, one, 1.7);
            if seen and abs(dy) < 0.9 and abs(dx) < 5.0 and one.left < -0.6 {
                (one.mood, one.left, one.way) = ("ready", 0.45, side);
                doll.cue("windup");
            }
        } elif one.mood == "ready" {
            self._walk(stage, one, 0.0);
            if one.left <= 0.0 {
                (one.mood, one.left) = ("rush", 0.85);
                stage.sound("sfx/dash", (x, y, 0.0), 0.35, 5.0, 0.7);
            }
        } else {
            doll.values["rush"] = 1.0;
            self._walk(stage, one, 7.4);
            if one.left <= 0.0 {
                (one.mood, one.left) = ("roam", 0.4);
                doll.values["rush"] = 0.0;
            }
        }
    } elif one.kind == "acolyte" {
        if one.mood == "roam" {
            chase = seen and abs(dy) < 1.8 and abs(dx) < 7.0;
            if chase {
                one.way = side;
            }
            self._walk(
                stage, one, 1.9 if chase and abs(dx) > 1.6 else (0.0 if chase else 1.1)
            );
            if chase and abs(dx) < 2.9 and one.left <= 0.0 {
                (one.mood, one.left, one.way) = ("ready", 0.55, side);
                doll.cue("ready");
            }
        } elif one.mood == "ready" {
            self._walk(stage, one, 0.0);
            if one.left <= 0.0 {
                (one.mood, one.left) = ("lunge", 0.42);
                run = one.run;
                if run is not None {
                    run.push((one.way * 10.5, 0.0, 0.0), 0.17);
                }
                stage.sound("sfx/whoosh", (x, y, 0.0), 0.6, 6.0, 1.3);
            }
        } else {
            self._walk(stage, one, 0.0);
            if one.left <= 0.0 {
                (one.mood, one.left) = ("roam", 1.1);
            }
        }
    } elif one.kind == "moth" {
        (vx, vy) = one.speed;
        if one.mood == "roam" {
            goal = (
                one.home[0] + math.sin(one.clock * 0.7) * one.roam * 0.5,
                one.home[1] + math.sin(one.clock * 1.9) * 0.4,
            );
            if seen and far < 7.5 {
                goal = (hx - side * 3.0, hy + 2.3 + math.sin(one.clock * 3.0) * 0.3);
                if one.left < -1.3 and far < 5.5 {
                    (one.mood, one.left) = ("ready", 0.48);
                    doll.cue("windup");
                }
            }
            vx = toward(vx, max(-3.2, min(3.2, (goal[0] - x) * 2.0)), 14.0 * STEP);
            vy = toward(vy, max(-3.2, min(3.2, (goal[1] - y) * 2.4)), 14.0 * STEP);
        } elif one.mood == "ready" {
            (vx, vy) = (vx * 0.9, vy * 0.9 + 0.05);
            if one.left <= 0.0 {
                (one.mood, one.left) = ("dive", 0.6);
                size = max(0.1, far);
                (vx, vy) = (dx / size * 11.5, dy / size * 11.5);
                doll.values["dive"] = 1.0;
                stage.sound("sfx/whoosh", (x, y, 0.0), 0.35, 5.0, 1.8);
            }
        } elif one.left <= 0.0 {
            (one.mood, one.left) = ("roam", 0.2);
            doll.values["dive"] = 0.0;
        } else {
            vy += 9.0 * STEP;
        }
        if abs(vx) > 0.4 {
            one.way = 1.0 if vx > 0.0 else -1.0;
        }
        one.speed = (vx, vy);
    } elif one.kind == "bulb" {
        one.way = side;
        if seen and one.left <= 0.0 {
            one.left = 2.5;
            doll.cue("spit");
        }
        if stage.happened(one.id, "spit") {
            time = max(0.55, min(1.1, abs(dx) / 7.0));
            for k in range(3) {
                self.shoot(
                    stage,
                    (x, y + 1.0),
                    (dx / time + (k - 1) * 1.7, 0.5 * 16.0 * time + dy / time * 0.5),
                    16.0,
                );
            }
            stage.sound("sfx/spit", (x, y, 0.0), 0.7, 7.0);
        }
    } elif one.kind == "chime" {
        (vx, vy) = one.speed;
        goal = (
            one.home[0] + math.sin(one.clock * 0.5) * one.roam * 0.5,
            one.home[1] + math.sin(one.clock * 1.1) * 0.5,
        );
        if seen {
            goal = (hx - side * 2.6, hy + 0.6);
            if one.left <= 0.0 and far < 4.6 {
                one.left = 3.2;
                doll.cue("ring");
            }
        }
        if stage.happened(one.id, "ring") {
            self.rings.append((x, y, 0.0));
            stage.ripple((x, y, 0.0), 3.4, 0.17, 0.7);
            stage.puff(stage.effect("fx/toll"), (x, y, -0.1));
            stage.sound("sfx/ring", (x, y, 0.0), 0.8, 8.0);
        }
        vx = toward(vx, max(-1.9, min(1.9, (goal[0] - x) * 1.2)), 5.0 * STEP);
        vy = toward(vy, max(-1.6, min(1.6, (goal[1] - y) * 1.2)), 5.0 * STEP);
        one.way = side if seen else (1.0 if vx > 0.0 else -1.0);
        one.speed = (vx, vy);
    } elif one.kind == "cinder" {
        if one.mood == "roam" {
            chase = seen and abs(dy) < 2.6 and abs(dx) < 8.0;
            if chase {
                one.way = side;
                (one.mood, one.left) = ("chase", 5.0);
            } else {
                self._walk(stage, one, 0.9);
            }
        } elif one.mood == "chase" {
            one.way = side;
            self._walk(stage, one, 4.3);
            if far < 1.8 or one.left <= 0.0 {
                (one.mood, one.left) = ("swell", 0.7);
                doll.cue("swell");
            }
        } else {
            self._walk(stage, one, 0.0);
            if one.left <= 0.03 {
                stage.puff(stage.effect("fx/burst"), (x, y + 0.5, -0.1));
                stage.sound("sfx/burst", (x, y, 0.0), 1.0, 9.0);
                stage.ripple((x, y + 0.5, 0.0), 4.0, 0.238, 0.5);
                self.tale.shake = 0.5;
                if far < 2.3 {
                    self.hero.harmed(stage, x);
                }
                self._die(stage, one);
            }
        }
    }
}

impl Foes._touch(stage: Stage, one: Grunt) {
    hero = self.hero;
    mine = hero.bounds();
    for box in stage.boxes(one.id) {
        if meets(mine, box) and hero.harmed(stage, one.at[0]) {
            return;
        }
    }
}

impl Foes.tick(stage: Stage) {
    hero = self.hero;
    if hero.striking > 0.0 {
        for actor in stage.struck("hero", "blade", "Foe") {
            one = self.held.get(actor.id);
            if one is not None and one.dead <= 0.0 and one.id not in hero.hit {
                self.wound(stage, one);
            }
        }
    }
    (hx, hy, _) = hero.middle();
    for one in list(self.held.values()) {
        one.flash = max(0.0, one.flash - STEP);
        if one.dead > 0.0 {
            one.dead += STEP;
            (x, y) = one.at;
            swell = 1.0 + 0.22 * min(1.0, one.dead / 0.07);
            if one.dead > 0.09 {
                if one.id not in stage.hidden {
                    stage.hide(one.id);
                    up = SIZES[one.kind][2] + 0.3;
                    for name in ["fx/chunks", "fx/soot", "fx/wisp", "fx/embers"] {
                        stage.puff(stage.effect(name), (x, y + up, -0.1));
                    }
                }
            } else {
                stage.place(
                    one.id,
                    (x, y, 0.04),
                    (0.0 if one.way > 0.0 else 180.0, 0.0, 0.0),
                    (swell, 2.0 - swell, 1.0),
                );
                stage.dye(
                    one.id, Dye(tint=(3.0, 2.5, 1.9), wash=(1.0, 0.8, 0.5), washed=0.2)
                );
            }
            continue;
        }
        if math.hypot(one.at[0] - hx, one.at[1] - hy) > 26.0 {
            continue;
        }
        self._think(stage, one);
        if one.dead > 0.0 {
            continue;
        }
        run = one.run;
        if run is not None {
            one.at = (run.at[0], run.at[1]);
        } elif one.kind != "bulb" {
            (x, y) = one.at;
            (vx, vy) = one.speed;
            hit = stage.world().ray(
                (x, y, 0.0), (vx * STEP * 3.0, vy * STEP * 3.0, 0.0), 1
            );
            if hit is not None {
                (nx, ny, _) = hit.normal;
                into = vx * nx + vy * ny;
                if into < 0.0 {
                    (vx, vy) = (vx - 1.6 * into * nx, vy - 1.6 * into * ny);
                }
                one.speed = (vx, vy);
            }
            one.at = (x + vx * STEP, y + vy * STEP);
        }
        stage.place(
            one.id,
            (one.at[0], one.at[1], 0.04),
            (0.0 if one.way > 0.0 else 180.0, 0.0, 0.0),
        );
        stage.dye(
            one.id,
            Dye(tint=(2.7, 2.4, 2.0), wash=(1.0, 0.9, 0.7), washed=0.18)
                if one.flash > 0.0
                else None,
        );
        self._touch(stage, one);
    }
    self._fly(stage);
    self._gather(stage);
}

impl Foes._fly(stage: Stage) {
    hero = self.hero;
    (hx, hy, _) = hero.middle();
    for shot in list(self.shots.values()) {
        shot.left -= STEP;
        (vx, vy) = shot.speed;
        vy -= shot.fall * STEP;
        shot.speed = (vx, vy);
        (x, y) = shot.at;
        gone = shot.left <= 0.0;
        if shot.clings {
            floor = stage.below((x, y + 0.6, 0.0), 2.4);
            if floor is None
                or stage.world().ray((x, y + 0.3, 0.0), (vx * 0.06, 0.0, 0.0), 1)
                    is not None
            {
                gone = True;
            } else {
                y = floor[1];
            }
        } elif stage.world().ray((x, y, 0.0), (vx * STEP, vy * STEP, 0.0), 1)
            is not None
        {
            gone = True;
        }
        shot.at = (x + vx * STEP, y + (0.0 if shot.clings else vy * STEP));
        size = shot.size * (1.6 if shot.clings else 1.0);
        reach = 0.95 if shot.clings else 0.3;
        if abs(x - hx) < 0.24 + size and -0.5 - size < y - hy < 0.2 + reach {
            gone = hero.harmed(stage, x) or gone;
        }
        if gone {
            stage.puff(stage.effect("fx/fizz"), (shot.at[0], shot.at[1], -0.1));
            stage.erase(shot.id);
            del self.shots[shot.id];
            continue;
        }
        if shot.clings {
            age = 2.4 - shot.left;
            grown = min(1.0, 0.35 + age * 3.0) * min(1.0, shot.left * 4.0 + 0.2);
            stage.place(
                shot.id,
                (shot.at[0], shot.at[1] - 0.12, 0.03),
                (0.0, 0.0, 0.0),
                (grown if vx > 0.0 else -grown, grown, 1.0),
            );
            if int(shot.left * 60.0) % 5 == 0 {
                stage.puff(
                    stage.effect("fx/kicked"), (shot.at[0], shot.at[1] + 0.1, -0.05)
                );
            }
        } else {
            stage.place(shot.id, (shot.at[0], shot.at[1], 0.0));
        }
        stage.light(
            shot.id, Lamp(shot.at[0], shot.at[1] + 0.5, -0.6, 4.4, 5.0, 2.4, 8.0)
        );
    }
    rings: list[tuple[float, float, float]] = [];
    for (x, y, age) in self.rings {
        age += STEP;
        r = 3.2 * (1.0 - (1.0 - age / 0.7) ** 2.0);
        if abs(math.hypot(hx - x, hy - y) - r) < 0.45 {
            hero.harmed(stage, x);
        }
        if age < 0.6 {
            rings.append((x, y, age));
        }
    }
    self.rings = rings;
}

impl Foes._gather(stage: Stage) {
    (hx, hy, _) = self.hero.middle();
    for coin in list(self.coins.values()) {
        coin.age += STEP;
        (x, y) = coin.at;
        (vx, vy) = coin.speed;
        (dx, dy) = (hx - x, hy - y);
        far = math.hypot(dx, dy);
        if coin.age > 0.35 and far < 0.5 {
            self.tale.embers += 1;
            stage.sound(
                "sfx/ember", volume=0.4, pitch=1.0 + (self.tale.embers % 5) * 0.06
            );
            stage.puff(stage.effect("fx/glint"), (x, y, -0.1));
            stage.erase(coin.id);
            del self.coins[coin.id];
            continue;
        }
        if coin.age > 0.45 and far < 2.4 {
            coin.still = False;
            pull = 26.0 * STEP;
            (vx, vy) = (vx * 0.94 + dx / far * pull, vy * 0.94 + dy / far * pull);
        } elif not coin.still {
            vy -= 22.0 * STEP;
            floor = stage.world().ray(
                (x, y, 0.0), (vx * STEP, vy * STEP - 0.14, 0.0), 1
            );
            if floor is not None {
                (nx, ny, _) = floor.normal;
                into = vx * nx + vy * ny;
                if into < 0.0 {
                    (vx, vy) = ((vx - 1.45 * into * nx) * 0.8, vy - 1.45 * into * ny);
                }
                coin.still = ny > 0.5 and abs(vy) < 1.0 and abs(vx) < 0.5;
            }
        }
        if coin.still {
            (vx, vy) = (0.0, 0.0);
        }
        coin.speed = (vx, vy);
        coin.at = (x + vx * STEP, y + vy * STEP);
        stage.place(
            coin.id, (coin.at[0], coin.at[1] + 0.04 * math.sin(coin.age * 5.0), 0.0)
        );
    }
}
