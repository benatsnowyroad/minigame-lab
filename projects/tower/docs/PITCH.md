# Tower - Game Pitch

## Concept Summary

**Name:** Tower  
**Genre:** Physics-Puzzle / Action  
**One-liner:** Stack falling blocks to build the tallest tower possible  
**Core Mechanic:** Tap to drop blocks with precision timing; perfectly aligned blocks maintain width, misaligned blocks shrink

## Market Research

From DIRECTION.md:
- Physics-based stacking/balancing explicitly requested as gap to fill
- Classic arcade mechanic (Tower Bloxx-style) with proven engagement
- Satisfying physics feedback on failures and successes
- Portrait-friendly design requested for mobile

## Competitive Positioning

**Why it could succeed:**
- Simple to understand, hard to master
- Quick sessions (30s-2min)
- Satisfying visual feedback on perfect stacks
- No complex onboarding needed
- Works great in portrait orientation

**Differentiators:**
- Minimal dark aesthetic (vs colorful competitors)
- Clean, distraction-free UI
- WASM-powered smooth 60fps

## How to Play

1. **Start:** Tap screen to begin
2. **Gameplay:** Watch the block move horizontally across the screen
3. **Action:** Tap at the right moment to drop the block onto the tower
4. **Scoring:** Each successfully placed block = 1 point
5. **Challenge:** Misaligned blocks get trimmed; place too far off and you lose width
6. **Game Over:** When block becomes too small or misses entirely

## Technical Specs

- **Platform:** Flutter Web (WASM)
- **Lines of Code:** ~130
- **External Packages:** None (Flutter core only)
- **Animation:** 60fps via AnimationController
- **State Management:** StatefulWidget with setState

## Screenshots

![Tower Start Screen](../screenshots/game-start.jpg)

## Future Enhancements

1. **Power-ups:** Slow motion, width restore, auto-align
2. **Daily Challenge:** Seeded levels with global leaderboards
3. **Themes:** Unlockable color palettes
4. **Sound:** Satisfying audio feedback on drops
5. **Progressive Difficulty:** Increasing speed over time

---

*Generated: 2026-02-04 02:05 AM*
