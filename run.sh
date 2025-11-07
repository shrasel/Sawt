#!/bin/bash

# Sawt Run Script
# Builds and runs the app in iPhone 17 simulator

set -e  # Exit on error

echo "🚀 Sawt - Build & Run"
echo "═══════════════════════════════════════"
echo ""

# Project paths
PROJECT_DIR="/Users/shahjahanrasel/Development/IosApp/Sawt"
cd "$PROJECT_DIR"

SIMULATOR_NAME="iPhone 17"

# Check if simulator exists
echo "🔍 Checking for $SIMULATOR_NAME simulator..."
if ! xcrun simctl list devices | grep -q "$SIMULATOR_NAME"; then
    echo "❌ $SIMULATOR_NAME simulator not found!"
    echo ""
    echo "Available simulators:"
    xcrun simctl list devices available | grep "iPhone"
    echo ""
    echo "Please install $SIMULATOR_NAME or update SIMULATOR_NAME variable in this script."
    exit 1
fi

# Boot simulator if needed
echo "📱 Booting $SIMULATOR_NAME..."
xcrun simctl boot "$SIMULATOR_NAME" 2>/dev/null || true
open -a Simulator

# Build the app
echo "🔨 Building Sawt..."
xcodebuild build \
    -scheme Sawt \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,name=$SIMULATOR_NAME" \
    -quiet

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Build failed!"
    exit 1
fi

# Install and run
echo "🚀 Launching app on $SIMULATOR_NAME..."
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData/Sawt-*/Build/Products/Debug-iphonesimulator -name "Sawt.app" | head -n 1)

if [ -z "$APP_PATH" ]; then
    echo "❌ Could not find built app. Try running: ./build.sh first"
    exit 1
fi

# Install the app
xcrun simctl install booted "$APP_PATH"

# Get bundle ID
BUNDLE_ID=$(defaults read "$APP_PATH/Info" CFBundleIdentifier)

# Launch the app
xcrun simctl launch booted "$BUNDLE_ID"

echo ""
echo "✅ SUCCESS!"
echo "═══════════════════════════════════════"
echo ""
echo "📱 Sawt is now running on $SIMULATOR_NAME"
echo ""
echo "🧪 Quick Test:"
echo "   1. Tap 'Quran' on home screen"
echo "   2. Wait for surahs to load (2-3 seconds)"
echo "   3. Tap any Surah"
echo "   4. Tap any Ayah to play audio"
echo ""
echo "🚗 To test CarPlay:"
echo "   In Simulator: I/O → External Displays → CarPlay"
echo ""
