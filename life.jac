"""What lives here and means no harm."""
import math;
import from jacgame.game { Stage }

obj Being {
    has id: str,
        kind: str,
        roam: float,
        home: tuple[float, float, float],
        at: tuple[float, float],
        speed: tuple[float, float] = (0.0, 0.0),
        clock: float = 0.0,
        scared: float = 0.0;
}

obj Life {
    has hero: Hero,
        beings: list[Being] = [];
    def begin(stage: Stage);
    def tick(stage: Stage);
}
