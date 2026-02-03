# Orbit - Game Pitch

## Concept Summary

**Name:** Orbit  
**Genre:** Timing Puzzle  
**One-liner:** Launch satellites between planets in this minimalist orbital mechanics puzzler.  
**Core Mechanic:** Tap to release a satellite from orbit. Use gravity to slingshot between planets and reach the target.

## Market Research

**Trend Analysis:**
- Timing-based puzzle games continue to perform well (timing = skill expression)
- Dark/minimal aesthetic resonates with adult mobile gamers
- Physics puzzles with simple controls have proven appeal (Angry Birds, Cut the Rope legacy)

**Target Audience:**
- Casual puzzle enthusiasts (25-45)
- Players who enjoy skill-based challenges over luck
- Fans of satisfying, tactile game feel

## Competitive Positioning

**Differentiators:**
1. Orbital mechanics as core puzzle element (novel in casual space)
2. Single-tap control scheme - accessible but deep
3. Procedural levels = infinite replayability
4. Zero ads, zero IAP concept (premium positioning opportunity)

**Comparable Games:**
- Osmos (orbital/physics, but more complex)
- Alto's Odyssey (timing, minimal aesthetic)
- Mini Metro (minimal, strategic)

## How to Play

1. **Observe** - Your satellite orbits the starting planet
2. **Time** - Watch the orbital path and nearby planets
3. **Release** - Tap to launch the satellite tangentially
4. **Gravity** - The satellite is pulled by all planets
5. **Capture** - Get close enough to a planet at low velocity to be captured
6. **Win** - Reach the green-glowing target planet

**Scoring:**
- Each release counts as one move
- Par is set per level (typically planets + 1)
- Beat par for bonus satisfaction

## Technical Specs

- **Platform:** Flutter Web (WASM)
- **Lines of Code:** ~250
- **Dependencies:** Flutter SDK only
- **Build Command:** `flutter build web --wasm`
- **Portrait Optimized:** Yes

## Screenshots

![Game Start](../screenshots/game-start.png)

## Future Enhancements

1. **Level Packs** - Curated challenges beyond procedural
2. **Daily Challenge** - Seeded level with global leaderboard
3. **Trajectory Preview** - Dotted line showing predicted path (optional assist)
4. **Sound Design** - Ambient space music, satisfying capture sounds
5. **Achievements** - "First Try" (beat level in 1 move), "Par Master" (all levels under par)

---

*Created: 2026-02-03 | Pipeline: OpenClaw Nightly*
