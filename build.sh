#!/bin/bash

set -e

APP_NAME="TahoeClicker"
BUNDLE_ID="com.antigravity.TahoeClicker"
VERSION="1.0"
BUILD_DIR="build"
APP_DIR="${BUILD_DIR}/${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "Building ${APP_NAME}..."

# Clean build directory
rm -rf "${BUILD_DIR}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

# Compile Swift files
# Find all swift files in Sources
SWIFT_FILES=$(find Sources -name "*.swift")

echo "Compiling Swift sources..."
swiftc \
    -parse-as-library \
    -target arm64-apple-macosx14.0 \
    -O \
    $SWIFT_FILES \
    -o "${MACOS_DIR}/${APP_NAME}" \
    -framework SwiftUI \
    -framework AppKit \
    -framework CoreGraphics \
    -framework Carbon

# Create Info.plist
echo "Generating Info.plist..."
cat <<EOF > "${CONTENTS_DIR}/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# Copy icon if exists
if [ -f "Sources/Assets/AppIcon.icns" ]; then
    cp "Sources/Assets/AppIcon.icns" "${RESOURCES_DIR}/"
    # Inject CFBundleIconFile cleanly using plutil instead of sed
    plutil -insert CFBundleIconFile -string "AppIcon.icns" "${CONTENTS_DIR}/Info.plist"
fi

# Codesign (Required for Accessibility API and arm64 execution)
echo "Codesigning app bundle..."
codesign --force --deep --sign - "${APP_DIR}"

echo "Build complete at ${APP_DIR}"
