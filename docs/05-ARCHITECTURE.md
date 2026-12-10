# 05 · Technical architecture

## Platform and constraints

Godot 4.7.2 standard (not .NET), GDScript, Compatibility renderer for native and browser, Web export single-threaded with no native extensions. Pin engine and templates together; upgrade in separate reviewed ticket. Repository root contains docs/CI; `game/` is engine project. No backend, authentication, multiplayer, runtime LLM or network services. Browser is test delivery; Android APK is primary runtime. Save files are per device/origin; do not promise cross-device sync. No external dependency until justified. GitHub is version control, not runtime save storage.

## Proposed project tree (create incrementally)

```
game/
  project.godot
  export_presets.cfg
  scenes/          # entry, settlement, expedition, reusable entities
  core/            # clock, command dispatcher, RNG, events, state transitions
  domain/          # character, combat, inventory, skills, quests, expeditions
  services/        # content registry, persistence, audio/settings adapters
  data/            # JSON definitions by type; no executable content
  ui/              # controls, menus, HUD, view models
  world/           # map topology, region templates, navigation, spawns
  assets/          # licensed runtime files
  tests/           # headless tests and fixtures
```

Existing bootstrap is intentionally minimal. Avoid creating empty architecture prematurely; add folders when first used. Prefer small typed classes with explicit dependencies. Keep autoloads few (e.g. session coordinator, save service, content registry); don't turn one global singleton into entire game. Nodes represent scene lifecycles, RefCounted/plain data represent domain state. UI receives read-only snapshots/events, issues commands; domain validates and mutates state. Use Godot signals at module boundaries, not untraceable event bus everywhere. Avoid Node references in persistent state. Keep simulation independent of frame rate and rendering; headless tests must exercise rules without 3D scenes.

## Runtime flow and invariants

Input adapter converts tap to command (move/interact/attack/choose modifier); command dispatcher validates against current session state; fixed tick advances domain systems; systems emit event records; presentation interpolates/updates; persistence snapshots at safe boundaries and critical state changes. Commands cannot mutate state from UI. Only one active expedition per character. All resource transfers atomic, item quantity nonnegative, XP monotonic, health clamped, entity IDs unique, defeated actors cannot act. Use clear action ordering (queued input, movement, encounter/combat, effects, objective/rewards, event flush); revise after first prototype. Use seeded randomness for gameplay, separate cosmetic random source. For suspended runs persist seed and RNG state or pre-generated outcomes. Validate reproducibility with fixed seed; engine version changes may affect RNG, so record generator version. Do not depend on wall clock for simulation or progression.

## Navigation and scenes

Start with small grid on XZ plane. `Vector2i` tile coordinates authoritative; 3D world maps to tile size. Use AStarGrid2D or small validated graph for pathfinding; obstacles and bounds explicit. Rendering interpolates movement and follows player camera. Recompute route when target changes; prevent inaccessible target actions. For M1 static grid and one obstacle enough; later doors/stairs use region transitions. Scene coordinator owns loading/unloading and passes stable IDs; settlement state persists independently of nodes. Region graph uses authored edges and seeded encounter selection with guaranteed exit. No seamless world streaming in prototype.

## Session state machine

TITLE → SETTLEMENT → PREPARING → ACTIVE → RESOLVING → OUTCOME → SETTLEMENT/TITLE. PAUSED overlays ACTIVE or SETTLEMENT; no ticks while paused. SUSPENDED is serialized active state, restored paused on launch. RESOLVING is idempotent and cannot duplicate rewards after interruption. Defeat/retreat/completion share outcome transaction with distinct flags. Prevent reentrant transitions; input disabled during scene swap. If save fails, display actionable message; do not claim saved or destroy previous state. OS may kill app without lifecycle notification; use checkpoint journal and critical-action saves, not only on quit.

## Persistence design

Use `user://` storage adapter. Save envelope includes schema_version, content_version, character_id, revision, world_flags, skills, inventory, equipment, location, quest stages, active expedition (if any), completed outcome IDs, settings or separate settings reference. Use JSON for inspectability in early stages; strict validation with range/type checks, allow only known IDs or approved migrations. Save to temp file, flush/close, verify parse, maintain last known-good backup and replace primary using platform-safe rename sequence; recover if interrupted between operations. Test corrupt/missing primary, incompatible future version, interrupted reward commit, duplicated outcome and schema migration. Never silently reset a save. New game requires explicit confirmation. Save points after expedition start, each meaningful command/reward/room transition, pause/suspend and outcome commit; throttle only noncritical position snapshots. Guarantee no lost permanent progress after confirmed save, not impossible durability for sudden OS termination. On web browser storage can be evicted or unavailable (private mode); show status and eventually add explicit export/import. Native and web saves not shared automatically. Do not embed secrets or personal identifiers. Optional backup export later.

## Content and testing

Load definitions by stable ID and validate all cross references on startup/test. Keep data definitions immutable; runtime instance state separate. Use content version and migration mapping for renames. No arbitrary script eval from data. Unknown effects rejected. Test with dependency-injected RNG and clock; assertions use explicit exit codes. Add structured debug logs (ticket, seed, state transition) without collecting personal data. Use headless import, smoke and domain tests in CI. Visual, touch, browser storage, audio and lifecycle tests manual initially. Document tests not run. Use branch-specific builds only after owner approves publishing workflow.

## Security and maintenance

Repository public only with informed choice; all content shipped to browser is inspectable. No API keys or signed APK keystore in repo. GitHub Actions permissions least privilege, no `pull_request_target`, no PR deployments. Verify downloaded engine checksum, pin action versions and move to audited commit SHAs before accepting untrusted contributions. No forced pushes or destructive migrations. Keep builds out of Git, use Pages artifact or release attachment. Audit licences, maintain changelog and version tags; don't add build systems/frameworks unnecessarily.
