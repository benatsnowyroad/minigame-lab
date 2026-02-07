# Mobile Game Exploration Pipeline

## Overview

Autonomous game ideation, validation, and development using OpenClaw + Claude Code.

## Pipeline Phases

### Phase 1: Research (~5 min)
- Fetch app store charts (iOS, Google Play)
- Analyze trending puzzle games
- Identify gaps and opportunities
- Output: `research/YYYY-MM-DD-market-analysis.md`

### Phase 2: Ideate (~3 min)
- Generate 3-5 game concepts based on research
- Score each on: simplicity, novelty, market fit
- Output: `concepts/YYYY-MM-DD-concepts.md`

### Phase 3: Validate (~2 min)
- Select one concept for MVP
- **Run Gemini concept review:** `./scripts/gemini-review.sh concepts/YYYY-MM-DD-concepts.md concept`
- Define minimal scope (one mechanic, one screen)
- Confirm technical feasibility
- Output: Update `state.json` with selection

### Phase 4: Execute (~15-30 min)
- Spawn Claude Code with game spec
- Build Flutter project
- Implement core mechanic
- Run `flutter analyze`
- Build for web (WASM)
- Output: `projects/<game_name>/`

### Phase 5: Test & Review (~5 min)
- Serve web build locally
- **Take screenshot with Puppeteer:**
  ```bash
  # Option 1: Use helper script (recommended)
  ./scripts/screenshot-game.sh <game_name>
  
  # Option 2: Manual (if you need custom URL)
  python3 -m http.server 9002 --directory docs &
  sleep 2
  node scripts/take-screenshot.js <game_name> "http://localhost:9002/games/<game_name>/index.html"
  pkill -f "python3 -m http.server 9002"
  ```
- Verify visual correctness
- **Run Gemini code review:** `./scripts/gemini-review.sh projects/<game_name>/lib/ code`
- Log review score and issues to `projects/<game_name>/REVIEW.md`
- **IMPORTANT:** Update `web/index.html` games array with new game entry
- **IMPORTANT:** Copy screenshots to `docs/screenshots/game-start-<name>.jpg`
- Output: `projects/<game_name>/screenshots/`, `REVIEW.md`

### Phase 6: Document (~5 min)
- Generate PITCH.md with:
  - Concept summary
  - Research rationale
  - Competitive positioning
  - How to play instructions
- Output: `projects/<game_name>/docs/PITCH.md`

### Phase 7: Update Landing Page
- Run `./scripts/update-landing.sh` to regenerate games.json
- Landing page auto-updates with new games

### Phase 8: Deploy
- Run `./scripts/deploy.sh` to:
  - Copy builds to `docs/`
  - Fix base-href for relative paths
  - Git commit and push
- Cloudflare Pages auto-deploys on push (~1 min)

### Phase 9: Notify
- Update `state.json` to complete
- Send Telegram message with summary
- Include link to live site

---

## Project Structure Template

```
projects/<game_name>/
├── lib/
│   └── main.dart
│   └── game/
├── build/
│   └── web/           # WASM output
├── docs/
│   └── PITCH.md       # Full pitch document
├── screenshots/
│   └── game-start.jpg
├── test/
│   └── widget_test.dart
└── README.md          # Quick overview
```

---

## Required Documentation (PITCH.md)

Every game MUST have a PITCH.md containing:

1. **Concept Summary** - Name, genre, one-liner, core mechanic
2. **Market Research** - What data informed this idea
3. **Competitive Positioning** - Why it could succeed
4. **How to Play** - Clear instructions for a new player
5. **Technical Specs** - Platform, dependencies, requirements
6. **Screenshots** - At least one visual
7. **Future Enhancements** - Post-MVP roadmap

---

## Testing Strategy

### Automated (Always Run)
- `flutter analyze` - Static analysis, catches compile errors
- `flutter build web --wasm` - Build verification

### Visual (Always Run)
- Screenshot of running game in browser
- Verify: UI rendered, no obvious errors

### Integration (Optional, Game-Dependent)
- Flutter `integration_test/` for complex interactions
- Only needed for games with non-obvious win conditions

---

## State Management

`state.json` tracks pipeline progress:

```json
{
  "phase": "research|ideate|validate|execute|test|document|complete",
  "currentProject": "<game_name>",
  "history": [
    {"date": "...", "action": "...", "notes": "..."}
  ],
  "lastRun": "ISO timestamp",
  "config": {
    "platform": "flutter",
    "genre": "puzzle",
    "maxComplexity": "minimal"
  }
}
```

---

## Constraints

- **Scope:** Single mechanic, one screen, <500 lines of code
- **Assets:** Geometric shapes only, no custom art
- **Time:** Complete pipeline in <1 hour
- **Quality:** Must pass analyze, must build, must be playable

---

*Pipeline v1.0 - Created 2026-02-03*
