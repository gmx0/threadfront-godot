# Threadfront
An original small 2D Godot 4.8 real-time strategy prototype contrasting map-level standing orders with a rival assigning each squad individually. Inspired by the abstract persistent command idea in Line War; no third-party game code/assets or music.

## Play
Open project.godot in Godot 4.8 and run F6/F5 (main scene). Start paused. Drag from left depot to a relay. Press Space or Play. Every five seconds both depots produce one identical squad; a standing route dispatches future idle squads automatically. The rival assigns each squad separately 0.6s after production. Both travel for 2.6s; the wave settles at 4.4s. The active gold relay is worth two points and rotates every two waves; other relays are worth one. Squads on the same relay neutralize each other. First side to have at least eight points with a lead wins. Draw a new line to change future assignments; accepted squads finish their current transit. Cancel (C) clears standing orders without cancelling transit. Idle squads can take a new route if there's still time to reach a relay. Space pauses; R resets everything. Use gold on the first two waves, centre for the next two, etc. The rival strategy is deliberately deterministic: centre, south, north, south, north, centre.

## Run exports
Linux: unzip and run threadfront.x86_64. Web: unzip and serve complete folder over local HTTP, e.g. python3 -m http.server 8000, then open localhost:8000. No public hosting required. Browser keyboard and mouse; no mobile/native Windows testing claimed.

## Verification
Run `godot --headless --path . --script tools/viewport_test.gd` for deterministic viewport input regression. Includes persistent route, two inheriting waves, redraw preserving transit, cancel, rival explicit assignment, pause, scoring, loss and restart. Original vector visuals drawn with Godot built-in primitives. Engine and bundled third-party notices: GODOT_NOTICES.txt.
