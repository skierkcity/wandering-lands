# Changelog

## Unreleased

- Tap-to-move in the graybox village (M1-02): tap or click the ground and the hero walks there around houses, the well, trees and the fence. A yellow ring marks the destination; tapping an obstacle or outside the village shows a red X and the hero stays put. Tap again to change course, or tap the hero's own spot to stop. Dragging does not move the hero, and taps on Back never do. The camera follows the hero. Leaving the app stops the walk after the current step.
- Added an original waymarker stone project icon and Android launcher icons.
- Browser build: each deploy now uses a new game-data file name, so browsers load the newest build instead of a cached old one. The launch screen shows the build ID in the bottom-right corner (`build dev` outside the browser build).
- Graybox village scene (M1-01): primitive houses, trees and well, a placeholder hero, an elevated camera and an on-screen FPS readout. Open it from the launch screen with **Open graybox village**; **Back** returns. Nothing moves yet.
- Browser test build published at https://skierkcity.github.io/wandering-lands/ (launch scene only).
- Android debug export preset (arm64-v8a, landscape) for native device testing.
- Game fills the whole screen on wide phones (stretch aspect `expand`) instead of showing black bars.
- Licence: all rights reserved (`LICENSE`).

## 0.0.1 — starter (unverified)

- Initial scope, agent contract, backlog and deployment guide.
- Minimal launch scene and web export preset; CI smoke and optional Pages deployment template.
- No gameplay implemented. No engine execution or remote deployment performed when packaging this starter.
