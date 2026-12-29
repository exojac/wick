"""Paint, sound and lay out the game. In art/, `exojac run art -- flora` makes one part of it."""
import os;
import sys;

glob PARTS: dict[str, any] = {
    "ground": ground,
    "back": back,
    "flora": flora,
    "props": props,
    "extra": extra,
    "hero": hero,
    "foes": foes,
    "kept": kept,
    "effects": effects,
    "music": music,
    "sound": sound,
    "world": world,
};

def main(asked: list[str]) -> int;

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
