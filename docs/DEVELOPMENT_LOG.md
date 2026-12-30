# Development Log

## 2026-12-29 - Phase 1 Task 4: Weapon Switching and Inventory Foundation

### Implemented

- Added pistol, assault-rifle, and knife WeaponDefinition resources.
- Extended WeaponDefinition with category, ammunition type, firing mode, icon, weapon range, projectile speed, and melee configuration.
- Added WeaponInventory with exactly three primary/secondary/melee slots, independent runtime instances, slot replacement, compatible reserve transfer, and reload cancellation on switch.
- Added persistent weapon-slot HUD buttons and a shared pickup interaction button.
- Added world WeaponPickup scenes and player proximity collection.
- Added knife melee handling with aim-relative arc/range and wall ray blocking.
- Added enemy-assigned pistol/rifle runtimes, pistol semi-auto/rifle automatic AI firing, reload decisions, independent ammo, and guaranteed weapon drops.
- Preserved existing projectile ricochet, friendly fire, combat feedback, health/death, and restart behavior.

### Files Created

- `resources/weapons/assault_rifle.tres`
- `resources/weapons/knife.tres`
- `scripts/weapons/weapon_inventory.gd`
- `scripts/weapons/weapon_pickup.gd`
- `scenes/weapons/weapon_pickup.tscn`
- `scripts/ui/weapon_inventory_hud.gd`
- `scenes/ui/weapon_inventory_hud.tscn`
- `tests/weapon_inventory_test.gd`
- `tests/weapon_inventory_test.tscn`
- `tests/melee_target.gd`

### Files Modified

- `scripts/weapons/weapon_definition.gd`
- `scripts/weapons/weapon_runtime.gd`
- `resources/weapons/sidearm.tres`
- `scripts/player/player.gd`
- `scenes/player/player.tscn`
- `scripts/enemies/enemy.gd`
- `scripts/main/main.gd`
- `scenes/main/main.tscn`
- `scripts/ui/ammo_hud.gd`
- `project.godot`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Automated Verification

- Godot 4.8 headless import/parser: exited 0.
- Weapon inventory suite: **10/10 passed**.
- Weapon runtime suite: **18/18 passed**.
- Ammo HUD suite: **5/5 passed**.
- Projectile regressions: **13/13 passed**.
- Combat-feedback regressions: **6/6 passed**.
- Main scene startup: exited 0 after 300 frames.
- `git diff --check`: passed.

Manual switching, pickup interaction, enemy weapon behavior, knife gameplay feel, and mobile touch controls remain unverified.

## 2026-12-29 - Phase 1 Task 3: Weapon Reload and Firing Edge-Case Hardening

### Investigation and Confirmed Issue

- The player stopped its own physics processing on death, but the child `WeaponRuntime` continued processing. A reload already in progress therefore completed after death, transferring ammunition and emitting `reload_completed`; the HUD also remained in its reload state until that completion.
- Reproduced by firing once, beginning a reload, killing the player, and advancing the weapon runtime by the reload duration. Before the fix, ammunition changed after death.
- Repeated reload requests, empty-magazine fire blocking, reload transfer bounds, and cadence accounting were already enforced by the runtime. Expanded tests now protect those behaviors.

### Fixes

- Added `WeaponRuntime.cancel_reload()`, which clears active reload state/timing and emits `reload_cancelled` without changing ammunition. `_complete_reload()` now no-ops unless a valid reload is still active, preventing stale/repeated completion calls from transferring ammo.
- Player death cancels an active weapon reload synchronously.
- Ammo HUD listens for `reload_cancelled` and immediately hides its reload indicator.
- Expanded runtime tests for fire requests/projectile creation during reload, repeated reload/completion, no-reserve empty magazines, cadence across reload completion, player-death cancellation, restarted weapon/HUD initialization, and ammunition conservation.

### Files Modified

- `scripts/weapons/weapon_runtime.gd`
- `scripts/player/player.gd`
- `scripts/ui/ammo_hud.gd`
- `tests/weapon_runtime_test.gd`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Automated Verification

- Godot 4.8 headless editor import/parser: exited 0.
- Weapon runtime suite: **18/18 passed**.
- Ammo HUD suite: **5/5 passed**.
- Projectile regressions: **13/13 passed** across six focused test invocations.
- Combat-feedback regressions: **6/6 passed** across six focused test invocations.
- Main scene headless startup: exited 0 after 300 iterations.
- `git diff --check`: passed.
- Automated tests only; no manual gameplay testing was performed.

### Remaining Work

- Manually perform the Phase 1 Task 3 checklist in the README, especially hold-fire during reload and death/restart during reload.
- Phase 1 Task 3 is not ready for final acceptance until manual gameplay checks pass.

## 2026-12-29 - Phase 1 Tactical Foundation: Ammo HUD

### Implemented

- Added a reusable `AmmoHUD` scene positioned at the bottom-right of the viewport, apart from the existing top-left health/wave stack and centered status message.
- The main scene binds the HUD to the player's `WeaponRuntime`. Binding reads current magazine, reserve, and reload state immediately, then listens to `ammo_changed`, `reload_started`, and `reload_completed`.
- The HUD displays magazine/reserve ammunition and a visible `RELOADING...` indicator without managing ammo or issuing weapon actions.
- Added focused tests for initial display, shot updates, zero-ammo display, reload indicator and transfer updates, and fresh-run initialization.

### Files Created

- `scripts/ui/ammo_hud.gd`
- `scenes/ui/ammo_hud.tscn`
- `tests/ammo_hud_test.gd`
- `tests/ammo_hud_test.tscn`

### Files Modified

- `scripts/main/main.gd`
- `scenes/main/main.tscn`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Verification

- Godot 4.8 headless editor import: exited 0.
- Ammo HUD automated tests: **5/5 passed** (initial state, firing update, empty magazine, reload display/transfer, new-run initialization, and main-scene runtime binding).
- Weapon runtime regression suite: **10/10 passed**.
- Existing projectile and combat-feedback test cases: each invocation exited 0.
- Main scene headless startup for 120 frames: exited 0.
- `git diff --check`: passed.
- Manual in-game visual and gameplay verification has not been performed.

### Remaining Work

- Manually inspect HUD placement/readability, firing updates to zero, reload indicator visibility, ammo transfer, and HUD reset after defeat/restart.
- No reload cancellation exists in `WeaponRuntime`; HUD responds to the current start/completion lifecycle.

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

## 2026-12-28 - Phase 2 Task 2 Manual-Test Follow-up

### Investigation Findings

- The projectile wall-collision path already created a `WALL_IMPACT` effect at `KinematicCollision2D.get_position()` before performing the existing ricochet. The effect call, type, and contact position were correct; the observed problem was not a missing call. The generic effect was too small/brief and had no explicit foreground draw order, so its readability was strengthened.
- The main-scene wave loop has no maximum-wave setting or three-wave branch. Enemy deaths decrement the active count synchronously; after it reaches zero, the loop increments the wave and schedules the next spawn after a two-second break. The current behavior is uncapped wave survival, not a three-wave run with a missing victory screen.
- The user-reported Wave 3 stall was not reproduced in the automated test; Waves 1, 2, and 3 correctly lead to Wave 4. The two-second empty-arena delay is present. Manual confirmation after waiting through that delay is still needed.

### Changes

- Made the wall impact a larger amber ring-and-spark burst, increased its lifetime to 0.36 seconds, and set the effect root to top-level with Z index 20.
- Parent impact effects before assigning global position in projectile, player, and enemy code, avoiding inherited transform placement errors.
- Expanded projectile regressions to check the wall effect type, exact wall contact point, draw order, cleanup, repeated collisions, and preserved bounce/speed state.
- Added a deterministic progression regression covering completion of Waves 1-3 and the scaled 11-enemy Wave 4.
- Corrected test timing/setup assertions uncovered during execution; no wave-manager gameplay code needed modification.

### Files Modified

- `scripts/effects/combat_effect.gd`
- `scenes/effects/combat_effect.tscn`
- `scripts/projectiles/projectile.gd`
- `scripts/enemies/enemy.gd`
- `scripts/player/player.gd`
- `tests/projectile_combat_test.gd`
- `tests/combat_feedback_test.gd`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Automated Verification

- Godot 4.8 headless project import: passed.
- Main scene headless startup for 120 iterations: exited successfully.
- Projectile regressions: ricochet and wall effect placement/cleanup (5/5 assertions), repeated wall impacts (2/2), ricochet exhaustion (1/1), enemy damage/effect (2/2), owner immunity (1/1), and reflected owner damage (2/2) passed.
- Combat-feedback regressions: repeated enemy flash (1/1), player damage feedback (1/1), impact cleanup (1/1), enemy death/wave tracking (1/1), and Wave 1-4 progression (1/1) passed.
- No graphical in-game verification was performed. These automated checks establish effect creation, placement, draw-order metadata, and cleanup, not perceived visual readability.

### Remaining Work

- Manually re-test wall impact visibility and repeated hits, including that bounce direction/speed/count remain unaffected.
- Defeat Waves 1-3 in the main scene and wait through each two-second break to confirm Wave 4 appears.
- Re-test other Task 2 combat visuals in-game. Task 2 and Phase 2 remain incomplete pending manual verification.

## 2026-12-28 - Wave Progression and Defeat/Restart Investigation

### Findings

- The wave manager has no three-wave cap. It increments the wave after the synchronous enemy-death count reaches zero and starts the next wave after its two-second process-timer break.
- Enemy death is guarded by `is_dead`; it creates the death effect, emits `died`, then queues the enemy for removal. The manager's counter updates during signal emission. The radial effect is a separate node and has no wait or callback that could hold wave progression.
- The user clarified that the reported empty-arena state showed `CELL DESTROYED`. The main scene intentionally disables its own `_process` on player death, so the wave timer stops in the defeat state; this is not evidence of a Wave 3 limit.
- The restart handler remains in `_unhandled_input` and reloads the current scene when R is pressed after health reaches zero. The user reports that this now starts a fresh, full-health Wave 1 run. No restart failure was reproduced from the clarified observation.
- The existing Wave 1-4 regression manually invokes the main scene's `_process` with simulated delta values. It verifies transition logic, not real elapsed-time scheduling, and should not be presented as a runtime timer test.

### Changes

- Added a focused `player_death` regression for once-only death signaling, disabled player physics, defeat text, and stopped wave processing.
- Updated the README and architecture notes to distinguish player defeat from an alive player stranded in an empty arena.
- No production gameplay scripts were changed because the clarified behavior matches the implemented defeat/restart and wave-stop flow.

### Verification

- Godot 4.8 `--check-only` for the updated feedback test script: exit code 0.
- The focused runtime test launch returned without assertion output in this CLI session; it is inconclusive and is not counted as passed.
- User clarification (not a test performed by the assistant): defeat text appears, and R results in a fresh run.
- No manual gameplay test was performed by the assistant. The real two-second wave timer remains unverified in this session.

### Remaining Work

- Manually survive Waves 1-3 and confirm each two-second break starts the next wave while the player remains alive.
- Confirm defeat stops the wave loop and R restarts with full health at Wave 1.
- If an empty arena occurs without `CELL DESTROYED`, capture the exact HUD/status text and Godot debugger output to continue isolating the unconfirmed case.
- Phase 2 Task 2 remains incomplete pending its required manual visual verification.

## 2026-12-29 - Phase 1 Tactical Foundation Task 1: Sidearm Runtime

### Implemented

- Added a `WeaponDefinition` Resource script and a configured sidearm resource with 25 damage, a 0.25-second fire interval, 12-round magazine, 48 reserve rounds, and 1.5-second reload duration.
- Added an input-independent `WeaponRuntime` node that owns ammunition, cadence, reload state, fire/reload request validation, and weapon/ammunition/reload signals.
- Integrated the runtime as a child of the player. Holding shoot continues to request shots at physics cadence; the runtime enforces weapon cadence. The player spawns the configured existing projectile and applies configured damage.
- Added a physical R-key `reload` input action. It reloads while alive; the existing main-scene R handler continues to restart after defeat.
- Added focused runtime tests covering initial state, firing, cadence, empty magazines, reload timing and blocking, full/empty reload restrictions, partial reserve transfers, signal payloads, ammunition conservation, and player projectile integration.

### Files Created

- `scripts/weapons/weapon_definition.gd`
- `scripts/weapons/weapon_runtime.gd`
- `resources/weapons/sidearm.tres`
- `tests/weapon_runtime_test.gd`
- `tests/weapon_runtime_test.tscn`

### Files Modified

- `scripts/player/player.gd`
- `scenes/player/player.tscn`
- `project.godot`
- `README.md`
- `docs/ARCHITECTURE.md`
- `docs/DEVELOPMENT_LOG.md`

### Automated Verification

- Godot 4.8 headless editor import: exited 0; new script classes were registered and the sidearm Resource loaded.
- Weapon runtime acceptance suite: **10/10 checks passed**.
- Existing projectile regressions: ricochet 5/5, repeated wall impacts 2/2, exhaustion 1/1, enemy damage 2/2, owner immunity 1/1, reflected owner damage 2/2.
- Existing combat-feedback regressions: repeated enemy hit 1/1, player damage 1/1, player defeat 1/1, effect cleanup 1/1, enemy death tracking 1/1, wave progression 1/1.
- Main scene headless startup for 120 frames: exited 0.
- `git diff --check`: passed.
- No manual gameplay testing was performed. Automated checks do not establish player-perceived firing cadence or reload feel.

### Remaining Work

- Manually verify held-fire cadence, empty-magazine behavior, reload duration/transfer, player movement/aim/shoot integration, and R restart after defeat.
- There is no ammo HUD or weapon switching yet.
- Recommended next small task after manual acceptance: display magazine/reserve values by subscribing to `ammo_changed`.
