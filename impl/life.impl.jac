impl Life.begin(stage: Stage) {
    self.beings = [];
    for actor in stage.having("Critter") {
        part: any = actor.parts["Critter"];
        (x, y, z) = actor.at;
        self.beings.append(
            Being(
                actor.id,
                str(part.kind),
                float(part.roam),
                (x, y, z),
                (x, y),
                clock=(x * 3.7) % 9.0,
            ),
        );
    }
}

impl Life.tick(stage: Stage) {
    (hx, hy, _) = self.hero.middle();
    for one in self.beings {
        one.clock += STEP;
        (x0, y0, z) = one.home;
        (x, y) = one.at;
        if abs(x - hx) > 24.0 or abs(y - hy) > 16.0 {
            continue;
        }
        t = one.clock;
        (vx, vy) = one.speed;
        if one.kind == "eel" {
            turn = t * 0.42;
            goal = (
                x0 + math.cos(turn) * one.roam,
                y0 + math.sin(turn * 2.0) * one.roam * 0.16,
            );
            (vx, vy) = ((goal[0] - x) / STEP, (goal[1] - y) / STEP);
            (x, y) = goal;
            way = 1.0 if vx > 0.0 else -1.0;
            lean = max(-24.0, min(24.0, math.degrees(math.atan2(vy, abs(vx) + 0.001))));
            stage.place(one.id, (x, y, z), (0.0 if way > 0.0 else 180.0, 0.0, lean));
        } else {
            far = math.hypot(hx - x, hy - y);
            if far < 1.9 {
                one.scared = 1.6;
            }
            one.scared = max(0.0, one.scared - STEP);
            goal = (
                x0 + math.sin(t * 0.61) * one.roam,
                y0
                    + math.sin(t * 0.93) * one.roam * 0.4
                    + (2.4 if one.scared > 0.0 else 0.0),
            );
            quick = 3.4 if one.scared > 0.0 else 1.2;
            vx += (goal[0] - x) * quick * STEP + math.sin(t * 7.0) * 0.06;
            vy += (goal[1] - y) * quick * STEP + math.sin(t * 9.0 + 1.0) * 0.10;
            (vx, vy) = (vx * 0.975, vy * 0.975);
            (x, y) = (x + vx * STEP, y + vy * STEP);
            stage.place(
                one.id, (x, y, z), (0.0, 0.0, max(-40.0, min(40.0, -vx * 16.0)))
            );
        }
        one.at = (x, y);
        one.speed = (vx, vy);
    }
}
