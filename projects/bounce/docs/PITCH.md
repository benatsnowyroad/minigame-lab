# Bounce - Game Pitch

## Concept Summary

**Name:** Bounce  
**Genre:** Prediction Puzzle  
**One-liner:** Place deflectors, launch a ball, and watch your plan unfold.  
**Core Mechanic:** Position mirror-like deflectors on a grid, then launch a ball to hit all targets through reflections.

## Market Research

**Trend Analysis:**
- "Plan then execute" games have loyal fanbases (The Incredible Machine, Bridge Constructor)
- Reflection puzzles are intuitive but challenging
- Minimal graphics + clever mechanics = indie hit formula

**Target Audience:**
- Strategy puzzle enthusiasts
- Players who enjoy planning and optimization
- Fans of physics-adjacent brain teasers

## Competitive Positioning

**Differentiators:**
1. Pure reflection mechanics (no complex physics)
2. Limited deflectors = resource management puzzle
3. Instant feedback loop - see your solution play out
4. Procedural levels with guaranteed solvability

**Comparable Games:**
- Laser Labyrinth (reflection, but lasers)
- The Incredible Machine (plan-then-execute)
- Cut the Rope (physics puzzle, similar satisfaction)

## How to Play

1. **Survey** - Identify the targets (orange circles)
2. **Plan** - Mentally trace possible ball paths
3. **Place** - Tap cells to add deflectors (/ or \)
4. **Rotate** - Tap deflectors to change orientation
5. **Launch** - Fire the ball and watch
6. **Iterate** - Adjust and retry until all targets hit

**Scoring:**
- Fewer deflectors used = better solution
- Some levels have multiple valid solutions

## Technical Specs

- **Platform:** Flutter Web (WASM)
- **Lines of Code:** ~350
- **Dependencies:** Flutter SDK only
- **Build Command:** `flutter build web --wasm`
- **Portrait Optimized:** Yes

## Screenshots

![Gameplay](../screenshots/gameplay.png)

## Future Enhancements

1. **Moving Targets** - Targets that patrol paths
2. **Splitters** - Deflectors that split the ball in two
3. **Portals** - Teleport the ball across the grid
4. **Time Attack** - Limited time to place and launch
5. **Solution Replays** - Share your solution as a GIF

---

*Created: 2026-02-03 | Pipeline: OpenClaw Nightly*
