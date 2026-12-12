# 09 · Testing, release and quality gates

## Starter checks

`godot --headless --path game --editor --import --quit` imports resources and parses the project. `godot --headless --path game --script res://tests/smoke.gd` loads/instantiates the launch scene and checks a button response, checks the launch build label reads `build dev`, then loads the M1-01 graybox village and checks its camera (current, elevated, aimed at and framing the player), player on ground, obstacle count and Back target, then runs the M1-02 navigation tests in `tests/navigation_tests.gd`: routing on `TileGrid` (path around a wall and the well with no corner cutting, blocked, out-of-bounds, start == target, unreachable, re-targeting, tile conversion); obstacle footprints exactly covering every obstacle mesh with no stray blocked tiles; tap picking (roof, well and tree-crown taps pick the obstacle, visible ground past an obstacle such as tile (-4, -10) picks the ground, and every walkable tile centre picks its own tile unless an obstacle really hides it); and simulated input on a live graybox (a Back tap reaches the button and not the world; drags, releases away from the press and canceled releases are not taps; a ground tap routes; a house tap is blocked). Exits nonzero on failure, including when the navigation test script fails to load. The starter smoke test is not a substitute for domain tests. CI runs on PR and main; it only deploys main when PAGES_ENABLED=true. No external secrets needed for Pages. Check logs for engine errors even if exit code zero. The workflow runs on GitHub (first green run 48518674590 on `main`, see roadmap M0-02); CI only runs `smoke.gd`, so new automated tests must be called from it.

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

Test both normal and failed saves; clear site storage only after backing up test character. Web builds may be cached. CI's web export renames the pack to `index-<short sha>.pck` (`tools/version_web_build.sh`) so every deploy has a new pack URL, and the launch scene shows `build <short sha>` bottom right (`build dev` for editor, headless and APK runs); record the displayed build ID in evidence. `index.html` can still be cached for up to 10 minutes (Pages `max-age=600`): a page loaded from that stale HTML asks for the previous pack, which no longer exists, and fails to load; reload after 10 minutes. To check locally: export, run `bash tools/version_web_build.sh build/web <7+ hex chars>`, serve `build/web` with a static server (e.g. `python -m http.server --directory build/web`) and confirm the build label. Test browser private mode if relevant. Test at least one real phone before marking mobile ready. Browser storage is origin-specific and may be evicted; native saves are separate. Never promise offline browser reopening without implementing and validating PWA caching; PWA is deferred.

## Release process

Branch from current main, implement ticket, local tests, independent review, open PR, CI green, owner merge. Pages auto builds only when enabled and changes reach main. Verify actual live URL, not just deployment badge. If broken, revert via reviewed commit (do not force push), rerun workflow, retest. Version tag at accepted milestone (v0.1.0 slice, v0.2.0 prototype provisional), GitHub Release for native APK, release notes include changes, save compatibility and known issues. APK debug signing is for private testing; production signing keys kept secure and outside Git. No APK committed to source. If public Pages exposes test content, ensure all assets are licensed for distribution and no sensitive design notes are present.

## Defect report template

Build SHA/version; platform/device; steps; expected; actual; reproducibility; save/seed if relevant (remove personal info); screenshot/log; severity; regression suspected; acceptance test. Never claim resolution without rerunning relevant test. Keep a short list of unresolved risks in each PR. Owner makes subjective quality decisions after playtest.
