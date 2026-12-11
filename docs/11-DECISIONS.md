# 11 · Decision log

Status legend: APPROVED = explicitly confirmed by owner (date recorded); DIRECTION = expressed by owner in discussion; PROPOSED = assistant design assumption requiring owner review; DEFERRED = explicitly outside initial scope proposal. No decisions are marked owner-approved merely because this starter exists.

| ID | Status | Decision / rationale | Review by |
|---|---|---|---|
| D01 | DIRECTION | Traditional RPG aesthetic, not anime; inspiration RuneScape/Guild Wars/Elder Scrolls | M1 |
| D02 | DIRECTION | Enjoy roguelite across-run growth, build your own hero, story/lore, mobile short play | M0 |
| D03 | DIRECTION | Avoid overly compelling continuous play; respect limited time | M0 |
| D04 | PROPOSED | Working title The Wandering Lands | before public release |
| D05 | PROPOSED | Offline classless single-player expedition structure; fixed authored world + variable encounters | M1 |
| D06 | PROPOSED | Godot 4.7.2 standard, Compatibility, GDScript; Android-first, browser test | M0 |
| D07 | PROPOSED | Landscape, elevated 3D, tap-to-move, pausable tick combat at 0.5 s | M1/M3 |
| D08 | PROPOSED | Six prototype skills, small rank caps, predictable milestone XP | M2 |
| D09 | PROPOSED | Retain permanent progress on defeat; lose limited explicitly unbanked finds | M3 |
| D10 | PROPOSED | Short expedition bands, finite campaigns, no exploitative retention features | M3/M4 |
| D11 | PROPOSED | Hearthford and quest placeholders; lore and religious themes require approval | M4 |
| D12 | APPROVED 2026-12-10 | GitHub Actions and Pages; owner chose a public repository (`skierkcity/wandering-lands`) and enabled Pages publishing from `main` | M0 |
| D13 | APPROVED 2026-12-10 | All rights reserved for now (`LICENSE`); public visibility is not open source. Revisit before accepting outside contributions | before contributions |
| D14 | DEFERRED | Multiplayer, cloud saves, monetisation, mod marketplace, procedural infinite world | after prototype |
| D15 | PROPOSED | Optional personal play settings, exact limits/overrides unspecified | M6 |

## Decision record template

ID/date; status; decision; alternatives considered; rationale; affected docs/code; migration or testing implications; owner approval evidence. Do not overwrite historical decisions silently: supersede with new ID and update references. At M0 owner should decide repository visibility and initial source licence, confirm engine/platform and title working status. At M1 confirm interaction/camera. At M2 approve exact skill names/rank curve. At M3 approve combat and death semantics. At M4 approve canon/tone. These are intentionally open rather than prematurely locked.
