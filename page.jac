"""Open the game in a page: the desktop's program, compiled to WebAssembly."""
import from jacgame.player { play }
import "./game.css";

with entry {
    await play(window, "web", document.getElementById("root"));
}
