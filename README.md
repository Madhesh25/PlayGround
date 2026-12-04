# Wayfinder Valley

A self-contained Godot 4.x third-person open-world adventure prototype. The town, buildings, forest, hills, props, player and vehicle are generated from GDScript at runtime, so the project has no external asset dependencies and can be opened immediately in Godot 4.2+.

## Run

1. Install Godot 4.2 or newer.
2. Open this folder (the one containing `project.godot`) in Godot and press **F6/F5** or the Play button.
3. Choose **New Journey**. **Continue** loads the last saved location and mission state.

The current environment does not have the Godot editor/runtime installed, so a native engine run/export was not possible here. The project is arranged for standard Godot import and uses the Compatibility renderer for broad Windows/Android support.

## Play

- **WASD / arrows** move, **mouse** orbit camera, **Shift** sprint, **Space** jump, **Ctrl** crouch.
- **E** speak to nearby characters, collect nearby signal stones, or enter/exit the Valley Runner car.
- **F** defensive pulse (non-violent ability; consumes stamina), **M** map hint, **R** toggle rain, **Esc** pause.
- Touchscreen builds show a movement pad, camera swipe, and touch action buttons.
- Find **Mara** at the north overlook, gather the three glowing signal stones in the valley, then return to her. Progress and position save to `user://wayfinder_save.cfg`.

## Included prototype systems

- A broad valley map with a compact town, enterable-by-walking street-level layout, village, park, roads, forest, mountain rim, day/night lighting, fog, and toggleable rain.
- Third-person character movement, orbit camera, sprint/stamina, health, jump, crouch, defensive pulse and mobile controls.
- Roaming ambient NPCs, quest-giver dialogue, a three-part objective, collectible signal stones, HUD/minimap, checkpoint-style save/load.
- A simple drivable car with keyboard steering and entry/exit.
- Main menu, continue/new game, pause, basic graphics-quality cycling and audio master level hook.
- `export_presets.cfg` includes Windows Desktop and Android presets. Install matching Godot export templates; Android export additionally needs Android SDK/JDK setup and signing configuration in Godot.

## Project layout

- `project.godot` — project and Compatibility renderer settings.
- `scenes/main.tscn` — game entry scene.
- `scripts/main.gd` — procedural valley, quest logic, day/weather, save/load, vehicle and input setup.
- `scripts/player.gd` — reusable CharacterBody3D controller and camera.
- `scripts/game_ui.gd` — title, HUD, pause, settings and touch controls.
- `export_presets.cfg` — Windows and Android export targets.

## Performance notes

The foliage canopy/trunks use MultiMesh instances; geometry uses simple meshes/materials and a small collision footprint; shadows are directional and configurable. For mid-range Android, select **Low** in the title/settings panel to reduce shadow distance and disable shadows. The prototype targets a compact stylized world rather than photorealistic imported assets; traffic, pedestrians, interiors, authored animation/audio, and deeper customization are intentionally light/incremental features, not a finished AAA production.
