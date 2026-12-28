"""Wick, who runs, leaps, climbs, swims and strikes."""
import math;
import from jacgame.game { Pad, Stage }
import from jacgame.painted { Dye, Sprite }
import from jacgame.motion { Animator }
import from jacgame.objects { Lamp }
import from jacgame.runner { Runner }
import from jacgame.scene { SheetRef }

glob REACHES: dict[str, tuple[float, float, float]] = {
    "side": (0.42, 0.62, 0.0),
    "up": (0.0, 1.25, 90.0),
    "down": (0.0, 0.1, -90.0),
};

obj Hero {
    has tale: Tale,
        run: Runner | None = None,
        way: float = 1.0,
        striking: float = 0.0,
        since: float = 9.0,
        side: str = "side",
        turn: int = 0,
        hit: set[str] = set(),
        safe: float = 0.0,
        dazed: float = 0.0,
        dashing: float = 0.0,
        cooled: float = 0.0,
        spare: bool = True,
        fresh: bool = True,
        clinging: bool = False,
        healing: float = 0.0,
        resting: str = "",
        swims: bool = False,
        under: bool = False,
        dead: float = 0.0,
        firm: tuple[float, float, float] = (0.0, 0.0, 0.0),
        firmed: float = 0.0,
        falling: float = 0.0,
        lean: float = 0.0,
        peek: float = 0.0,
        halted: float = 0.0,
        still: bool = False;
    def begin(stage: Stage, at: tuple[float, float, float]);
    def tick(stage: Stage, pad: Pad);
    def body -> Runner;
    def middle -> tuple[float, float, float];
    def bounds -> tuple[float, float, float, float];
    def harmed(stage: Stage, from_x: float, sent: bool = False) -> bool;
    def landed(stage: Stage, id: str, hard: bool = False);
    def _move(stage: Stage, pad: Pad);
    def _swim(stage: Stage, pad: Pad);
    def _strike(stage: Stage, pad: Pad);
    def _heal(stage: Stage, pad: Pad);
    def _pose(stage: Stage);
    def _burn(stage: Stage);
    def _puff(
        stage: Stage, name: str, at: tuple[float, float, float], turn: float = 0.0
    );
}
