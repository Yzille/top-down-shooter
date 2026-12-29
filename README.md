# CELLULAR: LAST DEFENSE

## Game Overview

CELLULAR: LAST DEFENSE is the working title for a 2D top-down tactical shooter with fictional military factions. A biological infection theme is reserved for a separate planned game mode.

The project uses Godot 4.8 and GDScript.

## Core Mechanics

The current prototype includes movement, mouse aiming, projectile shooting, enemy pursuit, health, waves, ricochets, friendly fire, and combat feedback. The tactical direction plans:

- Magazine-based pistols, rifles, SMGs, shotguns, and sniper rifles
- Reloading, reserve ammunition, health, and armor
- Recoil and weapon-specific firing behavior
- Tactical AI bots and team-based combat
- Bomb Defusal, Team Deathmatch, Free for All, Zombie Infection, and Practice modes

## Current Development Phase

**Phase 1: Tactical Combat Foundation**

Task 1, a data-driven single-sidearm weapon runtime and Ammo HUD, is implemented with automated tests. Manual firing, reload, and HUD visual verification is pending. Earlier Phase 1 foundation checks and Phase 2 ricochet/combat-feedback work remain documented below; the wider tactical modes are not implemented.

## Current Project Status

- Godot project file exists.
- Project icon and default import metadata exist.
- Documentation is maintained in `README.md`, `AGENTS.md`, and `docs/`.
- The complete Kenney pack remains outside the repository; only required sprites and its license are included.
- Player, enemy, and projectile scenes use the repository-local Kenney sprites.
- The current worktree contains uncommitted sidearm, Ammo HUD, and player warning cleanup changes.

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
- Phase 1 Task 1: data-driven sidearm configuration and runtime with magazine, reserve, fire cadence, and reload
- Focused sidearm tests for ammunition, firing, reload transfer, signals, and player projectile integration
- Bottom-right Ammo HUD displays magazine/reserve values and reload status from weapon runtime signals
- Focused Ammo HUD tests cover initial runtime binding, firing updates, empty magazines, reload status/transfer, and fresh-run initialization

## Features Currently Being Implemented

- Sidearm runtime and Ammo HUD implementation and automated tests are complete.
- Manual firing, reload, and HUD visual testing is pending.

## Features Not Yet Implemented

The tactical foundation still needs multiple weapon categories, armor, tactical bot behavior, and focused test-map support. The planned match modes, team rules, economy, and multiplayer are not implemented.

## Known Bugs and Limitations

- Godot 4.8 is the official development version.
- Only one configured sidearm exists; weapon switching is not implemented.
- Reload uses the R key while alive; after defeat, the existing main-scene R handler restarts the run.
- Automated sidearm and Ammo HUD tests passed, but firing, reloading, and the HUD appearance have not been manually verified in the running game.
- Phase 2 Task 2 has not yet been manually re-tested after the wall-impact readability changes.
- There is no three-wave cap or victory state. The user clarified that the empty arena showed the `CELL DESTROYED` defeat text; player death intentionally stops the main scene's wave processing. The user also reports that pressing R starts a fresh run at full health and Wave 1.
- Real-time wave timer behavior has not been independently automated in this session. The existing deterministic progression case calls the manager's process method directly and should not be treated as a full runtime reproduction.
- Default `icon.svg` is not game-specific art.
- Automated projectile tests are in `tests/projectile_combat_test.tscn`.
- A focused player-death/defeat-state regression is in `tests/combat_feedback_test.tscn` (`--case=player_death`).
- Sidearm runtime tests are in `tests/weapon_runtime_test.tscn`.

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
|   |-- projectiles/
|   |-- effects/
|   `-- ui/
|-- scripts/
|   |-- main/
|   |-- player/
|   |-- enemies/
|   |-- projectiles/
|   |-- effects/
|   |-- ui/
|   `-- weapons/
|-- resources/
|   `-- weapons/sidearm.tres
|-- tests/
|   |-- projectile_combat_test.gd
|   |-- projectile_combat_test.tscn
|   |-- combat_feedback_test.gd
|   |-- combat_feedback_test.tscn
|   |-- weapon_runtime_test.gd
|   |-- weapon_runtime_test.tscn
|   |-- ammo_hud_test.gd
|   `-- ammo_hud_test.tscn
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
5. Confirm the project input map contains movement, shoot, and reload actions.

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
godot --headless --path . --scene res://tests/weapon_runtime_test.tscn
godot --headless --path . --scene res://tests/ammo_hud_test.tscn
```

For manual play, run the main scene and verify the existing controls, ricochet/friendly-fire behavior, combat feedback, and the new sidearm firing/reload loop.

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

**Phase 1: Tactical Combat Foundation**

Task 1, the single-sidearm runtime and Ammo HUD, is implemented and automated-tested. Manually verify firing cadence, ammunition depletion, reload, and HUD readability before extending the tactical combat foundation.

## Exact Next Tasks

1. Run the main scene in Godot 4.8 and confirm the Ammo HUD appears in the bottom-right, separate from health/wave and center status text.
2. Hold the primary mouse button and confirm the displayed magazine count drops at the sidearm's firing cadence until it reaches zero.
3. Confirm an empty magazine prevents further shots and the HUD continues to show zero.
4. Press R while alive, confirm `RELOADING...` appears, then disappears after reload and that both ammo values update.
5. Confirm the HUD resets to starting ammunition after R restarts the game following defeat.
6. Confirm movement, aiming, player health, enemy damage, ricochet, combat feedback, defeat, and restart still behave as before.
7. Record manual results before beginning the next tactical-foundation task.

## Important Technical Decisions

- Godot 4.8-compatible GDScript is the target.
- Use reusable scenes and modular scripts instead of a monolithic game script.
- Prefer Resources for configurable data once the foundation data model is stable.
- Use signals for communication between independent systems.
- Object pooling should be introduced only after projectile/enemy counts justify it.
- Avoid asset-path assumptions until actual assets are inspected.

## Current Blockers

- Manual verification of sidearm firing and reloading is pending.
- Manual visual verification of Phase 2 Task 2 combat feedback remains pending.
- The complete Kenney pack is intentionally excluded; only referenced assets are included locally.

## CONTINUATION GUIDE FOR THE NEXT AI SESSION

- **Current development phase:** Phase 1 - Tactical Combat Foundation
- **Last completed milestone:** Data-driven single-sidearm runtime and signal-driven Ammo HUD implemented; focused automated tests pass
- **Current working state:** The HUD binds to the player's `WeaponRuntime`, initializes from current state, and updates from ammunition/reload signals. Manual firing/reload and visual verification is pending.
- **Files modified for this task:** `scripts/ui/ammo_hud.gd`, `scenes/ui/ammo_hud.tscn`, `scripts/main/main.gd`, `scenes/main/main.tscn`, `tests/ammo_hud_test.gd`, `tests/ammo_hud_test.tscn`, `README.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_LOG.md`
- **Known errors:** No known parser or resource-load errors. Weapon switching is not implemented. Manual gameplay behavior and HUD readability are not verified.
- **Features that have been verified:** Sidearm initial ammo, firing, cadence, empty blocking, reload timing/state, transfer limits, non-negative ammo, no ammo creation, signals, and player projectile integration passed focused automated tests. Ammo HUD main-scene binding, initialization, shot/empty updates, reload status/transfer, and new-run initialization passed focused automated tests. Existing projectile and combat-feedback regression cases passed.
- **Required assets:** `survivor1_gun.png`, `zoimbie1_gun.png`, `weapon_gun.png`, and `KENNEY_LICENSE.txt`
- **Asset state:** Runtime assets are repository-local; the original complete pack remains outside the repository
- **Features that have not been verified:** Manual firing cadence, empty-magazine handling, reload timing/ammo transfer, HUD placement/readability, and all previously pending combat-feedback visual checks
- **Immediate next task:** Manually verify sidearm and Ammo HUD in the running main scene
- **Required manual editor operations:** Open `project.godot`, run `res://scenes/main/main.tscn`, inspect the bottom-right HUD, hold left mouse until empty, confirm the display reaches zero, press R while alive, confirm `RELOADING...` and updated ammo after 1.5 seconds, then verify R after defeat restarts with full ammo.
- **Instructions for continuing:** Preserve current movement, aiming, projectile, ricochet, health, enemy, and feedback behavior. Do not add weapon switching, armor, game modes, or networking in this task.
