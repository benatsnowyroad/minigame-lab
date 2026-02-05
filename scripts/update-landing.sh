#!/bin/bash
# Regenerates the landing page with current games
# Output paths are for docs/ structure: screenshots/game-start-{id}.jpg, games/{id}/index.html

BASE_DIR="$HOME/Development/MobileGameExploration"
PROJECTS_DIR="$BASE_DIR/projects"
DOCS_DIR="$BASE_DIR/docs"
OUTPUT="$DOCS_DIR/games.json"
TMP_FILE=$(mktemp)

echo "Scanning projects directory..."

# Build JSON entries (one per line for sorting)
for dir in "$PROJECTS_DIR"/*/; do
  if [ -d "$dir" ]; then
    name=$(basename "$dir")
    pitch_file="$dir/docs/PITCH.md"
    
    # Extract info from PITCH.md if it exists
    if [ -f "$pitch_file" ]; then
      title=$(grep -m1 "^#.*-.*Pitch" "$pitch_file" | sed 's/# \(.*\) - Game Pitch.*/\1/' || echo "$name")
      genre=$(grep -m1 "^\*\*Genre:\*\*" "$pitch_file" | sed 's/\*\*Genre:\*\* //' || echo "Puzzle")
      oneliner=$(grep -m1 "^\*\*One-liner:\*\*" "$pitch_file" | sed 's/\*\*One-liner:\*\* //' | tr -d '"' || echo "A fun puzzle game")
      
      # Get date from git or file
      date=$(stat -f "%Sm" -t "%Y-%m-%d" "$pitch_file" 2>/dev/null || date +%Y-%m-%d)
      
      # Check if web build exists
      if [ -d "$dir/build/web" ]; then
        # Output as JSON line with date prefix for sorting (will strip later)
        echo "${date}|{\"id\":\"$name\",\"title\":\"$title\",\"genre\":\"$genre\",\"description\":\"$oneliner\",\"date\":\"$date\",\"screenshot\":\"screenshots/game-start-$name.jpg\",\"playUrl\":\"games/$name/index.html\"}" >> "$TMP_FILE"
        echo "  Added: $title ($date)"
      fi
    fi
  fi
done

# Sort by date descending, strip date prefix, and build final JSON
echo "[" > "$OUTPUT"
sort -t'|' -k1 -r "$TMP_FILE" | cut -d'|' -f2 | paste -sd ',' - | sed 's/},{/},\n  {/g' | sed 's/^/  /' >> "$OUTPUT"
echo "]" >> "$OUTPUT"

rm -f "$TMP_FILE"

echo "Generated $OUTPUT (sorted by date, newest first)"
echo "Done! Serve with: cd $DOCS_DIR && python3 -m http.server 8080"
