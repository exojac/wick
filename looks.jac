"""How this game colors some of what is painted."""
import math;
import from accel { tensor, kernel }
import from jacgame.looks { Look, look }

def burnt(
    i: int,
    seen: tensor[f32, _, 4],
    place: tensor[f32, _, 4],
    world: tensor[f32, _, 4],
    values: tensor[f32, _, 4],
    out: tensor[f32, _, 4],
);

def flowing(
    i: int,
    seen: tensor[f32, _, 4],
    world: tensor[f32, _, 4],
    values: tensor[f32, _, 4],
    out: tensor[f32, _, 4],
    clock: f32,
);

glob LOOKS: list[Look] = [
    look("burnt", kernel(burnt).code("portable")),
    look("flowing", "", kernel(flowing).code("portable")),
];
