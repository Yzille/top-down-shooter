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

Phase 1 is complete and all 11 gameplay checks were manually passed. Phase 2 Task 1 (ricochet projectiles and friendly fire) is implemented and manually verified (10 checks, user-reported). Phase 2 Task 2 (combat feedback) is implemented with automated checks and awaits manual gameplay testing.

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

## Features Currently Being Implemented

- Phase 2 Task 2 code and automated tests are complete.
- Manual gameplay testing of combat feedback is pending.

## Features Not Yet Implemented

Remaining Phase 2 work includes knockback, hit-stop, screen shake, and any other unimplemented combat-system tasks. Elemental terrain, weapon crafting, progression, menus, persistence, and polish remain unimplemented.

## Known Bugs and Limitations

- Godot 4.8 is the official development version.
- Phase 2 Task 2 visual feedback has not yet been manually tested.
- Default `icon.svg` is not game-specific art.
- Automated projectile tests are in `tests/projectile_combat_test.tscn`.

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
godot --headless --path . tests/projectile_combat_test.tscn -- --case=ricochet
godot --headless --path . tests/projectile_combat_test.tscn -- --case=exhaustion
godot --headless --path . tests/projectile_combat_test.tscn -- --case=enemy_damage
godot --headless --path . tests/projectile_combat_test.tscn -- --case=owner_immunity
godot --headless --path . tests/projectile_combat_test.tscn -- --case=owner_reflection
godot --headless --path . tests/combat_feedback_test.tscn -- --case=repeated_enemy_hits
godot --headless --path . tests/combat_feedback_test.tscn -- --case=player_damage
godot --headless --path . tests/combat_feedback_test.tscn -- --case=impact_cleanup
godot --headless --path . tests/combat_feedback_test.tscn -- --case=enemy_death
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
4. Verify wall, enemy, and player impact effects are distinct and short-lived.
5. Verify the enemy death burst is visible and wave progression continues.
6. Record manual results before beginning the next Phase 2 task.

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
- **Last completed milestone:** Phase 1 (11 manual checks) and Phase 2 Task 1 (10 manual checks, user-reported); Task 2 automated checks passed
- **Current working state:** Combat feedback effects implemented; Task 2 manual visual/gameplay verification is pending
- **Files recently modified:** `scripts/effects/combat_effect.gd`, `scenes/effects/combat_effect.tscn`, `scripts/enemies/enemy.gd`, `scripts/player/player.gd`, `scripts/projectiles/projectile.gd`, `scenes/player/player.tscn`, `tests/combat_feedback_test.gd`, `tests/combat_feedback_test.tscn`, `tests/projectile_combat_test.gd`, `README.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_LOG.md`
- **Known errors:** No known import, parser, or headless startup errors; Task 2 has not been manually visually tested
- **Features that have been verified:** Phase 1: 11 user-reported manual checks; Task 1: 10 user-reported manual checks and focused automated physics tests; Task 2: automated flash, cleanup, collision effect, and wave tracking checks
- **Required assets:** `survivor1_gun.png`, `zoimbie1_gun.png`, `weapon_gun.png`, and `KENNEY_LICENSE.txt`
- **Asset state:** Runtime assets are repository-local; the original complete pack remains outside the repository
- **Features that have not been verified:** Task 2 visual timing/readability in-game for enemy/player flashes, wall/enemy/player impacts, and death bursts
- **Immediate next task:** Manually test Task 2 combat feedback in Godot 4.8
- **Required manual editor operations:** Open `project.godot`, run `res://scenes/main/main.tscn`, rapidly hit enemies, take damage while moving/shooting, observe all projectile impact types, and defeat enemies while confirming waves advance
- **Instructions for continuing:** Do not redo completed Phase 1 or Task 1 work. Verify Task 2 manually, record the result, and keep Phase 2 open until all its tasks are done.
