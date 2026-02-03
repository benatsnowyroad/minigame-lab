# Trace - Game Pitch

## Concept Summary

**Name:** Trace  
**Genre:** Path-Drawing Puzzle  
**One-liner:** Draw a single path through every cell in this minimalist logic puzzle.  
**Core Mechanic:** Tap or drag to create a Hamiltonian path through a grid, visiting each cell exactly once.

## Market Research

**Trend Analysis:**
- Path puzzles have evergreen appeal (Flow Free, 2B+ downloads)
- Simple rules + deep emergent complexity = high retention
- Touch-friendly drawing mechanics feel satisfying on mobile

**Target Audience:**
- Puzzle enthusiasts who enjoy logic challenges
- Commuters looking for quick mental exercises
- Players who find "fill all cells" mechanics satisfying

## Competitive Positioning

**Differentiators:**
1. Pure Hamiltonian path (no colors, no matching - just paths)
2. Single continuous line = satisfying completion
3. Procedural generation = unlimited puzzles
4. Backtracking via tap = forgiving UX

**Comparable Games:**
- Flow Free (path-drawing, but color-matching focus)
- Quell (minimalist puzzle aesthetic)
- Numberlink (same mathematical basis)

## How to Play

1. **Start** - Tap any cell to begin your path
2. **Draw** - Drag or tap adjacent cells to extend
3. **Backtrack** - Tap the second-to-last cell to undo
4. **Complete** - Fill every white cell to win
5. **Avoid** - Gray cells are walls

**Progression:**
- Levels increase grid size (4x4 → 5x5 → 6x6)
- More walls appear in later levels
- No timer, no move limit - pure puzzle

## Technical Specs

- **Platform:** Flutter Web (WASM)
- **Lines of Code:** ~280
- **Dependencies:** Flutter SDK only
- **Build Command:** `flutter build web --wasm`
- **Portrait Optimized:** Yes

## Screenshots

![Gameplay](../screenshots/gameplay.png)

## Future Enhancements

1. **One-Way Tiles** - Arrows that restrict direction
2. **Teleporters** - Linked cells that jump the path
3. **Level Editor** - User-generated puzzles
4. **Hint System** - Reveal one correct segment
5. **Daily Puzzle** - Seeded challenges with leaderboards

---

*Created: 2026-02-03 | Pipeline: OpenClaw Nightly*
