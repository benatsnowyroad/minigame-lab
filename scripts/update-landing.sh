#!/bin/bash
# Regenerates the landing page with current games

BASE_DIR="$HOME/Development/MobileGameExploration"
PROJECTS_DIR="$BASE_DIR/projects"
WEB_DIR="$BASE_DIR/web"
OUTPUT="$WEB_DIR/games.json"

echo "Scanning projects directory..."

# Build JSON array of games
echo "[" > "$OUTPUT"

first=true
for dir in "$PROJECTS_DIR"/*/; do
  if [ -d "$dir" ]; then
    name=$(basename "$dir")
    pitch_file="$dir/docs/PITCH.md"
    screenshot="$dir/screenshots/game-start.jpg"
    
    # Extract info from PITCH.md if it exists
    if [ -f "$pitch_file" ]; then
      title=$(grep -m1 "^#.*-.*Pitch" "$pitch_file" | sed 's/# \(.*\) - Game Pitch.*/\1/' || echo "$name")
      genre=$(grep -m1 "^\*\*Genre:\*\*" "$pitch_file" | sed 's/\*\*Genre:\*\* //' || echo "Puzzle")
      oneliner=$(grep -m1 "^\*\*One-liner:\*\*" "$pitch_file" | sed 's/\*\*One-liner:\*\* //' | tr -d '"' || echo "A fun puzzle game")
      
      # Get date from git or file
      date=$(stat -f "%Sm" -t "%Y-%m-%d" "$pitch_file" 2>/dev/null || date +%Y-%m-%d)
      
      # Check if web build exists
      if [ -d "$dir/build/web" ]; then
        if [ "$first" = true ]; then
          first=false
        else
          echo "," >> "$OUTPUT"
        fi
        
        cat >> "$OUTPUT" << EOF
  {
    "id": "$name",
    "title": "$title",
    "genre": "$genre",
    "description": "$oneliner",
    "date": "$date",
    "screenshot": "../projects/$name/screenshots/game-start.jpg",
    "playUrl": "../projects/$name/build/web/index.html"
  }
EOF
        echo "  Added: $title"
      fi
    fi
  fi
done

echo "]" >> "$OUTPUT"

echo "Generated $OUTPUT"
echo "Done! Serve with: cd $WEB_DIR && python3 -m http.server 8080"
