# AGENTS.md - Permanent Development Instructions

## Project Purpose

Build a complete 2D top-down roguelite shooter in Godot 4.4.1 using GDScript. Prioritize a stable, incremental playable foundation over speculative systems.

## Architecture

- Keep player, enemy, weapon, projectile, environment, UI, and progression responsibilities separated.
- Use reusable scenes and modular scripts.
- Use signals for communication between independent systems.
- Use Resources for stable configurable data such as weapons, enemies, upgrades, and items.
- Avoid duplicate systems and giant scripts.
- Introduce object pooling only when measured projectile or enemy counts justify it.

## GDScript Conventions

- Use descriptive snake_case names for files, variables, functions, and nodes.
- Use PascalCase for scene and class names.
- Use `@export` for inspector-configurable values.
- Use explicit types for public APIs and state that benefits from type safety.
- Add `class_name` for broadly reused custom types.
- Avoid hardcoded node paths that belong in exported properties or scene references.
- Handle missing nodes and missing resources safely.
- Use clear names for signals and emit only domain events, not implementation details.

## Scene Organization

Use a Git-friendly structure such as:

```text
scenes/
  main/
  player/
  enemies/
  weapons/
  projectiles/
  arenas/
  ui/
scripts/
  player/
  enemies/
  weapons/
  projectiles/
  systems/
resources/
assets/
  kenney/
docs/
```

Create folders only when they support a real feature. Do not invent asset paths.

## Naming and Input

- Use consistent enemy, weapon, projectile, and state names.
- Define input actions in the Godot Input Map rather than hardcoding key strings.
- Keep mouse, keyboard, and future gamepad behavior behind readable helper methods.
- Separate input from physics/gameplay state.

## Combat Rules

- Clamp health and damage values.
- Use invulnerability frames for the player after taking damage.
- Keep projectile lifetime and bounce limits bounded.
- Avoid friendly-fire surprises unless explicitly represented in projectile configuration.
- Keep impact feedback configurable and detached from gameplay-critical logic.

## Performance and Stability

- Keep lower-end computers in mind.
- Avoid processing every entity every frame when the system can use events, timers, or signals.
- Limit battle-scar objects and clean up expired effects.
- Pool only when profiling or simple counts establish a benefit.
- Test scene startup and script loading after each milestone.

## Development Process

1. Inspect existing project dependencies before changing files.
2. Preserve working features.
3. Avoid unrelated changes.
4. Implement one milestone or system at a time.
5. Add the smallest meaningful test or manual verification.
6. Update documentation at session handoff.

## Testing Requirements

- Run Godot syntax/scene checks whenever the executable is available.
- Test the smallest scene covering a change.
- Verify edge cases such as health at zero, projectile lifetime, and invalid missing references.
- Do not claim runtime behavior is verified unless it was actually run.
- Record manual editor operations that automation cannot perform.

## Documentation Requirements

At the end of every development session:

- Update `README.md`.
- Update `docs/DEVELOPMENT_LOG.md`.
- Update `docs/ARCHITECTURE.md` if architecture changed.
- Update this file only if permanent instructions changed.
- Record completed work, incomplete work, known errors, verified behavior, and the exact next task.
- Keep the README continuation guide current.

## Git and Asset Rules

- Do not add generated `.godot` cache files.
- Do not commit secrets or environment-specific files.
- Inspect actual asset paths before referencing Kenney assets.
- Use Git-friendly text scenes and scripts.
