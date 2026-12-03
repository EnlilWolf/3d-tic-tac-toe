# 3D Tic Tac Toe

A 3x3x3 tic tac toe game built with Three.js. Play against a CPU (Easy, Medium or Hard) or a friend, with hover and last-move highlights, glowing winning marks and a scoreboard.

**Play:** https://enlilwolf.github.io/3d-tic-tac-toe/

Drag to rotate, scroll or pinch to zoom, click or tap a dot to place your mark.

## How it was made
- `build.ps1` asks an OpenRouter model for the game from the VS Code terminal.
- `index.original.html` is the first version, written by `nvidia/nemotron-3.5-super-vl:free`.
- `index.html` is the playable version: Claude fixed bugs in the original, added the CPU opponent and made the later improvements.