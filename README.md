<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/logo-dark.png">
  <img src=".github/logo.png" width="160" height="160" alt="Bubble Lab icon: a soap bubble">
</picture>

# Bubble Lab

Personal practice: one SwiftUI screen with soap bubbles.<br>
Metal shaders, 120 Hz performance, animation, native sound and haptics, accessibility.

**iOS 26.4+** · **Swift 6** · **SwiftUI + Metal** · **no third-party libraries**

</div>

## Demo

[![Demo: the first 25 seconds](Demo/bubbles-demo.gif)](Demo/bubbles-demo.mp4)

These are the first 25 seconds. Full video, 73 s: [Demo/bubbles-demo.mp4](Demo/bubbles-demo.mp4).

## What this practises

- **Metal shaders in SwiftUI:** thin-film interference through `.colorEffect`, the background through a separate shader.
- **Performance:** a fixed physics step, a 120 Hz frame budget, quality tiers, measurements in Instruments.
- **Animation:** custom spring deformation of the bubbles, shared curves and transitions in `MotionTokens`.
- **Native sound and haptics:** the pop sound is synthesized in code and played through `AVAudioEngine`, vibration through Core Haptics.

## How to build

- Xcode 27.2, iOS 26.4+. Swift 6.
- Open `BubbleLab.xcodeproj` and run the `BubbleLab` scheme.
- The simulator builds with no setup. For a device, pick your own Team in Signing & Capabilities.
- Tests: `⌘U` (Swift Testing, 127 tests).

The project has no Run Script phases, packages, plugins, package macros or binary libraries. There are no third-party libraries at all: SwiftUI, Metal, Core Motion, Core Haptics and AVFoundation cover everything.

The debug panel (the button at the top left) turns on the HUD, virtual tilt, quality tiers, accessibility modes and film variants.

## Physics

- A custom simulation as a value type, no SpriteKit. A fixed 1/120 s step with interpolation, so motion is the same at 60 and 120 Hz, and deterministic for the same seed.
- Bubbles are pulled towards the centre (tilt moves the centre) and have drag against a divergence-free air flow.
- Contacts are resolved on positions (3 passes, 2 pt gap), so bubbles never overlap.
- Deformation: 2 numbers per bubble (a symmetric stretch tensor) and the exact solution of a damped spring. Frequency scales with radius as R^-1.5, like the shape oscillations of a drop.
- Physics step for 36 bubbles on iPhone 17: 39 µs.

## Film shader

- One `.colorEffect` for the whole layer. `Canvas` draws the discs and the red channel encodes the bubble index, so every pixel costs the same, with no loop over bubbles.
- Colour is computed as thin-film interference: a table (thickness × angle) is built at launch from the Airy formula and the CIE curves, and in the shader it is a single texture read.
- Film thickness: a 12 × 12 grid per bubble that the CPU updates 30 times a second (drainage, swirls, simplified from Ishida et al. 2020), plus a fine octave in the shader.
- On top: Fresnel, reflections of an imaginary studio, and a film rupture with an iridescent edge.

### What a frame costs

- **iPhone 17:** about 2.3 ms of GPU time per frame after the burst at the GPU's lowest clock (Metal System Trace, the difference with and without the film). The shader has not changed since, but the layers around it have: portraits and film now share one `drawingGroup`.
- **iPhone SE (3rd gen):** I don't have the device, so the SE simulator (Mac with M4) stands in. The film costs no dropped frames: the HUD shows 60 fps with and without it. The simulator cannot give a per-frame cost in milliseconds for the SE, because the Mac's GPU runs the shader, so I don't quote one.

### iPhone SE simulator

Release, 23 bubbles, quality tier `full`, values from the debug panel HUD during an automated run.

| Moment | Frame rate | Worst frame | Long frames |
|---|---|---|---|
| Calm scene with tilt, with and without film | 60 fps | 16.7 ms | 0 |
| Opening and burst | 59 fps | 38.2 ms | 3 |
| Popping bubbles | 60 fps | 16.7 ms | 0 |
| The last bubble | 60 fps | 16.7–33.3 ms | 0–1 |

### Final build on iPhone 17

iPhone 17, Release, Instruments Animation Hitches, manual runs. Apple considers a hitch time ratio under 5 ms/s good.

| Scenario | Hitch time ratio | Hangs |
|---|---|---|
| Launch and burst | 2.0 ms/s | none |
| Tilt, 40 s | 0.2 ms/s | none |
| Popping all bubbles | 2.7 ms/s | none |
| Replay and panel | 3.2 ms/s | none (longest pause 186 ms) |
| Low Power Mode, 60 Hz | 3.1 ms/s | none |

## Sound and haptics

- The pop sound does not come from a file: `PopSoundSynthesizer` builds it from three layers (a noise click through a high-pass, a tonal body, air through a band-pass).
- Pitch follows bubble size, and every call varies the tone slightly, so two pops in a row never sound the same.
- Buffers are prepared ahead and played through a pool of `AVAudioPlayerNode` on `AVAudioEngine`. Haptic feedback: `CHHapticEngine`.

## What is simplified

- No refraction of the portrait, no foam and no shared walls between bubbles.
- Contacts are checked over all pairs: for 40 bodies this is cheaper and simpler than a spatial hash.
- One touch at a time.
- If several frames in a row are late, the app drops to 60 Hz for 10 s.
- After a run of late frames the system can hold an extra frame in the buffer. In Low Power Mode this is most frames: 50 ms latency instead of 33 ms. That is added latency, not dropped frames.
- On a real device, performance was measured only on iPhone 17; the SE was checked in the simulator.

## Portraits

36 portraits of made-up people, generated with the `gpt-image-2.5-flare-c` model on 26.11.2026. I checked for likeness to real people by eye.

Code documentation: Product → Build Documentation (DocC).
