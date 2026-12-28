"""The kingdoms: their light, their air, their music and their names."""
import from jacgame.deferred { Look }
import from jacgame.paints { Mood }

obj Place {
    has title: str,
        under: str,
        music: str,
        mood: Mood,
        look: Look;
}

glob PLACES: dict[str, Place] = {
    "root": Place(
        "Rootfall",
        "where the old trees hold up the dark",
        "music/root",
        Mood(
            (0.50, 0.62, 0.72),
            (0.50, 0.95, 0.85),
            1.25,
            0.35,
            (0.10, 0.27, 0.33),
            0.028,
            13.5,
            1.0,
        ),
        Look(bloom=0.10, vignette=0.32, contrast=1.05, saturation=1.06, sharpen=0.2),
    ),
    "drown": Place(
        "The Drowned Choir",
        "where the bells still ring below",
        "music/drown",
        Mood(
            (0.42, 0.50, 0.86),
            (0.45, 0.65, 1.15),
            1.5,
            0.4,
            (0.07, 0.13, 0.36),
            0.034,
            13.5,
            0.5,
        ),
        Look(bloom=0.12, vignette=0.40, contrast=1.05, saturation=1.08, sharpen=0.2),
    ),
    "kiln": Place(
        "The Kiln",
        "where the last fire is kept",
        "music/kiln",
        Mood(
            (0.50, 0.36, 0.38),
            (1.05, 0.46, 0.18),
            -1.1,
            0.45,
            (0.135, 0.06, 0.115),
            0.034,
            13.5,
            0.7,
        ),
        Look(bloom=0.13, vignette=0.40, contrast=1.06, saturation=1.05, sharpen=0.2),
    ),
    "hall": Place(
        "The Snuffed Hall",
        "",
        "",
        Mood(
            (0.40, 0.36, 0.56),
            (0.60, 0.42, 0.95),
            1.4,
            0.45,
            (0.12, 0.06, 0.20),
            0.034,
            13.5,
            0.6,
        ),
        Look(bloom=0.13, vignette=0.46, contrast=1.08, saturation=1.0, sharpen=0.2),
    ),
    "dawn": Place(
        "Morning",
        "",
        "music/dawn",
        Mood(
            (1.0, 0.92, 0.82),
            (1.5, 1.15, 0.7),
            1.1,
            0.3,
            (0.98, 0.66, 0.44),
            0.012,
            13.5,
            1.0,
        ),
        Look(bloom=0.16, vignette=0.2, contrast=1.02, saturation=1.1, sharpen=0.2),
    ),
};
