"""Wick: a small candle carries its light down into a kingdom that put its own out."""
import from jacgame.game { Game }
import from jacgame.level { Level }
import from jacgame.scene { schema }

glob world: Level = Level(
    "world.scene",
    kinds=[
        schema[Foe](),
        schema[Ember](),
        schema[Jar](),
        schema[Gift](),
        schema[Perch](),
        schema[Thorn](),
        schema[Sign](),
        schema[Gate](),
        schema[Land](),
        schema[Tyrant](),
        schema[Frame](),
        schema[Back](),
        schema[Critter](),
    ],
    looks=LOOKS,
);

with entry:__main__ {
    Game(Wick(), world, KEYS, "Wick", font="fonts/Cinzel", buttons=BUTTONS).run();
}
