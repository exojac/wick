"""What is drawn over the picture: the flames left, words, names and the dark."""
import math;
import from jacgame.hud { Panel }

obj Screen {
    has tale: Tale,
        shown: int = 5,
        since: float = 9.0,
        wax: float = 0.0,
        counted: float = 0.0,
        fresh: float = 9.0;
    def draw(panel: Panel, near: str, ask: bool, boss: float, begun: float);
    def _title(panel: Panel, s: float);
    def _words(panel: Panel, s: float, said: str);
}

def tone(color: int, alpha: float) -> int;
