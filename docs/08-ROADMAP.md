# 08 · Milestones and backlog

Status: M0 done (M0-02 to M0-04 awaiting owner acceptance); M1-01 ACCEPTED by owner (see M1 evidence below); all other tickets OPEN. Complete one vertical slice before breadth. IDs stable; owner marks accepted after evidence. Estimates are rough effort bands, not commitments: S (one focused task), M (several sessions), L (split into smaller tickets). Each milestone is a release gate, not a calendar deadline.

| ID | Scope | Dependencies | Acceptance criteria |
|---|---|---|---|
| M0-01 S | Repo and tooling | none | Godot version verified, Git clean, both agents read contract, starter scene opens |
| M0-02 S | Local & CI smoke | M0-01 | Headless import and smoke pass locally and GitHub; no unverified claims |
| M0-03 M | Browser deploy | M0-02 | Pages URL shows starter, desktop and Android Chrome render and button responds |
| M0-04 M | Native device proof | M0-01 | Debug APK installs, runs, orientation/touch verified on owner's phone |
| M1-01 M | Graybox scene | M0 | Ground, obstacles, player placeholder, elevated camera, stable FPS measured |
| M1-02 M | Tap movement | M1-01 | Mouse/touch path around obstacle, blocked target handled, UI taps never move character |
| M1-03 S | Interaction command | M1-02 | Select resource/NPC, route to valid adjacent tile, cancel safely |
| M1-04 M | Session/region transition | M1-03 | Enter forest from settlement, return to same settlement; pause stops all activity |
| M2-01 M | Content registry | M1 | Load items/skills with validation, unknown IDs fail test; no per-item code |
| M2-02 M | Inventory and skills | M2-01 | Stack, capacity, reward, rank thresholds, atomic transfer tests |
| M2-03 M | Resource & craft | M2-02 | Collect branch, XP, craft weapon, invalid/full/cancel cases safe |
| M2-04 L | Versioned save service | M2-02 | Save/reload character, backup recovery, invalid/future version rejected, no silent reset |
| M3-01 M | Tick simulation | M2 | Deterministic fixed steps, pause, commands validated, same seed produces same results |
| M3-02 M | Combat/equipment | M3-01 | Two weapons, guard, three foes, range/cooldown/defeat tests |
| M3-03 M | Run state & modifiers | M3-02 | Finite route, one choice of two temporary effects, suspend/resume exact state |
| M3-04 M | Outcome transaction | M3-03 | Success/retreat/defeat, no duplicate rewards, temp effects cleared, Save & Rest |
| M4-01 M | Quest engine slice | M3 | Missing Waymarker stage flow, objective reward & persistent flag, journal |
| M4-02 M | UI and stop-friendly polish | M4-01 | Responsive HUD/menu/recap/outcome; no next-run prompt; touch and pause reliable |
| M4-03 M | Vertical slice playtest | M4-02 | At least three short sessions, two builds, browser/native checks, owner approves loop |
| M5-01 L | Mine and second quest | M4 accepted | New region with existing systems, not bespoke rewrite; second gathering material |
| M5-02 L | Dungeon and third quest | M5-01 | Authored objective, alternate route, guardian, finite conclusion |
| M5-03 M | Skill and item expansion | M4 accepted | Six skills, ~30 purposeful items, two/three viable builds; no grind gate |
| M6-01 M | Optional play settings | M4 accepted | Clock, reminders and optional limits tested with background/pause, no punitive UX |
| M6-02 L | Art/audio/performance | M5 | Consistent licensed assets, accessibility, profiling, browser and phone targets |
| M6-03 M | Prototype release | M6 | Save migrations, QA checklist, version tag, APK release and Pages build verified |

## M0 evidence

| ID | Status | Evidence (2026-12-10) |
|---|---|---|
| M0-01 | ACCEPTED by owner | `godot --version` → `4.7.2.stable.official.ed1daf0bf` (Windows console exe via `godot.cmd` wrapper). Git initialised on `main`, initial commit `35907fe`, tree clean. Claude read `AGENTS.md` via `CLAUDE.md`. Owner opened the project in the editor, ran F5 and confirmed the launch scene and Test input button. Codex has not yet read the contract in a session. |
| M0-02 | DONE, awaiting owner acceptance | Local: headless import exit 0, smoke exit 0 (`PASS: bootstrap scene loads and input signal updates status`), no errors in logs. GitHub: run 48518674590 green on `main` with the same engine build, Godot zip SHA-256 verified, smoke PASS. |
| M0-03 | DONE, awaiting owner acceptance | Pages source set to GitHub Actions, `PAGES_ENABLED=true`. Run 48521208711 green (export + deploy). https://skierkcity.github.io/wandering-lands/ serves `index.html`, `index.wasm` (application/wasm) and `index.pck`, all HTTP 200. 2026-12-11: owner reported the Test input button works on the live Pages build (desktop and Android Chrome). |
| M0-04 | DONE, awaiting owner acceptance | Local per-user toolchain installed (see `docs/00-SETUP.md` §8). Android debug preset added; ETC2/ASTC import enabled (required for Android). Headless `--export-debug Android` produced `wandering-lands-debug.apk` (28 MB). `aapt2 dump badging`: `com.skierkcity.wanderinglands` 0.0.1, minSdk 24, targetSdk 36, arm64-v8a only, landscape, debuggable. `apksigner verify` prints local debug certificate. 2026-12-11: owner installed via `adb install` on their phone; landscape, Test input tap and app switch/return all work. Owner feedback: black bars at the screen edges (16:9 viewport letterboxed on a wider phone); fixed by `display/window/stretch/aspect="expand"`, import/smoke/APK export re-run exit 0. Owner reinstalled the rebuilt APK and confirmed it fills the screen. |

Follow-ups (not blocking M0):

- Resolved 2026-12-11 (PR #2): Pages actions bumped to Node 24 majors (`configure-pages@v6`, `upload-pages-artifact@v5`, `deploy-pages@v5`); `main` run 48717583136 deployed with no Node.js 20 annotations.
- Resolved 2026-12-12: added an original waymarker project and Android launcher icon, registered in `13-ASSETS.md`. PowerShell headless import, smoke and debug APK export exited 0, and the missing project icon error was absent. Phone launcher check pending.
- Resolved 2026-12-11: headless Godot runs hung on `adb devices`/`adb kill-server` inside the agent sandbox (loopback connections to closed ports are never refused there, so `adb` never starts its server; `adb` works normally in the owner's own terminal). Android preset set to `runnable=false` so Godot no longer polls `adb`; import, smoke and APK export then exit 0 without hanging.

## M1 evidence

| ID | Status | Evidence (2026-12-11) |
|---|---|---|
| M1-01 | ACCEPTED by owner 2026-12-11: merged (PR #4), second-agent review APPROVE WITH NITS (nits fixed), phone APK and Android Chrome checks passed | `game/scenes/graybox_village.tscn`: 24 m x 24 m ground, dirt path to the south edge, 13 primitive obstacles (3 houses, well, fence, 2 crates, 6 trees) at 1 unit = 1 m on a 1 m grid, capsule player with facing marker, perspective camera pitched ~51 deg down from 18 m away, one shadowed directional light. Reached from the launch scene's "Open graybox village" button (launch scene stays the entry point); Back returns. HUD labels ignore pointer input so later world taps reach the world. On-screen FPS readout (current and lowest one-second average after a 2 s warm-up; warm-up restarts after app resume; per-frame hitches are not captured). No colliders: M1-02 navigation is grid-based. Local: headless import exit 0; smoke exit 0 with new graybox check (camera current, elevated, aimed at and framing the player; player on ground; at least 6 obstacles); smoke fails as expected when the camera is levelled. Desktop render (Compatibility, Intel GPU, 1280x720): whole village framed, 60 FPS steady after warm-up. Debug APK export exit 0. 2026-12-11 owner phone check (debug APK from `9c106e8`): lowest one-second average 59 FPS after warm-up, village and hero clearly readable, Back works, app switch and return fine. 2026-12-11 Pages check after merge (`main` run 48754487242, deployed 09:29 GMT): owner loaded the graybox in Android Chrome (private window); first load took a few seconds, scene rendered and Back works. FPS in the browser not reported. Normal Chrome kept serving the previous build even after clearing the cache; see follow-ups. |

Follow-up (not blocking M1): after a deploy, Android Chrome can keep loading the old `index.pck` (GitHub Pages sends `Cache-Control: max-age=600` and Godot always requests the same file names); a private window showed the new build. Fix implemented 2026-12-12, awaiting merge and owner phone check: CI runs `tools/version_web_build.sh` after export, renaming the pack to `index-<short sha>.pck` with `GODOT_CONFIG.mainPack` and `fileSizes` updated, and the launch scene shows `build <short sha>` bottom right (`build dev` outside CI web builds). Local: export, post-process (`bee8f91`), served from a local static server, booted and showed `build bee8f91`; requests were `index.wasm` and `index-bee8f91.pck`, all 200. Pending: after merge, a normal (non-private) Android Chrome tab picks up the new build.

Phone check for M1-01: install the debug APK (`& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build/android/wandering-lands-debug.apk` in PowerShell; `adb` is not on PATH, see `00-SETUP.md` section 8), tap **Open graybox village**, leave it on screen for about a minute, then record the **lowest** FPS value, whether the whole village and player are readable, and whether Back is easy to tap. Switch away and back once and confirm the scene returns. After merge, repeat on the Pages build in Android Chrome.

## Gates

M0: tooling proven before mechanics. M1: navigating and interacting feels good on actual phone. M2: resource-to-craft loop and permanent save reliable. M3: expedition start-to-finish and temporary/permanent progression coherent. M4: game is enjoyable and stoppable; no expansion until owner approves. M5/M6: prototype content and polish, then reassess whether a campaign is warranted. Every milestone must preserve previous acceptance checks.

## First agent tasks

M0-01/M0-02: inspect starter; verify pinned executable and template; import and run smoke; fix minimal errors, don't design mechanics. M0-03: independently review CI, enable Pages only after owner config, verify real URL and mobile browser. M0-04: create Android debug preset through editor; test native and document settings (never commit keys). Then M1-01: graybox using primitives, camera and basic scene only. M1-02: isolated navigation implementation and tests. Use exact ticket prompt in agent workflow doc.

## Backlog triage

Critical: save corruption, duplicate rewards, crash, unable to stop, navigation blocker. High: core objective impossible, inaccessible touch, invalid content, performance blocker. Normal: tuning, visual clarity. Later: more regions, companions, factions, regional commerce, additional skills, modding. Reject scope additions that do not strengthen pillars or fix a gate failure. Track issues in GitHub (one issue per ticket), roadmap remains canonical status. Use labels milestone, bug, design, content, QA, blocked. Do not mark completed on agent assertion alone.
