# Reflex - Game Pitch

## Concept Summary

**Name:** Reflex  
**Genre:** Action-Puzzle / Timing  
**One-liner:** Tap when the rotating indicator aligns with target zones  
**Core Mechanic:** Rhythm-like timing game without music; test your reflexes as speed increases

## Market Research

From DIRECTION.md tonight's notes:
- "Try one game that's more action-y but still simple (timing-based)"
- Portrait orientation requested
- Simple mechanics that are accessible yet engaging

Gemini concept review rated Core Loop 9/10 - highest of all concepts.

## Competitive Positioning

**Why it could succeed:**
- Ultra-accessible (one tap mechanic)
- Speed progression keeps it interesting
- Lives system creates tension
- Fits perfectly in portrait mode
- Great for quick "one more try" sessions

**Differentiators:**
- Circular design with pulsing targets
- No music/audio dependency (plays great muted)
- Clean minimal dark aesthetic
- Smooth 60fps rotation animation

## How to Play

1. **Start:** Tap screen to begin
2. **Watch:** Indicator rotates around the ring
3. **Targets:** Glowing arc sections are your hit zones
4. **Tap:** Hit when indicator overlaps a target zone
5. **Score:** Successful taps = points, speed increases
6. **Lives:** 3 hearts; miss or tap wrong = lose one
7. **Game Over:** When all lives are lost

## Technical Specs

- **Platform:** Flutter Web (WASM)
- **Lines of Code:** ~217
- **External Packages:** None (Flutter core only)
- **Rendering:** CustomPainter for circular UI
- **Animation:** 60fps AnimationController rotation

## Screenshots

![Reflex Start Screen](../screenshots/game-start.jpg)

## Future Enhancements

1. **Multiple Targets:** Require hitting 2+ zones in sequence
2. **Reverse Direction:** Indicator suddenly changes direction
3. **Combo System:** Bonus points for consecutive perfect hits
4. **Visual Effects:** Particle bursts on successful taps
5. **Daily Challenge:** Fixed patterns with leaderboards

---

*Generated: 2026-02-04 02:05 AM*
