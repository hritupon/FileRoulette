#!/bin/bash

# Configuration
PRODUCT_NAME="RandomFileSelection"
APP_DISPLAY_NAME="File Roulette"
BUILD_DIR=".build/release"
APP_BUNDLE="${APP_DISPLAY_NAME}.app"

echo "Building release version..."
swift build -c release

if [ $? -ne 0 ]; then
    echo "Build failed."
    exit 1
fi

echo "Creating .app bundle structure..."
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

echo "Copying executable..."
cp "${BUILD_DIR}/${PRODUCT_NAME}" "${APP_BUNDLE}/Contents/MacOS/"

# Ensure the icon is copied if it exists in the current directory
if [ -f "AppIcon.icns" ]; then
    echo "Found AppIcon.icns. Copying to Resources..."
    cp "AppIcon.icns" "${APP_BUNDLE}/Contents/Resources/"
else
    echo "Warning: AppIcon.icns not found in the current directory. App will have default icon."
fi

echo "Creating Info.plist..."
cat > "${APP_BUNDLE}/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${PRODUCT_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.fileroulette.app</string>
    <key>CFBundleName</key>
    <string>${APP_DISPLAY_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${APP_DISPLAY_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "Done! Application bundle created at: $(pwd)/${APP_BUNDLE}"
echo "You can now drag ${APP_BUNDLE} to your Applications folder."
