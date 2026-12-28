# Wick

A small candle carries its light down into a kingdom that put its own out: a painted 2D game of running, leaping and
striking, made with [exojac](https://github.com/exojac) and its game engine, JacGame.

```sh
exojac dev Wick      # in a WebGPU browser
exojac dev window    # in a window of its own
exojac test          # a bot carries the light from the first step to the last
```

| Key | Controller | Does |
|---|---|---|
| **A**, **D** | Left stick | Walk |
| **Space** | A | Leap. Hold it to go higher, and press it with **S** to drop through a plank |
| **J** or a click | X | Strike. With **W** above, and with **S** below while in the air |
| **K** or **Shift** | RB | Dash, once it is found |
| **L** or **Q** | B | Hold to mend, with wax |
| **E** | Y | Rest where the light is kept |
| **M** or **Tab** | View | The way so far |
| **P**, **F** | Menu | Pause, fill the screen |

## What is where

| Place | Holds |
|---|---|
| `world.scene` | Everything that stands in the world. Edit it in JacGame Studio |
| `assets/` | Pictures, puppets, sheets of frames, effects, sounds and music |
| `hero`, `foes`, `boss`, `finds`, `life` | Everyone and everything that moves |
| `lands`, `looks` | The light and music of each kingdom, and two looks of the game's own |
| `menus`, `screen` | The opening, the map and what is drawn over the picture |
| `rules` | The game, a step at a time |
| `art/` | The Python that painted every picture, wrote every sound but the scores, and laid the world out |

`art/world.py` writes `world.scene` anew. Once the scene is edited by hand, leave that script alone.

The font is Cinzel, by the Cinzel Project Authors, under the SIL Open Font License (`assets/fonts/Cinzel-OFL.txt`).
