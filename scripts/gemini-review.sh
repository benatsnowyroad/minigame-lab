#!/bin/bash
# Cross-vendor code review using Gemini
# Usage: ./gemini-review.sh <file_or_folder> [review_type]
# review_type: code (default), research, concept

set -e

# Source .env if it exists (for cron environment)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/../.env" ]; then
  export $(grep -v '^#' "$SCRIPT_DIR/../.env" | xargs)
fi

TARGET="$1"
REVIEW_TYPE="${2:-code}"

if [ -z "$TARGET" ]; then
  echo "Usage: $0 <file_or_folder> [code|research|concept]"
  exit 1
fi

if [ -z "$GEMINI_API_KEY" ]; then
  echo "Error: GEMINI_API_KEY not set"
  exit 1
fi

case "$REVIEW_TYPE" in
  code)
    SYSTEM="You are a senior \"grandmaster\" software engineer and system architect with particular expertise in Dart and Flutter. You consider only the most surgical, elegant solutions, addressing the heart of problems rather than symptoms. You identify technical debt and anti-patterns. For straightforward fixes (one-point refactors), describe the fix. For larger issues, flag them but don't block."
    
    PROMPT="Review this Flutter game code.

Provide:
1. Overall rating (1-10)
2. Top 3 bugs, antipatterns, or design flaws (most critical first)
3. Performance concerns (if any)
4. One surgical fix that would have the highest impact

Be concise but thorough. Focus on issues that would affect gameplay or crash the app."
    ;;
  research)
    SYSTEM="You are a senior mobile game market analyst with 15 years of experience in the casual/puzzle game space. You've seen hundreds of games launch and fail. You're skeptical of 'blue ocean' claims and look for hard data. You understand that most 'gaps' in the market exist because the idea doesn't work, not because nobody thought of it."
    
    PROMPT="Review this market research for a mobile puzzle game.

Evaluate:
1. Data quality - Are the sources reliable? Is the analysis sound?
2. Gap validity - Is the identified gap real, or wishful thinking?
3. Competitive blindspots - What threats are being ignored?
4. Recommendation - Proceed, pivot, or abandon?

Be skeptical but constructive. If the research is solid, say so."
    ;;
  concept)
    SYSTEM="You are a veteran game designer who has shipped multiple hit mobile games. You've seen countless promising concepts fail in execution. You understand that 'simple' games are often the hardest to get right, and that novel mechanics frequently don't survive contact with real players."
    
    PROMPT="Review this game concept for a mobile puzzle game.

Evaluate:
1. Core loop (1-10) - Will this be fun for more than 5 minutes?
2. Scope realism (1-10) - Can this be built in under 500 lines of code?
3. Market fit (1-10) - Is there actual demand for this?
4. Hidden complexity - What will be harder than it looks?
5. Verdict - Build it, tweak it, or kill it?

Be honest. A kind rejection now saves weeks of wasted effort."
    ;;
esac

if [ -d "$TARGET" ]; then
  # Concatenate all dart files in folder
  INPUT=$(find "$TARGET" -name "*.dart" -o -name "*.md" | head -20 | xargs cat 2>/dev/null)
else
  INPUT=$(cat "$TARGET")
fi

# Combine system prompt and user prompt with the code
FULL_PROMPT="$SYSTEM

---

$PROMPT

IMPORTANT: This is a READ-ONLY review. Do not attempt to edit files or use any tools. Just provide your analysis as text output.

---

CODE/CONTENT TO REVIEW:

$INPUT"

# Use timeout to prevent runaway agentic behavior
echo "$FULL_PROMPT" | timeout 45 gemini -p "" 2>/dev/null || true
