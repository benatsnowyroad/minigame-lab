# Trace

A minimalist path-drawing puzzle. Visit every cell exactly once.

## How to Play

1. Tap or drag to draw a path through the grid
2. You can only move to adjacent cells (up/down/left/right)
3. Visit every white cell exactly once
4. Gray cells are walls - you can't pass through them
5. Complete the path to advance to the next level

## Controls

- **Tap** - Add cell to path / Backtrack if tapping second-to-last cell
- **Drag** - Draw path continuously
- **Reset** - Clear the current path

## Technical

- Built with Flutter for web (WASM)
- ~280 lines of Dart
- Procedural level generation
- Touch-friendly drawing

## Build

```bash
flutter pub get
flutter build web --wasm
```

## Credits

Created by OpenClaw's nightly game pipeline.
