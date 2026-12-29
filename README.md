# CELLULAR: LAST DEFENSE

## Game Overview

CELLULAR: LAST DEFENSE is a planned 2D top-down roguelite shooter set inside a living human body. The player controls an artificially engineered white blood cell and fights viruses, bacteria, parasites, and mutating organisms across biological arenas.

The project uses Godot 4.8 and GDScript.

## Core Mechanics

Planned gameplay includes:

- 8-direction movement, mouse aiming, and shooting
- Player health, invulnerability frames, knockback, and death/restart
- Ricocheting projectiles and configurable friendly-fire behavior
- Modular weapons with projectile, behavior, element, payload, and utility modifiers
- Elemental terrain reactions
- Wave survival and roguelite upgrades
- Enemy archetypes, elites, bosses, and persistent run data

These features are not implemented yet. This document describes the intended project scope.

## Current Development Phase

**Phase 2: Combat Systems**

Phase 1 is complete and all 11 gameplay checks were manually passed. Phase 2 Task 1 (ricochet projectiles and friendly fire) is implemented and manually verified (10 checks, user-reported). Phase 2 Task 2 (combat feedback) is implemented and automated regressions pass, but manual verification is still pending. The recent wall-effect visibility report prompted a more prominent wall burst. Wave survival is uncapped with a two-second break, but wave progression stops when the player is defeated. A prior deterministic test simulated the manager's process/timer steps; it did not verify wall-clock runtime progression.

## Current Project Status

- Godot project file exists.
- Project icon and default import metadata exist.
- Documentation is maintained in `README.md`, `AGENTS.md`, and `docs/`.
- The complete Kenney pack remains outside the repository; only required sprites and its license are included.
- Player, enemy, and projectile scenes use the repository-local Kenney sprites.
- Git worktree contains uncommitted foundation and documentation changes.

## Completed Features

- Initial Godot project shell
- Project documentation structure
- Phase 0 project investigation
- Initial continuation and architecture documentation
- Playable Foundation scene structure
- Player movement, aiming, and shooting
- Virus-style enemy movement and contact damage
- Projectile and enemy damage
- Player health and restart flow
- Basic enemy wave progression
- Phase 1: 11 manual gameplay checks passed (user-reported)
- Phase 2 Task 1: configurable projectile ricochets and friendly fire (10 manual checks passed, user-reported)
- Focused automated tests for wall bounce, bounce exhaustion, enemy damage, owner immunity, and reflected self-damage
- Phase 2 Task 2: enemy/player hit flashes, collision impact effects, and enemy death burst
- Wall impact feedback strengthened with a brighter, larger burst, higher draw order, and longer lifetime
- Automated wave progression verified through Wave 4; no maximum wave is configured

## Features Currently Being Implemented

- Phase 2 Task 2 code and focused automated tests are complete.
- Manual gameplay testing of combat feedback, especially wall-effect visibility, is pending.

## Features Not Yet Implemented

Remaining Phase 2 work includes knockback, hit-stop, screen shake, and any other unimplemented combat-system tasks. Elemental terrain, weapon crafting, progression, menus, persistence, and polish remain unimplemented.

## Known Bugs and Limitations

- Godot 4.8 is the official development version.
- Phase 2 Task 2 has not yet been manually re-tested after the wall-impact readability changes.
- There is no three-wave cap or victory state. The user clarified that the empty arena showed the `CELL DESTROYED` defeat text; player death intentionally stops the main scene's wave processing. The user also reports that pressing R starts a fresh run at full health and Wave 1.
- Real-time wave timer behavior has not been independently automated in this session. The existing deterministic progression case calls the manager's process method directly and should not be treated as a full runtime reproduction.
- Default `icon.svg` is not game-specific art.
- Automated projectile tests are in `tests/projectile_combat_test.tscn`.
- A focused player-death/defeat-state regression is in `tests/combat_feedback_test.tscn` (`--case=player_death`); runtime execution was inconclusive in the current CLI session.

## Current Project Structure

```text
.
|-- .gitignore
|-- AGENTS.md
|-- README.md
|-- icon.svg
|-- project.godot
|-- assets/
|   |-- KENNEY_LICENSE.txt
|   |-- characters/
|   |   `-- survivor1_gun.png
|   |-- enemies/
|   |   `-- zoimbie1_gun.png
|   `-- projectiles/
|       `-- weapon_gun.png
|-- scenes/
|   |-- main/
|   |-- player/
|   |-- enemies/
|   `-- projectiles/
|-- scripts/
|   |-- main/
|   |-- player/
|   |-- enemies/
|   `-- projectiles/
|-- tests/
|   |-- projectile_combat_test.gd
|   |-- projectile_combat_test.tscn
|   |-- combat_feedback_test.gd
|   `-- combat_feedback_test.tscn
|-- scenes/
|   `-- effects/combat_effect.tscn
|-- docs/
|   |-- ARCHITECTURE.md
|   |-- DEVELOPMENT_LOG.md
|   `-- GAME_DESIGN.md
`-- .godot/                 # Generated editor/cache data
```

## Required Assets

Required for the foundation milestone:

- `res://assets/characters/survivor1_gun.png` - player character
- `res://assets/enemies/zoimbie1_gun.png` - enemy character
- `res://assets/projectiles/weapon_gun.png` - projectile visual
- `res://assets/KENNEY_LICENSE.txt` - Kenney asset attribution

All three sprites are copied from the original Kenney Top-Down Shooter pack and are now repository-local.

## Asset Organization

```text
assets/
|-- characters/
|   `-- survivor1_gun.png
|-- enemies/
|   `-- zoimbie1_gun.png
|-- projectiles/
|   `-- weapon_gun.png
`-- KENNEY_LICENSE.txt
```

Assets intentionally excluded:

- Every Kenney sprite not referenced by an existing scene
- All remaining character, tile, and weapon variants
- Spritesheets and XML/SVG/SWF source files
- Thumbnails and DB files

The original asset pack must remain outside the repository. It is not used at runtime.

## Adding the Original Kenney Pack

Obtain the Kenney Top-Down Shooter pack from Kenney separately. Do not copy the complete pack into this repository.

1. Keep the original pack outside the repository, for example `C:\Users\<name>\Documents\kenney_top-down-shooter`.
2. Copy only a required asset to the matching folder under `res://assets/`.
3. Preserve the original filename.
4. Update the scene resource reference with a repository-relative `res://assets/...` path.
5. Record the asset in this section and add it to the development log.

Exact source files currently copied:

- `PNG/Survivor 1/survivor1_gun.png`
- `PNG/Zombie 1/zoimbie1_gun.png`
- `PNG/weapon_gun.png`
- `License.txt`

## Required Godot Editor Setup

1. Install or locate Godot 4.8.
2. Open `project.godot` from the repository root.
3. Confirm the project feature/version setting matches the installed Godot version.
4. Import the repository-local assets automatically through Godot.
5. Add input actions for movement, aim, and shoot if the first implementation milestone requires them.

## Testing Instructions

Run each focused projectile case with Godot 4.8 from the project root:

```text
godot --headless --path . --scene res://tests/projectile_combat_test.tscn -- --case=ricochet
godot --headless --path . --scene res://tests/projectile_combat_test.tscn -- --case=repeated_wall_impacts
godot --headless --path . --scene res://tests/projectile_combat_test.tscn -- --case=exhaustion
godot --headless --path . --scene res://tests/projectile_combat_test.tscn -- --case=enemy_damage
godot --headless --path . --scene res://tests/projectile_combat_test.tscn -- --case=owner_immunity
godot --headless --path . --scene res://tests/projectile_combat_test.tscn -- --case=owner_reflection
godot --headless --path . --scene res://tests/combat_feedback_test.tscn -- --case=repeated_enemy_hits
godot --headless --path . --scene res://tests/combat_feedback_test.tscn -- --case=player_damage
godot --headless --path . --scene res://tests/combat_feedback_test.tscn -- --case=player_death
godot --headless --path . --scene res://tests/combat_feedback_test.tscn -- --case=impact_cleanup
godot --headless --path . --scene res://tests/combat_feedback_test.tscn -- --case=enemy_death
godot --headless --path . --scene res://tests/combat_feedback_test.tscn -- --case=wave_progression
```

For manual play, run the main scene and test the Phase 1 controls, Task 1 ricochet/friendly-fire behavior, and Task 2 combat feedback.

Minimum foundation test:

1. Run the main game scene.
2. Move with WASD and arrow keys.
3. Aim with the mouse.
4. Fire with the primary mouse button.
5. Confirm an enemy can move, receive damage, and die.
6. Confirm player health, wave spawning, and restart behavior.

## How to Run the Project

Run the project with Godot 4.8:

```text
godot --path <repository-root> --editor
```

Or open `project.godot` directly in the Godot editor.

## Next Development Milestone

**Phase 2: Combat Systems**

Task 1 is manually verified. Task 2 is implemented; manually test it before beginning the next combat task.

## Exact Next Tasks

1. Run the main scene in Godot 4.8.
2. Verify enemy hit flash restoration under rapid repeated hits.
3. Verify player damage feedback while moving, aiming, and shooting.
4. Verify visible wall impacts at the collision point, including repeated wall hits, and confirm ricochet behavior is unchanged.
5. Verify enemy/player impacts and the death burst are visible and short-lived.
6. Defeat all enemies in Waves 1, 2, and 3; wait through the two-second inter-wave break and confirm Wave 4 starts.
7. Record manual results before beginning the next Phase 2 task.

## Important Technical Decisions

- Godot 4.8-compatible GDScript is the target.
- Use reusable scenes and modular scripts instead of a monolithic game script.
- Prefer Resources for configurable data once the foundation data model is stable.
- Use signals for communication between independent systems.
- Object pooling should be introduced only after projectile/enemy counts justify it.
- Avoid asset-path assumptions until actual assets are inspected.

## Current Blockers

- Manual verification of Phase 2 Task 2 combat feedback is pending.
- The complete Kenney pack is intentionally excluded; only referenced assets are included locally.

## CONTINUATION GUIDE FOR THE NEXT AI SESSION

- **Current development phase:** Phase 2 - Combat Systems (Task 1 implemented; phase remains in progress)
- **Last completed milestone:** Phase 1 (11 manual checks) and Phase 2 Task 1 (10 manual checks, user-reported); Task 2 automated regressions pass, manual retest pending
- **Current working state:** Wall impact effect readability was strengthened. No production gameplay source was changed in the latest lifecycle investigation. The user clarified that the apparent empty-arena stall coincided with the defeat screen, and reports R starts a fresh Wave 1 run. Task 2 still awaits manual verification.
- **Files modified for the latest investigation:** `tests/combat_feedback_test.gd`, `README.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_LOG.md`
- **Known errors:** No production code error was confirmed. The new player-death regression parsed, but runtime execution did not produce test output in the current CLI session; do not treat it as passed. Real-time wave progression was not verified here.
- **Features that have been verified:** Phase 1: 11 user-reported manual checks; Task 1: 10 user-reported manual checks; Task 2 automated checks: hit flashes, cleanup, impact creation/placement, repeated wall impacts, enemy death/wave tracking, and progression from Wave 1 through Wave 4
- **Required assets:** `survivor1_gun.png`, `zoimbie1_gun.png`, `weapon_gun.png`, and `KENNEY_LICENSE.txt`
- **Asset state:** Runtime assets are repository-local; the original complete pack remains outside the repository
- **Features that have not been verified:** Task 2 visual timing/readability in-game, especially the revised wall impact; real-time Wave 1-to-4 progression and the two-second waits in this session
- **Immediate next task:** Continue manual Task 2 feedback checks; if testing waves, distinguish the `CELL DESTROYED` defeat state from a living player in an empty arena
- **Required manual editor operations:** Open `project.godot`, run `res://scenes/main/main.tscn`, verify wall impacts, then survive Waves 1-3 and wait through each two-second break. If `CELL DESTROYED` appears, press R and confirm a fresh, full-health Wave 1 run.
- **Instructions for continuing:** Do not redo completed Phase 1 or Task 1 work. Verify Task 2 manually, record the result, and keep Phase 2 open until all its tasks are done.
