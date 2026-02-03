# Night Run Concepts - 2026-02-03 2:00 AM

Based on DIRECTION.md feedback requesting:
- Something "action-y" but simple (timing-based)
- Portrait orientation focus
- Path-drawing, physics, prediction puzzles

---

## Concept 1: Orbit

**Genre:** Timing puzzle  
**Core Mechanic:** Tap to release a satellite into orbit around planets. Each planet has a gravity well. Time your release to hop between orbits and reach the goal.

**Why it works:**
- Single input (tap)
- Satisfying when you nail the timing
- Procedural levels possible
- Dark theme + glowing orbs = minimal but beautiful
- Portrait-friendly

**Complexity:** Low - one mechanic, physics can be approximated  
**Lines estimate:** ~300

**Score:**
- Simplicity: 8/10
- Novelty: 7/10
- Market fit: 7/10

---

## Concept 2: Trace

**Genre:** Path-drawing puzzle  
**Core Mechanic:** Draw a path through a grid. The path must visit every cell exactly once (Hamiltonian path). Walls and one-way gates add complexity.

**Why it works:**
- Proven mechanic (similar to puzzle books)
- Immediate visual feedback
- Procedural generation via constraint satisfaction
- Very clean aesthetic
- Portrait perfect

**Complexity:** Low - grid logic only  
**Lines estimate:** ~350

**Score:**
- Simplicity: 9/10
- Novelty: 5/10
- Market fit: 8/10

---

## Concept 3: Stack

**Genre:** Physics stacking  
**Core Mechanic:** Drop geometric shapes to build the tallest tower. Shapes have varying weights and friction. Tower must survive 3 seconds without toppling.

**Why it works:**
- Satisfying physics feedback
- Each run is different
- Easy to understand, hard to master
- Geometric shapes = no custom art
- Natural portrait layout

**Complexity:** Medium - needs physics engine  
**Lines estimate:** ~400

**Score:**
- Simplicity: 7/10
- Novelty: 6/10
- Market fit: 8/10

---

## Concept 4: Bounce

**Genre:** Prediction/reflection puzzle  
**Core Mechanic:** Place mirrors/deflectors, then launch a ball. Predict the path to hit all targets. Once launched, no control.

**Why it works:**
- Plan then execute = satisfying
- Geometry-based (no art)
- Levels are easy to generate
- Could have "par" scoring like Flood
- Dark theme with laser/ball trails

**Complexity:** Low - line intersection math  
**Lines estimate:** ~350

**Score:**
- Simplicity: 8/10
- Novelty: 6/10
- Market fit: 7/10

---

## Concept 5: Pulse

**Genre:** Rhythm-timing hybrid  
**Core Mechanic:** Grid cells pulse in a pattern. Tap cells in rhythm to flip them. Goal: all cells same color within a time limit.

**Why it works:**
- Action-y per Ben's request
- Audio feedback makes it satisfying
- Simple mechanic, emergent complexity
- Portrait-friendly grid
- Dark theme with pulsing colors

**Complexity:** Low  
**Lines estimate:** ~300

**Score:**
- Simplicity: 8/10
- Novelty: 7/10
- Market fit: 6/10

---

## Recommendations for Tonight

Build order (prioritized by DIRECTION.md fit):

1. **Orbit** - Best fit for "action-y timing" request, most novel
2. **Trace** - Classic puzzle mechanic, guaranteed engagement
3. **Bounce** - Prediction puzzle from explore list, good variety

Skip Stack (physics engine complexity) and Pulse (audio implementation adds scope).

---

*Generated: 2026-02-03 02:00 AM*
