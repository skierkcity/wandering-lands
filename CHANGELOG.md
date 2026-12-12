# Changelog

## Unreleased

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
