# Winter Racing

SwiftUI + SceneKit iOS game for a landscape-only winter drift experience. The project uses no third-party runtime libraries.

## Build with XcodeGen

On macOS install XcodeGen, then run:

```bash
brew install xcodegen
xcodegen generate --spec project.yml
open WinterRacing.xcodeproj
```

The generated project targets iOS 16.0 or newer, includes the entire `Resources` folder in the app bundle, and restricts the interface to Landscape Left and Landscape Right. `Info.plist` is included for the same orientation settings when the project is generated in CI.

## Build with Codemagic

`codemagic.yaml` installs XcodeGen, creates `WinterRacing.xcodeproj`, signs the app with the Codemagic iOS signing integration, and builds an IPA. Add your Codemagic App Store Connect credentials and set `CM_NOTIFY_EMAIL` in the workflow environment before a signed App Store upload.

## Resource loading

`ResourceLocator.swift` first searches the expected subdirectory and then falls back to a flat bundle lookup. This is used for the car, hands, logo, engine, tire sound, UI WAV files, OBJ road tiles and `colormap.png`. Road materials are also assigned the resolved colormap image after SceneKit loads the OBJ/MTL pair, so the texture remains available when the resource folder is flattened by a build system.

## Included resources

- `bmw.usdz` — BMW M4 CSL player car.
- `wheel_hands.usdz` — driver hands source. Wheel-named nodes are filtered out, leaving hands attached to the native BMW steering wheel.
- `engine.mp3` — 0–3 seconds for start-up and 14–18 seconds for the driving loop.
- `tire_skid.mp3` — looping tire skid sound controlled by rear slip angle.
- `logo.png` — Winter Racing menu logo.
- `UIAudio/click1.wav`, `UIAudio/switch1.wav`, `UIAudio/rollover1.wav` — PCM 16-bit, mono, 44.1 kHz UI sounds compatible with `AVAudioPlayer` on iOS.
- `Roads/*.obj`, `Roads/*.mtl`, `Roads/Textures/colormap.png` — Kenney City Kit Roads resources.
- `Resources/RESOURCE_MANIFEST.txt` — exact OBJ, MTL and UI resource names from the supplied archives.

Author link in the About screen: https://t.me/vibecodefreak
