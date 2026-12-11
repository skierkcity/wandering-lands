# The Wandering Lands

> A deep RPG for people who have a life outside RPGs.

**Status:** v0.0.1 project starter · concept and bootstrap only · 10 December 2026. No RPG mechanics are implemented yet. The Godot launch scene and CI configuration are unverified until executed on the owner's machine and GitHub.

An offline, Android-first, retro low-poly fantasy RPG combining a persistent classless hero, authored world and finite expeditions with temporary roguelite builds. No exploitative retention systems.

## Start here

1. [Setup and deployment](docs/00-SETUP.md) — Windows, T3, Godot, GitHub, browser and APK.
2. [Vision and scope](docs/01-VISION.md) — product contract, priorities, non-goals.
3. [Game design](docs/02-GAME-DESIGN.md) — progression, expeditions, combat, skills, economy.
4. [World and narrative](docs/03-WORLD.md) — provisional first region, quests and lore rules.
5. [Art, audio and mobile UX](docs/04-ART-UX.md) — style, controls, accessibility.
6. [Technical architecture](docs/05-ARCHITECTURE.md) — systems, persistence and scene boundaries.
7. [Data contracts](docs/06-DATA.md) — schemas, examples, validation and balancing.
8. [Wellbeing design](docs/07-WELLBEING.md) — stop-friendly rules and evaluation.
9. [Roadmap and backlog](docs/08-ROADMAP.md) — ordered tickets with acceptance criteria.
10. [Testing and release](docs/09-TESTING.md) — CI, device tests, gates.
11. [Agent workflow](docs/10-AGENT-WORKFLOW.md) — how to use Claude and Codex together.
12. [Decision log](docs/11-DECISIONS.md) — agreed direction vs proposed details.
13. [Playtest log](docs/12-PLAYTEST.md) — template for iterative feedback.
14. [Asset register](docs/13-ASSETS.md) — rights, provenance and publishing.
15. [References](docs/14-REFERENCES.md) — official setup sources.

## Repository layout

- `AGENTS.md`: shared project rules for both agents.
- `CLAUDE.md`: imports the shared rules.
- `game/`: standalone Godot project (Compatibility renderer), minimal launch scene, web preset and smoke test.
- `.github/workflows/build.yml`: PR/main validation and optional Pages publishing.
- `docs/`: authoritative design; no generated binaries committed.

Open `game/project.godot` in Godot 4.7.2 (standard, not .NET). F6 runs the current scene; F5 runs the project. Open the **repository root**, not just `game/`, in T3.

## Quick checks

From the repository root, assuming the engine is available as `godot` on PATH:

```sh
godot --headless --path game --editor --import --quit
godot --headless --path game --script res://tests/smoke.gd
```

For Windows use the console executable if needed. See setup for exact PowerShell usage. The first substantive development task is M0 in the roadmap. Do not implement the full design at once.

## Publishing

Source: https://github.com/skierkcity/wandering-lands (public). Browser test build: https://skierkcity.github.io/wandering-lands/, rebuilt from `main` while repository variable `PAGES_ENABLED` is `true`. Everything in the repository and the browser build is publicly readable; do not commit private notes, secrets or unlicensed assets.

Licence: **all rights reserved** (see `LICENSE`, decision D13). Public visibility does not make this project open source.
