# 00 · Setup and deployment walkthrough (Windows)

This guide assumes a native Windows workstation, existing T3 and a GitHub account, with Android as target. No account actions have been performed. Use PowerShell for commands; if T3 uses WSL, configure agents and Godot in that same environment instead. Keep this guide alongside README.

## 1. Prerequisites

- [Git for Windows](https://git-scm.com/download/win), [GitHub CLI](https://cli.github.com/) (optional but useful), [Godot 4.7.2 standard](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable) Windows 64-bit zip for x64 PCs (ARM64 if appropriate).
- Extract Godot somewhere stable, e.g. `C:\Tools\Godot\`. Use the console executable for command-line work. Add its directory to your user PATH and optionally create a `godot` command wrapper, or use its full path. Do not rename/move the paired engine executables independently.
- Open a new terminal after PATH changes; test `git --version`, `gh --version` (if installed), `claude --version`, `codex --version`. In T3 choose the native Windows environment if that's where Godot is installed. Use Settings → Providers to verify both agents/sign in; follow provider prompts. See https://t3.codes/docs/install, https://code.claude.com/docs/en/quickstart and https://developers.openai.com/codex/cli if either CLI is missing. Each agent needs its own valid account/authentication; T3 doesn't supply subscriptions.
- In PowerShell set the actual engine path (adjust example for your extracted folder):

```powershell
$Godot = 'C:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe'
& $Godot --version
```

If this fails, locate the console executable with Explorer and replace the path. The displayed version should begin `4.7.2.stable`. To make `godot` available globally, create a `godot.cmd` in a directory on PATH with `@"C:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe" %*` using your actual path. Reopen T3 so its environment sees PATH. The wrapper is optional; agents can use the full path instead.

## 2. Extract and initialise Git

Extract the starter ZIP into a normal development folder such as `C:\Projects\wandering-lands`. The folder containing README.md, AGENTS.md, game/ and .github/ is the root. Avoid OneDrive-synced folder for builds. Ensure hidden `.github`, `.gitignore`, `.gitattributes` files are present. Do not put ZIP inside repository or create a nested repo.

```powershell
cd C:\Projects\wandering-lands
git init -b main
git status
git add .
git diff --cached --stat
git commit -m "chore: initialise Wandering Lands project scope"
```

If Git requests identity, configure `git config user.name "Your Name"` and `git config user.email "YOUR_GITHUB_NOREPLY_EMAIL"` using the actual address from GitHub Settings → Emails. Review staged files for secrets or personal data before committing.

## 3. Run Godot locally

Open Godot Project Manager → Import → choose `game/project.godot`. Open, ensure renderer Compatibility, press F5. Expected: a simple dark green launch scene labelled The Wandering Lands and a Test input button that changes status text. This is a deployment proof, not the RPG itself.

Install matching export templates using Editor → Manage Export Templates (or equivalent version-specific menu) → Download and Install; choose 4.7.2 stable. The CI workflow uses official pinned template archive independently. From repository root:

```powershell
& $Godot --headless --path game --editor --import --quit
$LASTEXITCODE
& $Godot --headless --path game --script res://tests/smoke.gd
$LASTEXITCODE
```

Both should return 0; examine errors even if exit 0. If `godot` wrapper exists, use that instead. If the scene or smoke fails, give logs to agent M0-02, don't proceed to gameplay until fixed.

## 4. Create GitHub repository and push

Decide visibility: GitHub Free Pages normally requires public source repository. Public means anyone can read source and assets and visit test site. A private repo may require paid plan for Pages and does not automatically make the deployed site private. If privacy matters, stay private and test using local LAN or debug APK rather than publishing until chosen. Do not add a source licence blindly. No licence is supplied in this starter.

Go to https://github.com/new, choose `wandering-lands`, select public or private deliberately, do NOT initialise README/gitignore/licence (local files already exist). Create repository. Then:

```powershell
git remote add origin https://github.com/YOUR_USERNAME/wandering-lands.git
git push -u origin main
```

Replace username. Authenticate in browser via Git Credential Manager or `gh auth login`; no PAT in command history. Alternative with GitHub CLI, instead of website + remote commands (replace `--public` with `--private` if chosen):

```powershell
gh auth login
gh repo create wandering-lands --public --source=. --remote=origin --push
```

Check GitHub shows README, docs and game folder; Actions tab should show validation workflow. If first push before Pages configured, deployment is intentionally skipped. Do not run both remote creation methods. No commit of generated `.godot`, `build/`, binaries or keystores.

## 5. T3 and first agent tasks

Open repository root folder in T3 desktop project list (drag folder or use `t3 app .` from root if CLI installed). Check branch is main and both providers work. Start Claude thread with Prompt A in `10-AGENT-WORKFLOW.md`. Ask it to verify local M0-01/M0-02 and report blockers. Create a branch if it needs fixes (e.g. `git switch -c chore/m0-bootstrap`). Open separate Codex thread for Prompt B review after Claude stops editing. Same branch can be reviewed sequentially, otherwise distinct worktrees. Review diff in T3; commit, push branch, open PR and merge after checks. No direct agent auto-push/merge. If both agents cannot find Godot, provide absolute path and environment. Use one active implementation at a time until comfortable.

## 6. Enable GitHub Pages

Repository Settings → Pages → Build and deployment → Source: GitHub Actions. Then Settings → Secrets and variables → Actions → Variables tab → New repository variable: `PAGES_ENABLED` value `true`. This deliberately enables deployment. The supplied workflow uses official GitHub Pages actions, read-only build permissions, separate deploy job with pages/id-token write, and downloads engine/templates with SHA-256 verification. It runs on PR and main, but only builds/publishes web when main and variable is true.

Go to Actions → Build and test → Run workflow → main → Run workflow (manual). After green build/deploy, Settings → Pages shows live URL, normally `https://YOUR_USERNAME.github.io/wandering-lands/`. Open it in Chrome on desktop then on phone. Tap Test input and confirm feedback. Use actual URL from Pages or deployment job. On later merges to main, game rebuilds automatically. PRs validate import and smoke, but do not publish. If deploy fails, inspect failed step in Actions. Common causes: Pages source not set, repo visibility/plan, template download, wrong export preset, disabled Actions permissions, engine mismatch. The starter workflow is untested end-to-end; first successful run is M0-03 acceptance. If template archive downloads (~1.2 GB) are slow, add verified cache in later ticket; do not weaken checksum.

## 7. Manual web fallback (if CI needs debugging)

Godot editor Project → Export → select Web preset. Ensure Compatibility renderer, Thread Support off, GDExtension support off. Export to `build/web/index.html` outside `game/`; create folder first. From root with templates installed:

```powershell
New-Item -ItemType Directory -Force build/web | Out-Null
& $Godot --headless --path game --export-release Web "$PWD/build/web/index.html"
```

Use Godot's browser run option or a local HTTP server (if Python installed):

```powershell
python -m http.server 8000 --directory build/web
```

Open http://localhost:8000/ on PC; for phone on same trusted Wi-Fi use PC LAN IP and allow firewall only if intended. Do not expose server to internet. Do not open index.html via file://. Preserve all exported files with original names. Browser needs WebGL 2 and WebAssembly; on phone performance may differ from APK. If Pages blank, inspect browser console/network for failed .wasm/.pck, confirm export location and thread support. Ctrl+F5 can help stale cache; don't clear site storage without considering saves. Single-threaded export avoids special cross-origin isolation headers. No PWA/offline web reload guarantee. Pages test build is public when deployed in ordinary public Pages mode.

## 8. Native Android testing

Install OpenJDK 17 and Android SDK using Android Studio SDK Manager. Follow the version-specific official requirements (https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html); install listed platform/build tools, platform-tools/adb and any required NDK/CMake if using Gradle. In Godot Editor Settings → Export → Android, set Java SDK Path and Android SDK Path (often `%LOCALAPPDATA%\Android\Sdk`). Install matching Godot templates. Project → Export → Add → Android; choose unique reverse-domain package name e.g. `com.yourname.wanderinglands`, landscape orientation, debug signing and arm64-v8a for modern phone. Keep debug keystore and signing info outside repo; never commit export_credentials.cfg. Export debug APK to `build/android/wandering-lands-debug.apk`.

On phone enable developer options and USB debugging only when needed, connect USB and accept PC fingerprint. Check `adb devices`, then `adb install -r build/android/wandering-lands-debug.apk` (from root; use full adb path if not on PATH). Or transfer APK to phone and install through permitted installer; restore security settings after testing. If signature differs from existing app, do not uninstall without backing up saves. Test orientation, tap button, switching apps and returning. Later upload debug APK to a GitHub Release only if intentionally sharing; no production key needed for personal test. Native and web saves are distinct. M0-04 complete only after physical test.

### Owner workstation: per-user toolchain (installed 2026-12-10, no admin rights)

Everything below lives in the user profile, so no installer, UAC prompt or system PATH change is involved. Each download was checked against its publisher's checksum.

| Component | Location | Source / check |
|---|---|---|
| Temurin JDK 17.0.21.1+2 (portable zip) | `%LOCALAPPDATA%\Programs\Temurin\jdk-17.0.21.1+2` | Adoptium API, SHA-256 |
| Android cmdline-tools 24.0 | `%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest` | dl.google.com repository manifest, SHA-1 |
| `platform-tools` (adb 37.0.3), `build-tools/35.0.1`, `platforms/android-35` | `%LOCALAPPDATA%\Android\Sdk` | SDK licences accepted; installed with `android --no-metrics --sdk=<sdk> sdk install <pkg>` (cmdline-tools 24 deprecates `sdkmanager` in favour of `android.exe`, which collects usage metrics unless `--no-metrics` is passed) |
| Godot 4.7.2 export templates (Android + Web only) | `%APPDATA%\Godot\export_templates\4.7.2.stable` | godot-builds release, same SHA-256 as CI |
| Debug keystore (`androiddebugkey` / `android`) | `%APPDATA%\Godot\keystores\debug.keystore` | generated locally with `keytool`; never commit |
| GitHub CLI 2.106.1 (portable) | `%USERPROFILE%\.local\share\gh-cli`, wrapper `%USERPROFILE%\.local\bin\gh.cmd` | cli/cli release, SHA-256 |

NDK and CMake are not installed: they are only needed for Gradle (custom) Android builds, which this project does not use. Godot Editor Settings → Export → Android point at the JDK, SDK and debug keystore above (edit them only while the editor is closed, or it overwrites them on exit). The project enables `rendering/textures/vram_compression/import_etc2_astc`, which Android export requires. Godot warns that no build-tools match target SDK 36 and falls back to 35.0.1; this is harmless. The Android preset is deliberately `runnable=false`: a runnable Android preset makes every editor/headless run poll `adb devices`, and in agent sandboxes where loopback connections to closed ports are not refused, `adb` then hangs forever, blocking the standard import/smoke commands. Install APKs with `adb install` instead of the editor's one-click deploy (or set Runnable temporarily in Project → Export, without committing it). Headless debug APK export from the repository root:

```powershell
New-Item -ItemType Directory -Force build/android | Out-Null
godot --headless --path game --export-debug Android "$PWD/build/android/wandering-lands-debug.apk"
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build/android/wandering-lands-debug.apk
```

## 9. Daily work

`git switch main`, `git pull --ff-only`, `git switch -c feat/m1-01-graybox`; use T3 prompt C/D. Review, test, commit, push branch (`git push -u origin feat/m1-01-graybox`), create PR on GitHub or `gh pr create`, independently review, owner merge, check Pages build and test on phone. Update changelog/roadmap/playtest. Before moving to another milestone, confirm acceptance criteria. See `10-AGENT-WORKFLOW.md` for exact prompts. Keep repo as durable context; agent threads are expendable.

## 10. Troubleshooting and verification

- Engine unavailable in T3: use same native environment, restart after PATH change, pass absolute console path. Avoid WSL/Windows executable mismatches.
- Web export missing templates: install matching version; validate Web preset name exactly `Web`.
- Workflow failure: read first actual error, not just final exit code. If deployment skipped verify PAGES_ENABLED and branch main. Workflow changes on PR never deploy.
- No web access on phone: check actual Pages URL, WebGL support, browser console, cache; native APK may work even if browser doesn't.
- Git rejected push: confirm correct remote/authentication and branch; do not force push.
- Uncertain agent edits: inspect diff, keep original checkpoint, review on separate thread; revert unmerged changes carefully.

The initial scene and workflow are starter code, not verified engine builds. Record the first successful local, CI, web and APK tests as M0 evidence. This document intentionally prioritises getting a thin end-to-end pipeline working before building gameplay.
