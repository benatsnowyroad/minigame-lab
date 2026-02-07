#!/bin/bash
# screenshot-game.sh: Take a screenshot of a game with automatic server management
# Usage: ./scripts/screenshot-game.sh <game_name>

set -e

GAME_NAME="${1:-}"
PORT=9002

if [[ -z "$GAME_NAME" ]]; then
    echo "Usage: ./scripts/screenshot-game.sh <game_name>"
    echo "Example: ./scripts/screenshot-game.sh catch_game"
    exit 1
fi

cd "$(dirname "$0")/.."

# Start local server
echo "🌐 Starting local server on port $PORT..."
python3 -m http.server $PORT --directory docs &>/dev/null &
SERVER_PID=$!

# Cleanup on exit
cleanup() {
    kill $SERVER_PID 2>/dev/null || true
}
trap cleanup EXIT

# Wait for server to start
sleep 2

# Take screenshot
echo "📸 Taking screenshot of $GAME_NAME..."
node scripts/take-screenshot.js "$GAME_NAME" "http://localhost:$PORT/games/$GAME_NAME/index.html"

echo "✅ Done!"
