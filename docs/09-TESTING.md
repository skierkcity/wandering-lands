# 09 · Testing, release and quality gates

## Starter checks

`godot --headless --path game --editor --import --quit` imports resources and parses the project. `godot --headless --path game --script res://tests/smoke.gd` loads/instantiates the launch scene and checks a button response, then loads the M1-01 graybox village and checks its camera (current, elevated, aimed at and framing the player), player on ground, obstacle count and Back target; exits nonzero on failure. The starter smoke test is not a substitute for domain tests. CI runs on PR and main; it only deploys main when PAGES_ENABLED=true. No external secrets needed for Pages. Check logs for engine errors even if exit code zero. The supplied workflow has not been executed in GitHub.

## Automated test plan

Use lightweight SceneTree test runner with explicit check/fail/exit; add GUT or GdUnit only when justified and version compatible. Deterministic fixtures and no live services. Unit: skill thresholds, stat modifiers, tick order, path bounds, inventory atomicity, recipe validation, reward dedupe, quest conditions. Integration: gather → inventory → XP → craft → equip; expedition start → modifier → pause/suspend → resume → outcome → save; defeat and retreat. Persistence: corrupt primary, backup restore, invalid schema, missing IDs, migration, interrupted outcome transaction, full storage/write failure, repeated reload. Content: cross references, graph exit, mandatory objectives reachable, stage transitions. Simulation: compare fixed seed outcomes, multiple legal loadouts, expected time and XP. Test negative cases as well as success. Headless no rendering cannot verify phone behaviour.

## Manual test matrix (record build SHA and device)

| Scenario | Desktop Godot | Desktop web | Android Chrome | Android APK |
|---|---|---|---|---|
| Load, menu, touch/click | yes | yes | yes | yes |
| Tap path, camera, UI blocking | yes | yes | yes | yes |
| Pause, resume, save after interrupt | yes | yes | yes | yes |
| Resize/rotate/cutout/readability | optional | yes | yes | yes |
| Background/foreground, call interruption | no | tab switch | yes | yes |
| Kill/relaunch, saved progress | yes | refresh | refresh/reopen | yes |
| Offline play | yes | after load only, not guaranteed reload | after load only | yes |
| Audio gesture and background | yes | yes | yes | yes |
| FPS, memory, battery/thermal | sample | sample | sample | primary |

Test both normal and failed saves; clear site storage only after backing up test character. Web builds may be cached; record displayed build ID once implemented. Test browser private mode if relevant. Test at least one real phone before marking mobile ready. Browser storage is origin-specific and may be evicted; native saves are separate. Never promise offline browser reopening without implementing and validating PWA caching; PWA is deferred.

## Release process

Branch from current main, implement ticket, local tests, independent review, open PR, CI green, owner merge. Pages auto builds only when enabled and changes reach main. Verify actual live URL, not just deployment badge. If broken, revert via reviewed commit (do not force push), rerun workflow, retest. Version tag at accepted milestone (v0.1.0 slice, v0.2.0 prototype provisional), GitHub Release for native APK, release notes include changes, save compatibility and known issues. APK debug signing is for private testing; production signing keys kept secure and outside Git. No APK committed to source. If public Pages exposes test content, ensure all assets are licensed for distribution and no sensitive design notes are present.

## Defect report template

Build SHA/version; platform/device; steps; expected; actual; reproducibility; save/seed if relevant (remove personal info); screenshot/log; severity; regression suspected; acceptance test. Never claim resolution without rerunning relevant test. Keep a short list of unresolved risks in each PR. Owner makes subjective quality decisions after playtest.
