# Shared agent contract — The Wandering Lands

## Read before work

Read `README.md`, `docs/01-VISION.md`, `docs/08-ROADMAP.md`, `docs/11-DECISIONS.md` and the relevant feature specifications. For any implementation read `docs/05-ARCHITECTURE.md` and `docs/09-TESTING.md`; for data changes read `docs/06-DATA.md`. If they conflict, stop and report the conflict rather than silently inventing rules. Approved decisions outrank provisional examples; the owner resolves ambiguities.

## Non-negotiable constraints

- Android-first, offline single-player; browser test build; Godot 4.7.2 standard, typed GDScript, Compatibility renderer, no C# or native plugins without approval.
- Persistent classless hero, finite expeditions, temporary run modifiers, authored geography/lore; never trade away the game's identity for a generic dungeon crawler.
- No daily rewards, streaks, pressure timers, paid random rewards, automatic next run, push reminders, real-time loss or punishment for absence. Pause/save/quit anytime, no lost permanent progress merely for stopping. Do not make clinical claims about ADHD.
- Data-driven content with stable IDs; separate simulation, persistence and presentation. No UI-owned game rules. No speculative abstraction or dependency just because it might be useful later.
- Use the smallest vertical slice; defer features not in the active ticket. Preserve save compatibility via explicit schema versions and migrations after persistent saves are introduced.
- No copied proprietary code/assets, no credentials, no analytics, no hidden downloads, no external runtime network calls. Record provenance and licence. No destructive Git commands or force pushes. Never approve/publish/merge on the owner's behalf without instruction.

## Per-ticket workflow

1. Identify ticket, requirements, files, risks, acceptance tests and unanswered decisions. Read existing code first. Do not modify files during a requested review.
   Start every session by stating an estimated effort level so compute is not wasted: the ticket's size band (S/M/L from the roadmap) and a recommended agent reasoning effort — low (docs, config, verification runs, one-line fixes), medium (a normal S/M ticket), high (L tickets, save/persistence, determinism, security or hard debugging) — with a one-line reason. If the work grows beyond the estimate, stop and say so before continuing.
2. Work on a dedicated branch/worktree. Do not edit a branch another agent is using. Keep commits focused; generated caches and builds stay ignored.
3. Implement, add tests, run the import and smoke commands and relevant automated tests. Run a real graphical/mobile/web test when required; if unavailable, state NOT RUN and give exact manual steps. Never report tests you did not execute.
4. Update roadmap status, decisions only if approved, relevant docs, and changelog for user-facing behaviour. Include test evidence, diff summary, limitations and suggested review points.
5. Independent second-agent review against acceptance criteria and security/save risks before owner merges. Do not turn review into unrelated refactoring.

## Commands (repo root)

`godot --headless --path game --editor --import --quit`

`godot --headless --path game --script res://tests/smoke.gd`

If unavailable, ask owner to configure the engine executable or use the documented absolute path. For CI inspect `.github/workflows/build.yml`. Never install arbitrary dependencies without approval. Do not automatically upgrade the engine.

## Definition of done

Acceptance criteria met, tests pass or explicitly blocked, manual checks recorded, no new known critical errors, no secrets or licensing problems, code reviewed, docs current. A green CI build is not proof that a mechanic is enjoyable or mobile UI works.
