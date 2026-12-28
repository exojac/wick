"""What is found, broken, read, opened and rested at."""
import math;
import from jacgame.game { Pad, Stage }

obj Finds {
    has tale: Tale,
        hero: Hero,
        foes: Foes,
        broken: dict[str, float] = {},
        gates: dict[str, tuple[float, float]] = {},
        shut: dict[str, float] = {},
        near: str = "",
        gifted: float = 0.0,
        ask: bool = False,
        locked: bool = False;
    def begin(stage: Stage);
    def tick(stage: Stage, pad: Pad);
    def _jars(stage: Stage);
    def _gates(stage: Stage);
    def _rest(stage: Stage, pad: Pad);
    def _gifts(stage: Stage);
    def _thorns(stage: Stage);
}
