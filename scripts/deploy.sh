#!/bin/bash
# Deploy script: copies builds to docs/ and pushes to GitHub
# Cloudflare Pages auto-deploys on push

set -e
cd ~/Development/MobileGameExploration

echo "📦 Copying game builds to docs/..."

# Copy each game's web build to docs/games/
for game in projects/*/; do
  name=$(basename "$game")
  if [ -d "$game/build/web" ]; then
    echo "  → $name"
    mkdir -p "docs/games/$name"
    cp -r "$game/build/web/"* "docs/games/$name/"
    # Fix base href for relative paths
    sed -i '' 's|<base href="[^"]*">|<base href="./">|g' "docs/games/$name/index.html"
  fi
done

# Copy screenshots
echo "📸 Copying screenshots..."
mkdir -p docs/screenshots
for game in projects/*/; do
  name=$(basename "$game")
  if [ -f "$game/screenshots/game-start.jpg" ]; then
    cp "$game/screenshots/game-start.jpg" "docs/screenshots/game-start-${name}.jpg"
  fi
done

# Update landing page (regenerate from games.json or keep embedded)
echo "🏠 Landing page ready"

# Git commit and push
echo "🚀 Pushing to GitHub..."
git add docs/
git commit -m "Deploy: $(date '+%Y-%m-%d %H:%M')" || echo "No changes to commit"
git push origin main

echo "✅ Deployed! Cloudflare will auto-update in ~1 min"
