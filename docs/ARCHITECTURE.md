# Technical Architecture

## Current State

The repository now contains a first Playable Foundation slice. The main scene owns wave progression and HUD updates. The player, enemy, and projectile scenes are separate reusable scenes.
The project officially targets Godot 4.8.

## Planned Top-Level Systems

### Player

The player scene will own movement, aiming, health, invulnerability, and death state. A weapon component should own firing configuration and delegate projectile creation to a weapon/projectile system.

### Enemies

Enemy scenes will share a reusable damage and health interface while preserving separate movement and attack behavior. Initial implementation should begin with one functional enemy archetype and a common enemy base component.

### Weapons and Projectiles

A base weapon resource/component will define firing behavior. Projectile resources and scenes will define speed, damage, lifetime, and bounce limits. Modification modules will be added after the base combat loop is stable.

### Damage System

Damage should be communicated through a reusable interface or small domain event rather than through direct scene coupling. Friendly fire and projectile ownership must be explicitly represented in projectile data.

### Arena and Waves

The arena scene will own boundaries, spawn points, and level geometry. A wave director will manage spawn timing and progression without owning enemy AI details.

The Phase 1 arena uses four StaticBody2D wall boundaries on collision layer 8. The player detects enemy and wall collisions through mask 14; the enemy detects player and wall collisions through mask 13. Projectiles use CharacterBody2D swept collision against enemy and wall layers.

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
