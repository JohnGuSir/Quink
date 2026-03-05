#!/bin/bash
# Build and run Quink as a proper .app bundle
set -e

cd "$(dirname "$0")/.."

# Parse arguments
BUILD_CONFIG="debug"
if [ "$1" = "--release" ] || [ "$1" = "-r" ]; then
    BUILD_CONFIG="release"
fi

# Build
if [ "$BUILD_CONFIG" = "release" ]; then
    echo "Building Release..."
    swift build -c release
else
    echo "Building Debug..."
    swift build
fi

# Create .app bundle structure
APP_DIR=".build/Quink.app/Contents"
mkdir -p "$APP_DIR/MacOS"
mkdir -p "$APP_DIR/Resources"

# Copy executable
cp ".build/$BUILD_CONFIG/MyWisprFlow" "$APP_DIR/MacOS/Quink"

# Copy app icon
ICON_SRC=".build/arm64-apple-macosx/$BUILD_CONFIG/MyWisprFlow_MyWisprFlow.bundle/AppIcon.icns"
if [ -f "$ICON_SRC" ]; then
    cp "$ICON_SRC" "$APP_DIR/Resources/AppIcon.icns"
elif [ -f "Sources/Resources/AppIcon.icns" ]; then
    cp "Sources/Resources/AppIcon.icns" "$APP_DIR/Resources/AppIcon.icns"
fi

# Create Info.plist
cat > "$APP_DIR/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Quink</string>
    <key>CFBundleIdentifier</key>
    <string>com.quink.app</string>
    <key>CFBundleName</key>
    <string>Quink</string>
    <key>CFBundleDisplayName</key>
    <string>Quink</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <false/>
    <key>NSSupportsSuddenTermination</key>
    <false/>
    <key>NSMicrophoneUsageDescription</key>
    <string>Quink 需要使用麦克风来录制您的语音并转写为文字。</string>
    <key>NSSpeechRecognitionUsageDescription</key>
    <string>Quink 需要语音识别权限来将您的语音转写为文字。</string>
</dict>
</plist>
PLIST

# Create entitlements for permissions
cat > ".build/entitlements.plist" << 'ENTITLEMENTS'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.device.audio-input</key>
    <true/>
    <key>com.apple.security.automation.apple-events</key>
    <true/>
</dict>
</plist>
ENTITLEMENTS

# Ad-hoc code sign so macOS recognizes the app for permission dialogs
# Try to sign with developer certificate, fallback to ad-hoc
IDENTITY=$(security find-identity -v -p codesigning | grep "Apple Development" | head -1 | awk -F'"' '{print $2}')
if [ -n "$IDENTITY" ]; then
    echo "Signing with: $IDENTITY"
    codesign --force --deep --sign "$IDENTITY" --entitlements ".build/entitlements.plist" ".build/Quink.app"
else
    echo "No developer certificate found, using ad-hoc signing"
    codesign --force --deep --sign - --entitlements ".build/entitlements.plist" ".build/Quink.app"
fi

echo "Opening Quink.app..."
open ".build/Quink.app"
