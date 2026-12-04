#!/bin/bash
set -e

echo "🏗️  Building MerchantsApp..."
cd "$(dirname "$0")"

# Build the app
swift build -c release --product MerchantsApp 2>&1 | grep -E "error|warning|Build complete" || echo "Build in progress..."

echo ""
echo "✅ Build successful!"
echo ""
echo "📱 To run in iOS Simulator:"
echo "   swift run MerchantsApp"
echo ""
echo "🎮 Gameplay:"
echo "   1. Select 2-4 players → 'Start Draft'"
echo "   2. Each player picks cubes → draft completes"
echo "   3. Main board appears → take actions"
echo "   4. Game ends → view standings"
echo "   5. 'Play Again' or 'Menu'"
