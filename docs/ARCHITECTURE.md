# Technical Architecture

## Current State

The Phase 1 foundation has been manually verified (11 checks, user-reported). Phase 2 Task 1 (ricochet and friendly fire) has been manually verified (10 checks, user-reported). Task 2 (combat feedback) is implemented with focused automated checks and awaits manual visual/gameplay testing. The main scene owns wave progression and HUD updates. The player, enemy, projectile, and combat effect scenes are separate reusable scenes. The project officially targets Godot 4.8.

## Planned Top-Level Systems

### Player

The player scene will own movement, aiming, health, invulnerability, and death state. A weapon component should own firing configuration and delegate projectile creation to a weapon/projectile system.

### Enemies

Enemy scenes will share a reusable damage and health interface while preserving separate movement and attack behavior. Initial implementation should begin with one functional enemy archetype and a common enemy base component.

### Weapons and Projectiles

A base weapon resource/component will define firing behavior. The Phase 1 projectile scene exports speed, damage, lifetime, and maximum ricochets. Each projectile tracks remaining ricochets, direction, shooter, and already-hit target instance IDs. Projectiles use `CharacterBody2D.move_and_collide()` for swept collision. They reflect from arena wall group members using the collision normal, retain their speed, and are removed on a wall collision after their ricochets are exhausted. Non-wall contacts apply damage once and consume the projectile.

The projectile ignores its original shooter before the first successful ricochet. The shooter collision exception is removed on that bounce, allowing a later return hit. This keeps shooter immunity scoped to the unreflected shot.

### Combat Feedback

Enemy and player sprites use restartable tweens for damage flashes. A new accepted hit kills the previous flash tween, applies the flash color, and starts a transition back to the sprite's captured original modulate; this prevents overlapping hit timers from restoring stale colors. Player feedback changes only the Sprite2D and leaves movement, aiming, and firing state untouched.

Projectile contacts instantiate a procedural `CombatEffect` scene at the collision point: a larger amber ring-and-spark burst for wall impacts, orange rings for enemy impacts, and red feedback for player hits. Wall feedback is drawn above gameplay objects and lasts 0.36 seconds so it reads separately from the projectile; the effect remains visual-only and does not change ricochet state. Enemy death creates a short radial burst before queueing the enemy for removal; its death signal remains synchronous, so wave counts advance immediately. Each effect owns a short duration and queues itself for cleanup.

### Damage System

Damage should be communicated through a reusable interface or small domain event rather than through direct scene coupling. Friendly fire and projectile ownership must be explicitly represented in projectile data.

### Arena and Waves

The current main-scene wave loop is uncapped wave survival: it tracks each enemy's synchronous death signal, increments the wave when the active count reaches zero, then starts the next wave after a two-second break. Enemy counts scale as `3 + 2 * wave`; there is no maximum-wave victory state. Player death intentionally disables the main scene's processing, stopping wave advancement and leaving the defeat message visible. Enemy death feedback is a separate short-lived effect; the enemy emits `died` once before its deferred removal, so the effect does not delay the count update.

The arena uses four StaticBody2D wall boundaries in the `arena_walls` group and collision layer 8.

| Object | Collision layer | Collision mask |
| --- | ---: | ---: |
| Player | 1 | 14 (enemy, projectile, wall) |
| Enemy | 2 | 13 (player, projectile, wall) |
| Projectile | 4 | 11 (player, enemy, wall) |
| Arena wall | 8 | Existing static-body configuration |

Projectiles identify ricochet surfaces by the wall group and use collision masks to query all intended target layers.

### Terrain Reactions

Elemental terrain will use modular effect components and tagged terrain areas. Fire, electricity, acid, and cryogenic behaviors should remain independent and configurable rather than being hardcoded in a central combat script.

### Upgrades and Progression

Upgrade resources should contain benefits, drawbacks, rarity, and compatibility data. A progression service will choose upgrade options and apply them to stable existing systems.

### User Interface

UI scenes should listen to gameplay signals rather than manipulating player/enemy internals. The main menu, HUD, pause, upgrade selection, and game-over screens should remain independent scenes.

## Communication Rules

- Independent systems communicate through signals and resources.
- Scenes should expose exported dependencies instead of searching arbitrarily through the scene tree.
- Gameplay scripts should avoid direct references to UI unless through explicit events or a dedicated service.
- Enemy, weapon, and terrain systems should not read unrelated systems' private state.

## Persistence

Save data will be introduced only during later phases. Planned persistent data includes unlocks, permanent research, bestiary progress, settings, and run statistics.

## Performance

Initial implementation should favor simple, clear scenes. Pooling will be deferred until repeated measurements show it is necessary.
