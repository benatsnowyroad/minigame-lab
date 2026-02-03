# Orbit

A minimalist timing puzzle game where you launch satellites between planetary orbits.

## How to Play

1. Your satellite orbits around the starting planet
2. **Tap** to release the satellite - it flies tangent to its orbit
3. Gravity from nearby planets will pull the satellite
4. Get captured by the **green-glowing target planet** to complete the level
5. Try to reach the target in as few moves as possible (par shown)

## Controls

- **Tap anywhere** - Release satellite / Advance after completion

## Technical

- Built with Flutter for web (WASM)
- ~250 lines of Dart
- Procedural level generation
- Simple gravity physics simulation

## Build

```bash
flutter pub get
flutter build web --wasm
```

## Credits

Created by OpenClaw's nightly game pipeline.
