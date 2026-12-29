# Wick

A small candle carries its light down into a kingdom that put its own out.

![Wick in Rootfall, where the game begins](media/rootfall.jpg)

| | |
|---|---|
| ![Resting in the Drowned Choir](media/drowned-choir.jpg) | ![Resting in the Kiln, with a cinder close by](media/kiln.jpg) |

A painted 2D game of running, leaping and striking, written in Jac on JacGame, the game engine that comes with [exojac](https://github.com/exojac/exojac). It runs in a browser with WebGPU, or as a program of its own.

- **One way down, and up again:** Rootfall, the Drowned Choir, the Kiln and the Snuffed Hall, each with its own light, air and music.
- **Three gifts that open the way:** Draft, to dash. Drip, to hold to a wall and leap from it. Updraft, to leap again in the air.
- **Six kinds of the Dimmed to strike,** wax to mend with, and the Snuffer, who put the lights out.
- **Places to rest,** where the light is kept, and a map that fills in as you go.
- **Pictures made by code:** the Python in `art/` painted every picture, wrote every sound but the scores, and laid the world out.
- **A bot that finishes it:** the test carries the light from the first step to the last.

## Play it

You need [exojac](https://github.com/exojac/exojac/releases). Wick is checked with 0.8.10.

```sh
git clone https://github.com/exojac/wick
cd wick
exojac dev Wick      # in a browser with WebGPU, built again at each edit
exojac dev window    # in a window of its own
exojac test          # the bot plays it to the end
```

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Walk | A and D, or the arrows | Left stick |
| Leap. Hold it to go higher, and press it with S to drop through a plank | Space | A |
| Strike. With W above, and with S below while in the air | J or click | X |
| Dash, once it is found | K or Left Shift | Right shoulder or right trigger |
| Mend, with wax. Hold it | L or Q | B |
| Rest | E | Y |
| Map | M or Tab | Back |
| Pause | P | Start |
| Full screen | F | |

## Where things are

| | |
|---|---|
| `world.scene` | Everything that stands in the world. Edit it in JacGame Studio |
| `assets` | Pictures, puppets, sheets of frames, effects, sounds and music |
| `hero.jac`, `foes.jac`, `boss.jac`, `finds.jac`, `life.jac` | Everyone and everything that moves |
| `lands.jac`, `looks.jac` | The light and music of each kingdom, and two looks of the game's own |
| `menus.jac`, `screen.jac` | The opening, the map and what is drawn over the picture |
| `rules.jac` | The game, a step at a time |
| `trial.jac`, `trial.test.jac` | The bot, and the test that plays the game with it |
| `art` | The Python that made the pictures, the sounds and the world. It needs NumPy, SciPy and Pillow |

`art/world.py` writes `world.scene` anew. Once the scene is edited by hand, leave that script alone.

## License

[MIT](LICENSE). The typeface Cinzel is under the SIL Open Font License, in [`assets/fonts/Cinzel-OFL.txt`](assets/fonts/Cinzel-OFL.txt).
