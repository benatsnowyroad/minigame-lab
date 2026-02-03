# Shatter - Game Pitch

## Concept Summary
**Name:** Shatter  
**Genre:** Drawing/Slicing Puzzle  
**One-liner:** Draw cut lines to break shapes into the target number of pieces  
**Core Mechanic:** Gesture-based line drawing that splits geometric polygons

## Market Research
- Slice-based games (Fruit Ninja, Glass Break) have proven satisfying haptics
- Gap identified: Puzzle games that combine slicing with spatial reasoning
- Target audience: Casual players who enjoy satisfying interactions

## Competitive Positioning
- Unlike action slicers (Fruit Ninja), Shatter is logic-focused
- Combines the satisfaction of cutting with puzzle-solving
- No time pressure - relaxed gameplay experience

## How to Play
1. You see a shape on screen
2. Goal: Cut it into exactly N pieces using limited cuts
3. Draw a line through the shape to split it
4. Strategic cuts required to reach the target piece count
5. Complete the level and advance to harder shapes

## Technical Specs
- Platform: Flutter Web (WASM)
- Lines of Code: ~200
- Dependencies: Flutter SDK only
- Portrait orientation optimized

## Gemini Score: 5/10
Issues noted: Polygon splitting algorithm needs refinement for edge cases

## Future Enhancements
- Multiple shape types per level
- Minimum piece size constraints
- Undo functionality
- Procedural shape generation
