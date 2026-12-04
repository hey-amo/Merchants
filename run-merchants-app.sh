#!/bin/bash

# Build and run MerchantsApp iOS prototype in simulator

set -e

echo "🎮 Building MerchantsApp for iOS Simulator..."

cd "$(dirname "$0")/MerchantsApp"

# Build for iOS simulator
swift build \
  -c release \
  --product MerchantsApp \
  -Xswiftc -suppress-warnings

echo "✅ Build complete!"
echo ""
echo "🚀 To run in Xcode (with GUI):"
echo "   cd MerchantsApp"
echo "   open Package.swift"
echo "   Then select the MerchantsApp scheme"
echo ""
echo "📱 Or run via command line:"
echo "   swift run MerchantsApp"
echo ""
echo "⚠️  Note: Command-line execution won't show the simulator UI."
echo "   For full UI experience, use the Xcode GUI method above."
