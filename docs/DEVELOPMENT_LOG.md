# Development Log

## 2026-12-26 - Phase 0: Project Investigation

### Features Implemented

- Inspected repository structure and Git state.
- Confirmed there is no Kenney asset directory or downloaded asset pack.
- Confirmed no gameplay scenes or GDScript scripts exist.
- Identified project documentation placeholders.
- Established the project baseline and continuation requirements.
- Added initial project status documentation, permanent agent instructions, architecture notes, and roadmap.

### Files Created

- No new source files.
- `README.md` was populated.
- `AGENTS.md` was populated.
- `docs/ARCHITECTURE.md` was populated.
- `docs/DEVELOPMENT_LOG.md` was populated.
- `docs/GAME_DESIGN.md` was populated.

### Files Modified

- `README.md`
- `AGENTS.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`
- `docs/GAME_DESIGN.md`

### Tests Performed

- Repository-wide file listing.
- Git status and recent history inspection.
- Project configuration inspection.
- Search for GDScript, scene, resource, and asset files.
- Godot executable lookup.

### Test Results

- Git worktree was clean before documentation updates.
- No `.gd`, `.tscn`, or `.tres` gameplay files were found.
- No Kenney asset files were found.
- Godot was not available on PATH.
- `project.godot` features `4.8`, conflicting with the requested `4.4.1` target.

### Known Problems

- Runtime verification unavailable.
- Asset pack unavailable.
- Project version mismatch unresolved.

### Remaining Tasks

- Wait for user approval before major implementation.
- Resolve Godot version configuration.
- Add Kenney assets or an explicitly chosen placeholder strategy.
- Begin the first Playable Foundation milestone.

## 2026-12-26 - Phase 1: Playable Foundation

### Features Implemented

- Added a main game scene and Camera2D.
- Added a reusable player scene with WASD, arrow-key movement, mouse aiming, and mouse shooting.
- Added a projectile scene and basic projectile lifetime/damage behavior.
- Added a virus-style zombie enemy scene with chase movement and contact damage.
- Added player health, invulnerability, defeat, and R-key restart handling.
- Added a simple escalating enemy wave loop.
- Connected the Kenney character, enemy, and weapon PNG assets.
- Added default input actions and set the project main scene.

### Files Created

- `scenes/main/main.tscn`
- `scenes/player/player.tscn`
- `scenes/enemies/enemy.tscn`
- `scenes/projectiles/projectile.tscn`
- `scripts/main/main.gd`
- `scripts/player/player.gd`
- `scripts/enemies/enemy.gd`
- `scripts/projectiles/projectile.gd`

### Files Modified

- `project.godot`
- `README.md`

### Tests Performed

- Repository-wide file inspection.
- Asset path verification against the Kenney asset directory.
- GDScript and scene text review.
- Git diff whitespace validation.

### Test Results

- The original Kenney asset paths did not exist in the worktree.
- The broken texture paths were removed and replaced with generated polygon geometry.
- Git diff whitespace validation passed.
- No Godot executable is available for project import or runtime verification.

### Known Problems

- Runtime behavior remains unverified until Godot 4.4.1 is executed.
- The arena is a dark open field with no wall or boundary gameplay.
- Projectiles do not yet implement ricochet or friendly fire.
- Enemy, projectile, and visual effects are intentionally limited to the foundation.

### Remaining Tasks

- Run the project in Godot 4.4.1.
- Verify movement, aim, shooting, damage, enemy death, waves, and restart.
- Fix any scene, parser, or runtime errors found in Godot.

## 2026-12-26 - Phase 1: Foundation Verification

### Features Verified

- Godot 4.4.1 project import completed without resource or script parse errors.
- The main scene started headlessly for 120 iterations without runtime errors.
- Static inspection confirmed all Kenney texture references were the wrong source paths and removed as resource dependencies.
- Arena boundaries now use StaticBody2D wall shapes.
- Projectile collision uses CharacterBody2D `move_and_collide()` to reduce tunneling risk.
- Enemy death is guarded to emit only once.

### Files Modified

- `scenes/player/player.tscn`
- `scenes/enemies/enemy.tscn`
- `scenes/projectiles/projectile.tscn`
- `scenes/main/main.tscn`
- `scripts/projectiles/projectile.gd`
- `scripts/enemies/enemy.gd`
- `README.md`

### Tests Performed

- Godot 4.4.1 `--headless --import --path <project>` resource import.
- Godot 4.4.1 `--headless --path <project> --quit-after 120` main-scene runtime startup.
- Static review of scene resources and collision layers.

### Test Results

- Resource/script import: passed.
- Main scene startup: passed for 120 iterations.
- Missing texture references: confirmed and removed.
- Gameplay interaction testing: not performed.

### Known Problems

- Kenney source textures are absent from the current worktree.
- Manual movement, aiming, shooting, damage, waves, death, and restart behavior remain unverified.

## 2026-12-26 - Phase 1: Kenney Asset Organization

### Features Implemented

- Created repository-local asset folders for characters, enemies, and projectiles.
- Copied only three runtime assets required by the foundation scenes.
- Copied the Kenney license/attribution text.
- Updated player, enemy, and projectile scenes to use `res://assets/...` resources.
- Removed the remaining dependency on the external Kenney pack.

### Asset Files Added

- `assets/characters/survivor1_gun.png`
- `assets/enemies/zoimbie1_gun.png`
- `assets/projectiles/weapon_gun.png`
- `assets/KENNEY_LICENSE.txt`

### Files Modified

- `scenes/player/player.tscn`
- `scenes/enemies/enemy.tscn`
- `scenes/projectiles/projectile.tscn`
- `README.md`

### Assets Intentionally Excluded

- The complete Kenney pack
- Unused character variants
- Tiles and environments
- Other weapons and projectiles
- Spritesheets, vector sources, thumbnails, and database files

### Tests Performed

- Godot 4.4.1 headless resource import.
- Godot 4.4.1 main-scene startup for 120 iterations.
- Static scan for resource references and missing `res://assets` files.

### Test Results

- Resource import passed without missing-resource or script parse errors.
- Main scene started headlessly without runtime errors.
- All runtime asset references resolve inside the repository.

## 2026-12-26 - Movement Input Verification Follow-up

### Findings

- User testing reported that player movement did not pass.
- Inspection found the left-arrow action mapped to physical keycode `4194311` (Insert) instead of Godot's `KEY_LEFT` (`4194319`).
- WASD actions had logical key bindings. Converted movement actions to physical key bindings so WASD positions remain consistent across keyboard layouts.

### Changes

- Updated all movement actions to physical-key events while retaining WASD and arrow controls.
- Corrected the left-arrow physical keycode.

### Verification

- Godot 4.8 input-map inspection confirmed the action resources load.
- Synthetic W and Up inputs moved the player in the expected upward direction before the correction.
- Manual keyboard verification after this correction is still required.

### Remaining Tasks

- Perform manual gameplay verification.
- Add assets only when future scenes or mechanics reference them.

## 2026-12-26 - Godot 4.8 Compatibility Update

### Features Implemented

- Established Godot 4.8 as the official project feature version.
- Updated permanent development instructions to specify Godot 4.8.
- Updated project documentation for the 4.8 development environment.
- Tightened the projectile instance type to match the `CharacterBody2D` scene.

### Files Modified

- `project.godot`
- `scripts/player/player.gd`
- `README.md`
- `AGENTS.md`
- `docs/DEVELOPMENT_LOG.md`

### Compatibility Findings

- The existing GDScript APIs used by the foundation are accepted by Godot 4.8.
- `move_and_collide()`, `move_and_slide()`, `get_slide_collision()`, `Input.get_vector()`, signals, resources, and timers remain valid.
- The previous projectile variable was declared as `Area2D` even though the scene is `CharacterBody2D`; this was corrected to avoid a type mismatch.
- No deprecated settings or APIs were identified in the project configuration or scripts.

### Tests Performed

- Godot 4.8 headless resource import.
- Godot 4.8 main-scene startup for 120 iterations.
- GDScript and scene loading through the Godot 4.8 engine.
- Static review of input mappings, collision layers, rendering, and resource references.

### Test Results

- Godot 4.8 project import: passed.
- Main scene startup: passed for 120 iterations.
- Project and scene resource references: passed.
- Manual gameplay behavior: not yet performed.

## 2026-12-26 - Phase 2 Task 1: Ricochet Projectiles and Friendly Fire

### Features Implemented

- Added an exported maximum ricochet count, initialized per projectile.
- Reflected projectiles using the wall collision normal while retaining configured speed.
- Made the projectile disappear on the next wall collision when no ricochets remain.
- Added the `arena_walls` group to all four arena boundaries.
- Expanded the projectile mask to include player, enemy, and wall layers.
- Prevented damage to the original shooter before the first ricochet; removed the shooter collision exception after a successful bounce.
- Added per-projectile hit-target tracking; projectiles are consumed on their first non-wall contact.
- Added a focused Godot test scene with selectable physics cases.

### Files Modified

- `scripts/projectiles/projectile.gd`
- `scenes/projectiles/projectile.tscn`
- `scenes/main/main.tscn`
- `tests/projectile_combat_test.gd`
- `tests/projectile_combat_test.tscn`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Automated Tests Performed

Each case was launched separately with Godot 4.8:

- `ricochet`: reflection, remaining-count decrement, and speed preservation.
- `exhaustion`: projectile removed on the next wall after its count reached zero.
- `enemy_damage`: enemy health reduced once and projectile consumed.
- `owner_immunity`: original shooter not damaged before a ricochet.
- `owner_reflection`: reflected projectile damaged its original shooter.

### Automated Test Results

- All five focused physics cases passed.
- Manual gameplay verification of Task 1 has not been performed.
- Full Phase 2 is not complete.

### Remaining Tasks

- Manually verify ricochet and friendly-fire behavior in the Godot 4.8 main scene.
- Proceed to the next Phase 2 task only after review/manual testing.

## 2026-12-26 - Phase 2 Task 1 Manual Verification Update

- User reported all 10 manual gameplay checks for ricochet projectiles and friendly fire passed.
- Task 1 is considered manually verified; Phase 2 remains in progress.

## 2026-12-26 - Phase 2 Task 2: Combat Feedback

### Features Implemented

- Added an enemy hit-flash tween that cancels/restarts on repeated hits and restores the captured original sprite modulation.
- Added player damage flash and a brief red player-hit effect without changing movement, aiming, or firing state.
- Added procedural, self-cleaning wall, enemy, and player projectile impact effects.
- Added a short radial enemy death effect before removal; the existing synchronous death signal continues to update wave counts.
- Added focused feedback tests for repeated enemy hits, player damage/movement preservation, effect cleanup, and enemy death/wave progression.
- Extended projectile tests to assert that wall, enemy, and player collisions create the matching effects.

### Files Created

- `scripts/effects/combat_effect.gd`
- `scenes/effects/combat_effect.tscn`
- `tests/combat_feedback_test.gd`
- `tests/combat_feedback_test.tscn`

### Files Modified

- `scripts/enemies/enemy.gd`
- `scripts/player/player.gd`
- `scripts/projectiles/projectile.gd`
- `scenes/player/player.tscn`
- `tests/projectile_combat_test.gd`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Automated Verification

- Godot 4.8 headless import and GDScript parsing passed.
- Main scene startup passed.
- Existing projectile tests passed for ricochet, exhaustion, enemy damage, owner immunity, and reflected owner damage; collision effect assertions were added.
- Feedback tests passed for repeated enemy hit flash restoration, player hit flash with preserved movement/health behavior, effect cleanup scheduling, and enemy death effect/wave decrement.
- Manual visual verification of Task 2 has not been performed.
- Task 1 is manually verified based on the user's report of 10 passing gameplay checks.
- Phase 2 is not complete.

### Remaining Tasks

- Manually inspect hit-flash timing, player damage feedback, impact types/lifetime, and death feedback in-game.
- Continue with the next Phase 2 task only after review/testing.
