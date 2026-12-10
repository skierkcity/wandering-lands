# 04 · Art, audio and mobile UX

## Art direction

Traditional western medieval fantasy, inspired by the atmosphere of early 3D RPGs, not copying their assets. Low-poly geometry, readable silhouettes, restrained textures, earthy greens/ochres/grey stone, warm interiors, soft lighting, region-specific colour accent. Avoid anime proportions, neon UI, exaggerated particle effects, oversized flashy loot, constant celebration animations. Use flat or simple material shaders compatible with WebGL 2. Modular buildings (walls/roofs/doors), reusable humanoid rig, interchangeable equipment, simple creature silhouettes. Placeholder primitives acceptable through M3; art pass after mechanics validated.

Prototype asset budget (indicative): 1 humanoid rig, 2–3 creature meshes, 2 weapons, 3–5 modular structures, 10–15 props, 4–6 terrain materials, 30 icons, 6–10 animation clips, one settlement theme, one wilderness ambience, basic UI/combat/gathering sounds. Avoid high-poly asset packs with unsuitable licences. Maintain `13-ASSETS.md` register. Prefer GLB/glTF export from Blender, use scale 1 unit ~1 m and consistent origin/pivot. Keep source files outside runtime if unnecessary; store original editable art where licence permits. Compress textures; prefer 256–1024 px textures for small props initially. Profile before optimising.

## Screen and controls

Landscape first, responsive safe area, nominal 1280×720 canvas, UI scales to actual display; test small phones and browser resize. Touch tap-to-move, tap object/actor to select/interact, tap action button for explicit combat choices. Camera elevated orbit; pinch zoom and two-finger rotate only after basic taps work. Avoid gesture conflicts: UI consumes pointer events, world does not receive them; distinguish taps from drags, allow cancelling path. Desktop mouse controls mirror touch; no mandatory keyboard. Use clear selected target, destination marker and blocked-path feedback. At least ~48 dp equivalent touch targets, measured on device; text readable without pinch. Pause always visible, accessible even when dialogue/modal open. No tiny inventory slots in initial UI.

## Screen flow

Title/Continue/New (confirm before deleting saves) → settlement → journal or expedition picker → prepare → adventure HUD → outcome → Save & Rest or return to settlement. Pause overlay: resume, save & rest, settings, optional retreat with explanation. Loading states report progress without interaction prompts. No notifications after quit. In browser save-and-rest returns to title; native may return to title too. On resume show recap and current objective, not offers or absence rewards.

HUD: compact health, target and current objective; bottom action bar; pause; optional session clock. Menus: inventory, equipment, skills, journal, map, crafting, settings. Build only required screens per milestone. Dialogue and journal use short paragraphs, user-controlled advance, no voice required. End screen: factual accomplishments, result, time spent, confirmation of save, primary rest button. Do not expose hidden outcome hooks that pressure continuation.

## Accessibility and comfort

Readable scalable fonts; strong contrast, no information encoded solely in colour, separate audio sliders, toggle camera motion/shake, reduced effects, clear icons with text labels, subtitles/text for audio clues. No timed reading or reflex requirement. Test left/right-handed reach, accidental taps, display cutouts, keyboard fallback. Use focus navigation where practical. No flashing or unnecessary haptics; optional vibration disabled by default. Respect OS background/pause.

## Audio

Ambient loops for river/forest/village, restrained acoustic regional themes, distinct combat and interaction sounds, subtle outcome cue. Separate music/SFX/ambient/master controls. No sound while backgrounded; avoid autoplay surprises in web, unlock audio through player gesture. No prolonged repeated loot chime. Use original/licensed music and record attribution. Audio is polish after core loop, but placeholder cues may support clarity.

## Performance targets (provisional)

Native: stable ~30 FPS minimum during normal slice, 60 if comfortably supported; measure with profiler on target phone. Browser: playable on desktop and Android Chrome with WebGL 2; lower visual quality acceptable. Short loading transitions, target under 5 s after assets cached; first load measured separately. Initial compressed download target under 50 MB if feasible (engine overhead included). No mandatory streaming or external CDN. Record FPS, memory, thermal/battery observations, crashes and input latency; tune based on evidence rather than promised metrics.
