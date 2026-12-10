# 02 · Game design specification

## Player loop

At settlement: inspect journal, select destination and an authored objective, preview estimated length and danger, choose loadout, optionally craft supplies. Embark: initialise seeded expedition state and checkpoint immediately. Adventure: explore connected rooms/areas, gather, resolve dialogue/puzzles and tactical encounters, choose from modest temporary modifier options. Conclude: objective complete, voluntary retreat or defeat. Resolve outcome once, persist rewards and world changes, remove temporary modifiers and return to safe location. Present accomplishments and Save & Rest as the primary action; no auto-restart. Optional settlement activity remains accessible.

Player may pause and save anywhere, including before a choice or during combat; no progression while absent. Travel times are estimates, not timers. A run can be resumed after an interruption. Voluntary retreat is not the same as suspending; clearly explain any unearned objective rewards before retreat.

## Character and builds

Classless: no permanent archetype choice. Proposed six prototype skills: Arms (melee proficiency), Defence, Lore (magic/knowledge), Gathering (forest/mine), Craft (equipment and supplies), Wayfaring (navigation and obstacles). Names and grouping are provisional; use three initially (Arms, Gathering, Craft). Separate skill rank from base stats, weapon damage and temporary modifiers. Initial base stats: health, attack, defence, action points/cooldowns if needed. Each rank grants a defined unlock or modest improvement. Avoid mandatory investment in all skills to progress.

Example archetypes: wandering monk (staff, defence, support), knight (mace/sword, guard, armour), scholar (lore, ranged magic), forester (bow, tracking, gathering), artisan (craft/equipment). Vertical slice supports two distinct weapons and two complementary approaches; no formal classes or special-case class logic. Equipment slots initially main hand, body, accessory; expand only if useful. Inventory stores stable IDs and quantities; slot limit and stacking rules explicit. No gear durability in prototype. Basic currency and barter later, not a mandatory loop.

## Permanent progression

XP earned for meaningful skill use and first-time discoveries, not only kills. First-time milestone IDs prevent duplicate bonuses. Ordinary repeated actions grant smaller predictable XP; caps or diminishing gains on low-level tasks should be transparent, not hidden. Initially use a small rank ladder (1–5), hand-tuned thresholds e.g. cumulative 0/40/100/190/320, as a balancing hypothesis. Do not add 99 levels or exponential grind. Permanent power is deliberately modest and bounded; new recipes, routes and tactics are often more useful than raw damage. Ensure a competent low-level hero can win with sound play; no requirement to farm failed runs.

## Temporary run progression

Modifiers earned at authored milestones, e.g. choose one of two after the first encounter. Temporary buffs only exist inside the current expedition and are serialized when suspended. Choices have meaningful alternatives, not universally superior tiers. Example: Staff Sweep (hits adjacent foe every third attack) versus Steadfast (guard restores a small amount of defence). Data-driven conditions and effects with explicit stacking order, caps and source tracking. Avoid multipliers that grow uncontrollably. A choice must not require a reroll, payment, or rapid response. Seeded random options can vary within authored pools; objective rewards are known in advance; no rare-drop farming as main progression.

## Combat

Proposed model: pausable fixed-step tactical simulation, initial tick 0.5 s (tunable). Tap target; basic attacks occur at weapon interval while in range; three active actions maximum at first (attack/interact, guard, technique), plus pause and inventory. Movement grid is authoritative, presentation interpolates. Commands validated at tick boundaries; action ordering deterministic, tie-breaking by stable actor ID. Enemy FSM: idle, alert, approach, attack, retreat, defeated. Telegraph special attacks; no twitch requirements. Prototype formula: effective damage = max(1, base_attack + weapon_bonus - target_defence), guard reduces next hit by a bounded amount, no crits or accuracy RNG until basic tactics are fun. Test melee distance, obstacles, cooldowns and targeting. Health cannot drop below zero; defeated actors cannot act. Avoid combat after pause, suspend or defeat. No automatic action when returning from background until player resumes.

Death: end current run and return safely; keep already-earned permanent skill/discovery progress, lose only temporary run effects and explicitly designated unbanked optional finds. Core quest rewards only on completion. Never lose equipped permanent items. Defeat is a learning opportunity; report cause and options without prompting immediate retry. Exact consequences require owner approval before M3.

## Gathering and crafting

Nodes have type, minimum rank, required tool if applicable, finite yield per expedition, duration in ticks, reward and XP. No waiting for regeneration in settlement or idle farming. A node can be used through a safe command, cancelled without duplication, and leaves visible state. Example: collect 2 branches and 1 ore to craft a basic iron-headed staff (provisional recipe). Crafting uses known recipes at compatible stations; validates all ingredients, removes inputs and grants output atomically or does nothing. Full inventory handling explicit. Gathering should be purposeful: new deposit discovery, quest objective, preparation or equipment improvement. Noncombat objectives should eventually provide viable progression.

## Economy and inventory

For vertical slice: deterministic resource drops, crafted/purchased basic equipment, no fluctuating prices or trading simulation. For prototype: small NPC shops, known prices, currency earned through quests and expeditions, material sinks through recipes. Compare expected resources per adventure versus cost of useful upgrade; keep resource requirements low. Every item has purpose and understandable source. No time-gated shop stock, random purchase crates, real-money purchases or rarity treadmill. Optional equipment comparison shows effects, requirements and what will be lost/gained. Do not delete quest-critical items; recovery paths explicit.

## Expeditions and geography

Handcrafted region graph: nodes are rooms/encounters with authored connections; choose seeded variants from compatible encounter pools. A region is not an infinite procedural maze. Every objective has a reachable resolution and a safe conclusion. Validate graph connectivity and encounter bounds. Run budget expressed as room/encounter count, not wall-clock deadline. Short (2–5 min): 1–2 nodes; medium (5–15): 2–4; major (15–25): 4–6; actual time measured through playtests and adjusted. Longer adventures optional, resumable. Avoid escalating global difficulty with elapsed real time. Difficulty driven by chosen destination, encounter design and player decisions.

## Rewards and closure

Predictable primary objective reward plus limited optional finds, progress recorded in an outcome record keyed by expedition ID. Settlement return clears temporary state only after reward transaction committed. Save & Rest persists and returns to a quiet title screen (on web do not try to close browser tab). Do not show near-completion XP bars, next objective hooks or forced replay on outcome screen. Journal tracks quests and optional goals without infinite checklist pressure.

## Balancing procedure

Maintain a small dataset of expected encounter lengths, health loss, upgrade cost, XP and route duration. Simulate seeded battles, compare weapon options, test successful and failed paths. Change one variable group per iteration. Measure completion times and player perception on the phone. Reject any progression change that requires repeated trivial runs to access story. Avoid balancing around maximal engagement. See wellbeing and testing docs.
