"""The Snuffer, who put the kingdom's lights out."""
import math;
import from jacgame.game { Stage }
import from jacgame.motion { Animator }
import from jacgame.painted { Dye, Sprite }
import from jacgame.objects { Lamp }
import from jacgame.scene { SheetRef }

glob LIFE: int = 38;

obj Boss {
    has tale: Tale,
        hero: Hero,
        foes: Foes,
        id: str = "",
        left: float = 0.0,
        right: float = 0.0,
        gates: str = "",
        at: tuple[float, float] = (0.0, 0.0),
        ground: float = 0.0,
        way: float = -1.0,
        health: int = LIFE,
        awake: bool = False,
        woken: float = 0.0,
        mood: str = "still",
        spell: float = 0.0,
        count: int = 0,
        flash: float = 0.0,
        gone: float = 0.0,
        fallen: float = 0.0,
        falls: list[tuple[float, float]] = [],
        hits: int = 0;
    def begin(stage: Stage, id: str, left: float, right: float, gates: str);
    def tick(stage: Stage);
    def angry -> bool;
    def gloom -> float;
    def _choose(stage: Stage);
    def _wound(stage: Stage);
    def _wave(stage: Stage, x: float);
    def _pose(stage: Stage);
}
