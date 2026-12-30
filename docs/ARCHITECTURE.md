# Technical Architecture

## Current State

The project officially targets Godot 4.8. The existing single-mode survival foundation and combat feedback remain in place. Phase 1 of the tactical direction has begun with a data-driven sidearm configuration and reusable weapon runtime; automated weapon tests pass, while manual firing/reload verification remains pending.

## Planned Top-Level Systems

### Player

The player retains movement, mouse aiming, health, invulnerability, and death state. It forwards fire/reload requests to a child `WeaponRuntime`; it does not own magazine, reserve, reload, or cadence state. Player input remains outside the runtime so future bots can request the same weapon actions.

### Enemies

Enemy scenes will share a reusable damage and health interface while preserving separate movement and attack behavior. Initial implementation should begin with one functional enemy archetype and a common enemy base component.

### Weapons and Projectiles

`resources/weapons/sidearm.tres` is a `WeaponDefinition` Resource containing name, damage, fire interval, magazine capacity, starting reserve, reload duration, and projectile scene. `WeaponRuntime` owns ammunition, cadence, reload state/timing, and fire/reload request validation. It emits `weapon_fired`, `ammo_changed`, `reload_started`, `reload_completed`, and `reload_cancelled`; it has no dependency on player input or actor nodes. A reload can complete only while active, and player death cancels it synchronously without transferring ammunition. The player handles the accepted-fire signal and instantiates the configured projectile with the weapon damage and itself as source. Hold-to-fire remains supported by repeated player requests, with the runtime enforcing one shot per configured interval, including across reloads.

Weapon definitions now also configure slot category, ammunition type, firing mode, icon, projectile speed/range, and melee range/arc. `WeaponInventory` holds exactly three runtime slots: primary, secondary, and melee. Runtime instances are never shared between holders or slots. Replacement transfers only compatible reserve ammunition up to the new definition's reserve capacity and discards old magazine ammunition.

The projectile scene continues to own projectile movement and collision behavior. It exports speed, damage, lifetime, and maximum ricochets. Each projectile tracks remaining ricochets, direction, shooter, and already-hit target instance IDs. Projectiles use `CharacterBody2D.move_and_collide()` for swept collision. They reflect from arena wall group members using the collision normal, retain their speed, and are removed on a wall collision after their ricochets are exhausted. Non-wall contacts apply damage once and consume the projectile.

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

UI scenes should listen to gameplay signals rather than manipulating player/enemy internals. The main scene binds its `WeaponRuntime` to the bottom-right `AmmoHUD` scene. The HUD initializes from the runtime's current magazine, reserve, and reload state, then listens to `ammo_changed`, `reload_started`, `reload_completed`, and `reload_cancelled`; it displays state only and never requests weapon actions. The main menu, HUD, pause, upgrade selection, and game-over screens should remain independent scenes.

## Communication Rules

- Independent systems communicate through signals and resources.
- Scenes should expose exported dependencies instead of searching arbitrarily through the scene tree.
- Gameplay scripts should avoid direct references to UI unless through explicit events or a dedicated service.
- Enemy, weapon, and terrain systems should not read unrelated systems' private state.

## Persistence

Save data will be introduced only during later phases. Planned persistent data includes unlocks, permanent research, bestiary progress, settings, and run statistics.

## Performance

Initial implementation should favor simple, clear scenes. Pooling will be deferred until repeated measurements show it is necessary.
