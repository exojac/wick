impl burnt(
    i: int,
    seen: tensor[f32, _, 4],
    place: tensor[f32, _, 4],
    world: tensor[f32, _, 4],
    values: tensor[f32, _, 4],
    out: tensor[f32, _, 4],
) {
    x = world[i, 0];
    y = world[i, 1];
    grain = math.sin(x * f32(9.1) + math.sin(y * f32(7.3)) * f32(1.7))
        * math.sin(y * f32(11.7) + math.sin(x * f32(6.1)) * f32(2.1))
        * f32(0.5)
        + math.sin(x * f32(23.0) + y * f32(19.0)) * f32(0.18)
        + f32(0.5)
        + place[i, 1] * f32(0.25);
    gone = values[i, 0] * f32(1.5);
    left = min(f32(1), max(f32(0), (grain - gone) * f32(14)));
    brim = min(f32(1), max(f32(0), f32(1) - (grain - gone) * f32(5.5)))
        * left
        * min(f32(1), values[i, 0] * f32(20));
    cover = seen[i, 3] * left;
    out[i, 0] = seen[i, 0] * left * (f32(1) - brim) + cover * brim * f32(6.0);
    out[i, 1] = seen[i, 1] * left * (f32(1) - brim) + cover * brim * f32(2.6);
    out[i, 2] = seen[i, 2] * left * (f32(1) - brim) + cover * brim * f32(0.7);
    out[i, 3] = cover;
}

impl flowing(
    i: int,
    seen: tensor[f32, _, 4],
    world: tensor[f32, _, 4],
    values: tensor[f32, _, 4],
    out: tensor[f32, _, 4],
    clock: f32,
) {
    out[i, 0] = seen[i, 0]
        + values[i, 0] * clock
        + math.sin(world[i, 1] * f32(2.3) + clock * f32(1.7)) * values[i, 2];
    out[i, 1] = seen[i, 1]
        + values[i, 1] * clock
        + math.sin(world[i, 0] * f32(1.9) + clock * f32(1.3)) * values[i, 2];
    out[i, 2] = seen[i, 2];
    out[i, 3] = seen[i, 3];
}
