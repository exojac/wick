"""The opening, and the map of where Wick has been."""
import math;
import from jacgame.game { Pad, Stage }
import from jacgame.hud { Panel }
import from jacgame.painted { Bank, outlined }

glob CELL: tuple[float, float] = (6.0, 5.0),
     INKS: list[tuple[float, float, int]] = [
         (106.4, -14.0, 0x7fd8b0ff),
         (190.0, -14.0, 0x86a8ffff),
         (299.0, 100.0, 0xff9a5cff),
         (326.5, 100.0, 0xc79cffff),
         (1000.0, 100.0, 0xffe0a0ff),
     ];

obj Opening {
    has tale: Tale,
        since: float = 0.0,
        chosen: int = 0,
        moved: float = 0.0,
        leaving: float = 0.0,
        over: bool = False,
        anew: bool = False;
    def offered -> list[str];
    def tick(stage: Stage, pad: Pad);
    def draw(panel: Panel);
}

obj Chart {
    has tale: Tale,
        lines: list[list[tuple[float, float]]] = [],
        rests: dict[str, tuple[float, float]] = {},
        shown: bool = False,
        ease: float = 0.0,
        feet: tuple[float, float] = (0.0, 0.0),
        middle: tuple[float, float] = (0.0, 0.0);
    def begin(stage: Stage);
    def tread(x: float, y: float);
    def tick(stage: Stage, pad: Pad);
    def draw(panel: Panel);
}

def cell_of(x: float, y: float) -> str;
def ink_of(x: float, y: float) -> int;
