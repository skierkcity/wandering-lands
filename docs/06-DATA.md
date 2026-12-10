# 06 · Content and data contracts

Status: illustrative contract; implement one type at a time with tests. JSON definitions under `game/data/<type>/`. IDs use lowercase snake_case, globally unique per type; never reuse deleted IDs. Runtime entities have unique instance IDs, separate from definition IDs. All files UTF-8; schema_version integer per data family or manifest. Numeric bounds explicit; no magic strings not in enum. Definitions are read-only after load. Data examples are not implemented yet.

## Core definitions

| Type | Required fields | Rules |
|---|---|---|
| Item | id, name, category, stack_limit, value, description | Nonnegative value, stack >=1; equipment unique or stack 1 |
| Equipment | item_id, slot, requirements, stat_modifiers, attack_ticks (weapon) | References skill IDs; no negative cooldown |
| Skill | id, name, rank_thresholds, unlocks | Thresholds strictly increasing, first 0 |
| Recipe | id, station, requirements, ingredients, outputs, xp | Positive quantities; nonempty inputs/outputs |
| Resource | id, skill_id, rank, action_ticks, yield, xp, uses | Valid items, finite nonnegative uses |
| Enemy | id, health, attack, defence, attack_ticks, behaviour, loot | Health >0, valid behaviour, loot amounts bounded |
| Modifier | id, name, trigger, effects, stacking, max_stacks | Explicit whitelist of triggers/effects, bounded stacks |
| Encounter | id, region_id, actors, resources, objective_tags, difficulty | Reachable spawn/exit, valid IDs |
| Region | id, name, nodes, edges, entry, exit, encounter_pool | Connected graph, guaranteed exit, objective achievable |
| Quest | id, prerequisites, stages, outcomes, rewards | Valid stage transitions and flags, guaranteed critical items |
| Dialogue | id, npc_id, nodes, options, conditions, actions | Valid node refs, no dead-end without exit |

### Example equipment and resource

```json
{"schema_version":1,"id":"oak_staff","name":"Oak staff","category":"weapon","stack_limit":1,"value":12,"description":"A sturdy walking staff.","equipment":{"slot":"main_hand","requirements":{"arms":1},"stat_modifiers":{"attack":3},"attack_ticks":3}}
```

```json
{"schema_version":1,"id":"fallen_branch","skill_id":"gathering","rank":1,"action_ticks":2,"yield":[{"item_id":"branch","quantity":1}],"xp":3,"uses":2}
```

### Example modifier and quest stage

```json
{"schema_version":1,"id":"steadfast","name":"Steadfast","trigger":"on_guard","effects":[{"type":"guard_bonus","amount":2}],"stacking":"replace","max_stacks":1}
```

```json
{"id":"find_marker","conditions":[{"type":"has_item","item_id":"marker_fragment","quantity":1}],"next_stage":"return_to_rowan","on_complete":[{"type":"set_flag","flag":"marker_found","value":true}]}
```

Conditions/actions must be implemented as validated enums with explicit handler functions, not eval. Unknown types fail validation; no arbitrary expressions. Rewards use one transaction with stable outcome ID and deduplication. Inventory removal validates total required quantities before mutation. Recipe requirements are skill rank and station, not arbitrary script.

## Save example (conceptual)

```json
{"schema_version":1,"content_version":"0.1.0","revision":7,"character_id":"hero_001","location":{"region_id":"hearthford","tile":[2,3]},"skills":{"arms":{"xp":40}},"inventory":[{"item_id":"branch","quantity":2}],"equipment":{"main_hand":"oak_staff"},"world_flags":{"marker_found":true},"quests":{"missing_waymarker":"return_to_rowan"},"active_expedition":null,"resolved_outcomes":["exp_001"]}
```

Active expedition record adds expedition_id, region/objective ID, seed, RNG/generator version, chosen layout, actor/resource state, player position/health, current tick, pending choice/action if any, modifiers, pending loot, resolved flags and status. Exact schema and migration strategy set at M2. Do not store object references or rely on scene serialization for saves.

## Validation checklist

Duplicate IDs; unknown references; out-of-range values; invalid enums; impossible recipe inputs; equipment slot/type mismatch; invalid rank requirements; invalid graph endpoints; unreachable exits or mandatory objectives; impossible quest transitions; missing dialogue links; incompatible save version; malformed JSON; unknown item on migration. Report file, ID and reason. Fail CI on critical errors, allow explicit warnings for content under development only. Add fixtures for valid and invalid cases.

## Balance tables to maintain

For each weapon: interval, damage, guard synergy, estimated turns to defeat each enemy. For each expedition: expected rooms, health loss, resources, XP, unique reward, duration median/range. For each recipe: inputs, available source, adventures needed, output benefit. Track low/high skill builds, failure rates and duplicate-reward scenarios. Start with hand-authored data; no Excel/database dependency. Add batch validator/simulator when data grows. Never hard-code item names in logic.
