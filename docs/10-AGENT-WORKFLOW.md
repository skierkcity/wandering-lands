# 10 · Claude Code + Codex in T3

T3 is the shared interface for agents running in the selected environment, not a game engine or hosting service. Use the same local Git root for both, separate threads and preferably branch/worktree per task. On Windows keep Godot and agents in the same accessible environment; avoid mixing WSL and Windows paths unless deliberately configured. Provider sign-in may differ from app login; use T3 Settings → Providers or official CLI setup. Never paste API keys into project docs or chat prompts. Codex reads AGENTS.md; CLAUDE.md imports it. Start a fresh thread after changing instructions and ask agent to summarise them.

## Recommended roles (not permanent restrictions)

Claude implementation/planning, Codex independent review/test; swap roles when useful. Both can code. Owner controls vision, merge/publish, testing and acceptance. Git is shared durable memory; agent chat context is disposable. Do not let two agents modify the same checkout simultaneously. Sequential review can use the same branch after implementer stops; read-only reviewer must not edit. Concurrent tasks use distinct worktrees and avoid overlapping systems; merge only after integration tests. Never auto-approve every command. Review terminal commands before destructive or external actions.

## Per-ticket procedure

1. Owner selects ticket and supplies any unresolved design decision.
2. Create branch from updated main (T3 source control/worktree UI or `git switch -c feat/m1-01-graybox`). Start agent thread rooted there.
3. Plan first: read docs, inspect code, identify scope, affected files, test plan, blockers. Owner approves meaningful choices. Implement only ticket.
4. Agent runs headless and relevant tests, records evidence, lists manual checks. Owner launches Godot and tests on device where appropriate.
5. Commit focused diff; open separate Codex review thread on same branch/worktree after implementation stops. Review against acceptance, not style preferences. Fix issues with implementer or reviewer on same branch sequentially.
6. Open PR, require green CI and owner review; merge manually. Update main locally before next branch. After deploy verify actual URL and save compatibility. Record playtest and decisions. Do not merge if critical acceptance failed.

## Prompt A — first session (M0-01/M0-02)

> Read AGENTS.md, README.md, docs/00-SETUP.md, docs/01-VISION.md, docs/08-ROADMAP.md, docs/09-TESTING.md and docs/11-DECISIONS.md. We are completing M0-01 and M0-02 only. Inspect the starter repository, confirm the actual Godot version and executable path, run the documented headless import and smoke test, and examine the CI workflow against the pinned version. First report a concise plan and blockers; do not implement gameplay. Make only minimal fixes necessary for a clean launch and passing smoke test. Do not push, merge, publish or install new tools without my permission. Report exact commands, exit codes, changes, unexecuted checks and manual Godot verification steps.

## Prompt B — independent review

> Act as a read-only reviewer. Read AGENTS.md, the active milestone acceptance criteria and relevant docs. Review the current branch diff against main. Identify bugs, incorrect assumptions, save/duplication risks, mobile/Web compatibility and test gaps. Run safe local checks if available. List findings by severity with file/line and proposed correction; distinguish confirmed failures from risks. Do not modify files, commit, merge or deploy. If no blockers, say what was actually checked and what remains unverified.

## Prompt C — generic implementation

> Implement ticket [ID] only. Read AGENTS.md, the roadmap and applicable architecture/game design/data specs. Before editing, outline scope, files, invariants, tests and unresolved decisions. Reuse existing services; no unrelated refactors or dependencies. Implement the smallest complete feature, test positive and negative paths, run headless import/smoke, update relevant docs and report exact evidence, limitations and manual playtest instructions. Do not push or merge. Stop if a design conflict materially changes the approved scope.

## Prompt D — next milestone after M0

> Implement M1-01 only: graybox a small village scene using primitive meshes, player placeholder, walkable ground, a few obstacles and an elevated camera in the Compatibility renderer. Keep the existing launch scene accessible until replacement entry flow approved. No combat, inventory, quests, asset downloads or procedural world. Ensure the scene opens in Godot and works on both desktop and web renderer. Document how I can launch and inspect it on my phone. Add a minimal scene-load test. Report decisions and untested device checks.

## Prompt E — playtest feedback

> Convert the following observations into actionable defects/design hypotheses. Map each to a milestone and severity, propose the smallest change and acceptance test, and identify whether it conflicts with wellbeing rules. Do not implement until I select a ticket: [paste observations].

Use T3 review/diff and PR features or GitHub directly. Avoid sending both agents the same broad 'build the whole RPG' instruction. Keep issue descriptions small enough for one coherent change. If an agent gets stuck, revert its unmerged changes through normal Git review, narrow the task and reproduce the failure. No secret keys in agent logs.
