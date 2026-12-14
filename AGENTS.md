# AGENTS.md

Godot 4.7.2 2D game, GDScript only. Main scene is `Scenes/main.tscn` (referenced by UID in `project.godot`). No build step, no tests, no CI, no addons.

## Verify changes

Engine binary on this machine (use the `_console.exe` so `print()`/errors show):

```powershell
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --check-only --script res://Scenes/hearts.gd
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://kurungan_raib.tscn --quit-after 30
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path .   # play for real, needs a display
```

The scene variant catches runtime-only errors (missing animations, bad node paths) that `--check-only` cannot. That is the whole test strategy.

## Architecture

- `player.tscn` + `Assets/Characters/player/player.gd`: player node group is `player`; five skills are gated by `unlocked_skills` (press `U` to unlock the next one for testing).
- Attack damage travels as hitbox metadata: `punch_hitbox.set_meta("damage", 25)` in player `_ready()`. Receivers (`gorilla.gd`, `kurungan_raib.gd`) ignore damage from anything not in group `player_attack`.
- `gorilla.tscn` turns from dark to purified at 0 HP and unlocks `pukulan_berdentum`. `kurungan_raib.tscn` and `bola_energi.tscn` are **not** instanced in `main.tscn`; run them standalone.
- UI scripts (`Scenes/hearts.gd`, `skill_bar.gd`, `game_over_panel.gd`) get the player via hardcoded `get_node("../../Player")`, so they must stay exactly two levels below `Main`.
- In `main.tscn` the Gorilla instance is parented under `CanvasLayer/SkillBar` (outside the ground node, unaffected by any camera).

## Conventions

- Domain names are Indonesian (`tameng_transparan`, `petir_biru`, `kurungan`); functions/variables are English. Comments and `print()` text are Indonesian.
- A skill key must agree in four places: `unlocked_skills` in `player.gd`, `skill_icons` in `Scenes/skill_bar.gd`, the `Assets/Effect/skills/<key>/` folder, and its `skill_<x>` input action in `project.godot`.
- Animation names are case-sensitive and follow the sprite frame prefixes (`walk_0..5` → `"walk"`). Check the `SpriteFrames` in the `.tscn` before calling `play()`: `CageSprite` has `"Kurungan"`/`"Hancur"` while `kurungan_raib.gd` plays lowercase, so that scene already errors at runtime.
- Scenes are UID-based (`uid://`, node `unique_id`). Edit them in the Godot editor rather than by hand; keep `.gd.uid` files (`.godot/` is gitignored).

## Gotchas

- Input action is `Move_up` with a capital M; the other movement actions are lowercase (`move_down`, `move_left`, `move_right`).
- `Assets/` is currently untracked in git — that includes `player.gd` and every sprite. A commit without `git add Assets` loses the game.
