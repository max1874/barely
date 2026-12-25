#!/bin/sh
# Builds build/Barely.app. SIGN_IDENTITY picks the certificate; "-" signs ad hoc.
set -eu
cd "$(dirname "$0")/.."

app=build/Barely.app
identity=${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | sed -n 's/.*) \([0-9A-F]*\) "Apple Development:.*/\1/p' | head -1)}

swift build -c release --product Barely
rm -rf build/Barely.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp .build/release/Barely "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
cp -R Resources/en.lproj Resources/zh-Hans.lproj "$app/Contents/Resources/"
xcrun actool Resources/AppIcon.icon --compile "$PWD/$app/Contents/Resources" --platform macosx \
    --minimum-deployment-target 27.3 --app-icon AppIcon --output-partial-info-plist /dev/null >/dev/null
codesign --force --options runtime --sign "${identity:--}" "$app"
echo "$app"
