#!/bin/bash
# Cross-vendor code review using Gemini
# Usage: ./gemini-review.sh <file_or_folder> [review_type]
# review_type: code (default), research, concept

set -e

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
    PROMPT="You are a grandmaster Flutter/Dart developer with expertise in mobile game development. Review this code critically.

Rate it 1-10 and provide:
1. Top 3 bugs or antipatterns
2. Performance concerns
3. One specific improvement suggestion

Be concise but thorough."
    ;;
  research)
    PROMPT="You are a senior mobile game market analyst. Review this market research critically.

Identify:
1. Any flawed assumptions
2. Missing data or blind spots
3. Whether the identified 'gap' is actually viable

Be skeptical but constructive."
    ;;
  concept)
    PROMPT="You are a veteran game designer who has shipped multiple hit mobile games. Review this game concept.

Evaluate:
1. Core loop viability (will it be fun?)
2. Scope realism (can this be built quickly?)
3. Market fit (is there actually demand?)

Be honest about weaknesses."
    ;;
esac

if [ -d "$TARGET" ]; then
  # Concatenate all dart files in folder
  INPUT=$(find "$TARGET" -name "*.dart" -o -name "*.md" | xargs cat 2>/dev/null)
else
  INPUT=$(cat "$TARGET")
fi

echo "$INPUT" | gemini -p "$PROMPT"
