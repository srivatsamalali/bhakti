#!/usr/bin/env bash
set -e

# ==============================================================================
# Bhakti Devotional App — Release Build Automation
# Ensures update text is written and embedded whenever creating AAB or iOS builds
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$ROOT_DIR"

TARGET="${1:-aab}"

echo "=========================================================="
echo "🔱 BHAKTI RELEASE BUILD — TARGET: $TARGET"
echo "=========================================================="

# 1. Prompt and write recent changes text before building
python3 "$SCRIPT_DIR/prepare_release.py"

# 2. Verify recent_changes.json exists
if [ ! -f "assets/data/recent_changes.json" ]; then
    echo "❌ Error: assets/data/recent_changes.json was not found!"
    exit 1
fi

echo ""
echo "🚀 Building release package for target: $TARGET ..."

if [ "$TARGET" == "aab" ] || [ "$TARGET" == "appbundle" ]; then
    mkdir -p build/app/outputs/symbols
    flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
    echo ""
    echo "✅ Optimized Android App Bundle successfully created at:"
    echo "   build/app/outputs/bundle/release/app-release.aab"
    echo "   (Debug symbols extracted to build/app/outputs/symbols for minimal update size)"
    echo "   (Recent changes bundled inside assets/data/recent_changes.json)"
elif [ "$TARGET" == "ios" ] || [ "$TARGET" == "ipa" ]; then
    mkdir -p build/ios/outputs/symbols
    flutter build ipa --release --obfuscate --split-debug-info=build/ios/outputs/symbols
    echo ""
    echo "✅ Optimized iOS Release IPA successfully created at:"
    echo "   build/ios/ipa/"
    echo "   (Recent changes bundled inside assets/data/recent_changes.json)"
elif [ "$TARGET" == "apk" ]; then
    flutter build apk --release
    echo ""
    echo "✅ Release APK created at: build/app/outputs/flutter-apk/app-release.apk"
else
    echo "Unknown target: $TARGET. Use 'aab', 'ios', or 'apk'."
    exit 1
fi

echo "=========================================================="
echo "🎉 Release build finished! Update notes are active."
echo "=========================================================="
