"""Plays the game with nobody at the keys, to see that it can be finished."""
import math;
import from jacgame.trial { Trial }

type Way = tuple[str, float, float];

glob ROAD: list[Way] = [
    ("go", 11.0, 1.5),
    ("go", 19.0, 1.5),
    ("go", 30.0, 0.8),
    ("go", 42.5, 1.0),
    ("go", 46.2, 1.7),
    ("go", 49.8, 3.0),
    ("go", 53.3, 1.9),
    ("go", 58.0, 1.3),
    ("rest", 61.5, 1.2),
    ("go", 79.0, 0.6),
    ("clear", 84.0, 0.7),
    ("go", 91.4, 1.0),
    ("go", 103.0, 1.0),
    ("go", 110.0, -23.0),
    ("rest", 116.5, -23.0),
    ("go", 133.0, -23.0),
    ("go", 141.0, -21.2),
    ("go", 147.0, -20.4),
    ("go", 154.0, -22.9),
    ("go", 161.0, -22.9),
    ("dive", 165.0, -29.0),
    ("dive", 170.4, -29.4),
    ("dive", 176.0, -28.0),
    ("dive", 181.4, -24.4),
    ("go", 184.0, -23.0),
    ("go", 178.4, -22.0),
    ("go", 184.6, -22.9),
    ("climb", 184.4, 3.0),
    ("go", 191.0, 4.0),
    ("rest", 202.0, 4.0),
    ("go", 208.0, 4.0),
    ("go", 211.4, 5.2),
    ("go", 214.6, 6.6),
    ("ride", 218.0, 5.6),
    ("go", 224.5, 6.0),
    ("go", 231.6, 3.0),
    ("go", 237.6, 3.0),
    ("go", 238.2, 5.2),
    ("go", 240.8, 7.6),
    ("go", 238.2, 10.0),
    ("go", 245.0, 9.6),
    ("go", 250.0, 2.4),
    ("go", 255.4, 2.4),
    ("go", 258.4, 7.4),
    ("go", 266.0, 9.2),
    ("go", 272.4, 7.4),
    ("clear", 277.0, 7.4),
    ("go", 285.0, 7.4),
    ("rest", 291.0, 7.4),
    ("go", 303.0, 7.4),
    ("boss", 312.0, 7.4),
    ("go", 330.0, 7.4),
    ("go", 345.0, 8.2),
];

def ready -> Bot;

obj Bot {
    has trial: Trial,
        rules: Wick,
        safe: bool = True,
        jumped: int = 0,
        said: list[str] = [];
    def walk(road: list[Way]) -> int;
    def step(kind: str, x: float, y: float);
    def reached(kind: str, x: float, y: float) -> bool;
}
