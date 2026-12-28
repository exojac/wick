"""What an entity can be in this game, beside the engine's own components."""
import from jacgame.scene { Component }

node Foe(Component) {
    has kind: str = "mite",
        roam: float = 4.0;
}

sem Foe.kind = "mite, moth, bulb, acolyte, chime or cinder.";
sem Foe.roam = "How far from where it stands it goes when it sees nobody.";

node Ember(Component) {
    has worth: int = 1;
}

node Jar(Component) {
    has embers: int = 3;
}

node Gift(Component) {
    has skill: str = "",
        title: str = "",
        words: str = "";
}

sem Gift.skill = "What Wick can do from then on: draft, drip or updraft. Empty is a "
    "flame more.";

node Perch(Component) {
    has land: str = "";
}

node Thorn(Component) {
    has wide: float = 2.0,
        tall: float = 0.8;
}

node Sign(Component) {
    has words: str = "",
        reach: float = 3.0;
}

node Gate(Component) {
    has opens: str = "",
        tall: float = 3.0;
}

sem Gate.opens = "What opens it: foe ids, a comma between them, or a skill.";

node Land(Component) {
    has name: str = "root",
        wide: float = 40.0,
        tall: float = 20.0;
}

node Tyrant(Component) {
    has left: float = -10.0,
        right: float = 10.0,
        gates: str = "";
}

node Frame(Component) {
    has wide: float = 40.0,
        tall: float = 14.0,
        away: float = 0.0;
}

sem Frame.away = "How far the camera stands while Wick is in it. 0 is as usual.";

node Back(Component) {
    has land: str = "root";
}

sem Back.land = "It is seen only from that kingdom.";

node Critter(Component) {
    has kind: str = "flutter",
        roam: float = 3.0;
}

sem Critter.kind = "flutter, which flies off as Wick comes, or eel, which circles.";
