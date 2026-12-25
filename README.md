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

**Phase 0: Project Investigation**

The repository has been inspected and contains documentation placeholders plus an empty Godot project shell. No playable scenes or GDScript gameplay scripts are currently present.

## Current Project Status

- Godot project file exists.
- Project icon and default import metadata exist.
- Documentation files exist but were empty at the start of this investigation.
- Kenney Top-Down Shooter assets are present under `assets/kenney_top-down-shooter`.
- No player, enemy, arena, projectile, wave, weapon, UI, or game state scenes exist.
- No GDScript gameplay implementation exists.
- Git worktree was clean before this investigation.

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

## Features Currently Being Implemented

- Finalizing the Playable Foundation implementation.
- Runtime verification is pending because no Godot executable is available on PATH.

## Features Not Yet Implemented

All gameplay phases, including player movement, shooting, enemies, waves, combat feedback, elemental terrain, weapon crafting, progression, menus, persistence, and polish, remain to be implemented.

## Known Bugs and Limitations

- Godot is not available on the current PATH, so automated editor/runtime verification cannot run until a suitable executable is configured.
- A Godot 4.4.1 executable is not available on PATH for runtime verification.
- The Playable Foundation uses Kenney character and weapon sprites; biology-specific art remains future content.
- Godot 4.8 is the official development version.
- Default `icon.svg` is not game-specific art.
- There are currently no test scenes or automated tests.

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

At this stage, no gameplay is runnable. Once implementation begins, testing will use the Godot editor and the smallest relevant scene first.

Minimum future foundation test:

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

**Playable Foundation**

Recommended first implementation slice:

1. Establish a main game scene and camera.
2. Add a basic player scene with movement and mouse aiming.
3. Add a basic weapon and projectile scene.
4. Add one virus/enemy archetype.
5. Add enemy movement, damage, death, player health, and a basic arena.
6. Add one simple wave or repeated spawn loop.

Do not begin major implementation until the user approves this milestone.

## Exact Next Tasks

1. Open the project with Godot 4.4.1.
2. Run the main scene and address any parser/import errors.
3. Verify movement, aim, shooting, damage, enemy death, waves, and restart.
4. Fix the first runtime issues found.
5. Only then begin combat-system work.

## Important Technical Decisions

- Godot 4.4.1-compatible GDScript is the target.
- Godot 4.8-compatible GDScript is the target.
- Use reusable scenes and modular scripts instead of a monolithic game script.
- Prefer Resources for configurable data once the foundation data model is stable.
- Use signals for communication between independent systems.
- Object pooling should be introduced only after projectile/enemy counts justify it.
- Avoid asset-path assumptions until actual assets are inspected.

## Current Blockers

- Godot 4.4.1 executable is not available on PATH in this environment.
- Runtime verification cannot be completed until the executable is installed or located.

## CONTINUATION GUIDE FOR THE NEXT AI SESSION

- **Current development phase:** Phase 1 - Playable Foundation
- **Last completed milestone:** Initial player, projectile, enemy, wave, and HUD implementation
- **Current working state:** Playable foundation source and scenes exist; Godot runtime verification is pending
- **Files recently modified:** `project.godot`, `README.md`, `docs/DEVELOPMENT_LOG.md`, `docs/ARCHITECTURE.md`, and the foundation scenes/scripts
- **Known errors:** No runtime errors are known; the source and assets need verification in Godot
- **Features that have been verified:** File/asset paths and diff formatting
- **Features that have not been verified:** Movement, aiming, shooting, damage, enemy death, waves, UI, and restart
- **Immediate next task:** Run `res://scenes/main/main.tscn` in Godot 4.4.1 and repair any startup/runtime errors
- **Instructions for continuing:** Do not repeat Phase 0 or rebuild the foundation. Run and test the existing foundation first, then fix only verified issues before adding ricochet or other Phase 2 systems.
