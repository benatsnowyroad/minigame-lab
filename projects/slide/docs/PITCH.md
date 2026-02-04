# Slide - Game Pitch

## Concept Summary

**Name:** Slide  
**Genre:** Classic-Puzzle / Sokoban Variant  
**One-liner:** Slide blocks on ice to get the target block to the goal  
**Core Mechanic:** Swipe to move all blocks in one direction; blocks slide until hitting a wall or another block

## Market Research

From DIRECTION.md:
- "Minimalist Sokoban variants" explicitly listed as idea to explore
- Proven puzzle mechanic with strong player base
- Procedural generation enables endless content
- Portrait-friendly square grid design

## Competitive Positioning

**Why it could succeed:**
- Classic puzzle mechanic with loyal fanbase
- "Ice block" variant adds unique challenge vs standard Sokoban
- Move counter + optimal solution creates replayability
- Procedurally generated = infinite content
- Clean minimal aesthetic stands out

**Differentiators:**
- Shows optimal solution count (competitive element)
- Dark theme vs typical colorful puzzle games
- Smooth slide animations
- BFS-based solvability verification

## How to Play

1. **Goal:** Get the gold target block to the marked goal position
2. **Controls:** Swipe in any direction (up/down/left/right)
3. **Physics:** ALL blocks slide in that direction until stopped
4. **Strategy:** Plan moves carefully - blocks affect each other
5. **Score:** Complete in fewer moves for better performance
6. **Levels:** Procedurally generated, difficulty increases

## Technical Specs

- **Platform:** Flutter Web (WASM)
- **Lines of Code:** ~367
- **External Packages:** None (Flutter core only)
- **Level Generation:** Procedural with BFS solvability check
- **Animation:** TweenAnimationBuilder for smooth slides

## Screenshots

![Slide Start Screen](../screenshots/game-start.jpg)

## Future Enhancements

1. **Level Browser:** Save and share interesting levels
2. **Undo System:** Step back through moves
3. **Hints:** Show optimal first move
4. **Themes:** Different block styles (wood, metal, glass)
5. **Campaign Mode:** Hand-crafted tutorial levels

---

*Generated: 2026-02-04 02:05 AM*
