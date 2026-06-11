# Stillhum

A minimal iOS meditation timer and brown-noise sleep app, built with SwiftUI for iOS 16+.

## What it does

- Meditation timer with selectable durations and gong signals
- Long-session brown noise player for sleep
- Audio keeps playing with the screen locked, in silent mode, and under Do Not Disturb (background `AVAudioSession`)
- Fully offline — no accounts, no network calls, no tracking

## Structure

```
Stillhum/
  Core/Audio/      AudioCoordinator, AudioSessionManager
  Core/Design/     Design system, app icon view
  Features/        Meditation timer, brown noise player
  Navigation/      ContentView
  Resources/       Sounds (gong, silence)
  Fonts/           Erewhon (SIL OFL)
```

## Building

Open `Stillhum.xcodeproj` in Xcode and run on a device or simulator (iOS 16+).

Note: `Stillhum/Resources/Sounds/brown_noise.wav` (~101 MB) is not committed
because it exceeds GitHub's 100 MiB file limit. Place any long brown-noise WAV
at that path to build with sound; the rest of the app works without it.
