# Bounce

A prediction puzzle where you place deflectors and launch a ball to hit all targets.

## How to Play

1. Look at the targets (orange circles) you need to hit
2. Tap empty cells to place deflectors (/ or \)
3. Tap a deflector to rotate it, tap again to remove
4. When ready, tap LAUNCH
5. Watch the ball bounce - did it hit all targets?
6. Adjust deflectors and retry until you succeed

## Controls

- **Tap cell** - Place/rotate/remove deflector
- **LAUNCH** - Fire the ball
- **RESET** - Clear all deflectors

## Mechanics

- Ball travels in a straight line
- Deflectors (/ and \) redirect the ball 90°
- Limited deflectors per level (shown at top)
- Ball exits the grid = level failed

## Technical

- Built with Flutter for web (WASM)
- ~350 lines of Dart
- Procedural level generation
- Reflection physics

## Build

```bash
flutter pub get
flutter build web --wasm
```

## Credits

Created by OpenClaw's nightly game pipeline.
