#!/bin/bash

# Sawt Build Script
# Run this to build and verify the project

set -e  # Exit on error

echo "🚀 Building Sawt App..."
echo ""

# Project paths
PROJECT_DIR="/Users/shahjahanrasel/Development/IosApp/Sawt"
cd "$PROJECT_DIR"

# Clean build folder
echo "🧹 Cleaning build folder..."
xcodebuild clean -project Sawt.xcodeproj -scheme Sawt -quiet 2>/dev/null || true

# Build for simulator
echo "🔨 Building for iOS Simulator..."
xcodebuild build \
    -project Sawt.xcodeproj \
    -scheme Sawt \
    -sdk iphonesimulator \
    -destination 'platform=iOS Simulator,name=iPhone 17' \
    CODE_SIGNING_ALLOWED=NO \
    -quiet

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Build succeeded!"
    echo ""
    echo "📱 To run the app:"
    echo "   1. Open Xcode (already opened)"
    echo "   2. Select iPhone or iPad simulator"
    echo "   3. Press ⌘R to run"
    echo ""
    echo "🚗 To test CarPlay:"
    echo "   1. Run app on simulator"
    echo "   2. Menu: I/O → External Displays → CarPlay"
    echo ""
else
    echo ""
    echo "❌ Build failed!"
    echo "Check the errors above and fix them."
    echo ""
    exit 1
fi
