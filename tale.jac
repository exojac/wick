"""What the player has and has done, and the moments the whole game shares."""
import from jacgame.game { Stage }

glob STEP: float = 1.0 / 60.0,
     MOST_WAX: int = 9,
     HEAL: int = 3;

obj Tale {
    has health: int = 5,
        most: int = 5,
        wax: int = 0,
        embers: int = 0,
        skills: set[str] = set(),
        taken: set[str] = set(),
        opened: set[str] = set(),
        seen: set[str] = set(),
        trod: set[str] = set(),
        gifts: int = 0,
        home: str = "",
        won: bool = False,
        title: str = "",
        under: str = "",
        shown: float = 99.0,
        words: str = "",
        worded: float = 0.0,
        dark: float = 1.0,
        going: float = 0.0,
        shake: float = 0.0,
        clock: float = 0.0,
        spent: float = 0.0;
    def read(saved: dict[str, any]);
    def written -> dict[str, any];
    def keep(stage: Stage);
    def announce(title: str, under: str);
    def say(words: str);
    def tick;
}
