#!/bin/sh
# Builds "Blood Image.app" in the project folder.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
app="Blood Image.app"
viewer="$app/Contents/Helpers/Blood Image.app/Contents"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

rm -rf "$app"
osacompile -o "$app" macos/launcher.applescript
mkdir -p "$viewer/MacOS" "$viewer/Resources"
blood build blood_image.main --release -o "$viewer/MacOS/blood-image"

mkdir "$tmp/icon.iconset"
for n in 16 32 128 256 512; do
    sips -s format png -z $n $n macos/icon.svg --out "$tmp/icon.iconset/icon_${n}x$n.png" >/dev/null
    sips -s format png -z $((n * 2)) $((n * 2)) macos/icon.svg --out "$tmp/icon.iconset/icon_${n}x$n@2x.png" >/dev/null
done
iconutil -c icns "$tmp/icon.iconset" -o "$viewer/Resources/icon.icns"
cp "$viewer/Resources/icon.icns" "$app/Contents/Resources/icon.icns"
rm -f "$app/Contents/Resources/Assets.car"

# The viewer is its own bundle: sharing the launcher's would make macOS send later
# "Open With" requests to an already open viewer, which can't receive them.
# Started without a path (kept in the Dock), it goes back to the launcher.
cat > "$viewer/MacOS/start" <<'EOF'
#!/bin/sh
exec open "$(dirname "$0")/../../../../.."
EOF
chmod +x "$viewer/MacOS/start"
cat > "$viewer/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
    <key>CFBundleIdentifier</key><string>local.blood-image.viewer</string>
    <key>CFBundleName</key><string>Blood Image</string>
    <key>CFBundleExecutable</key><string>start</string>
    <key>CFBundleIconFile</key><string>icon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.0</string>
    <key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF

plist="$app/Contents/Info.plist"
plutil -remove CFBundleIconName "$plist" 2>/dev/null || true
plutil -replace CFBundleIdentifier -string local.blood-image "$plist"
plutil -replace CFBundleShortVersionString -string 0.1.0 "$plist"
plutil -replace CFBundleIconFile -string icon "$plist"
plutil -replace LSUIElement -bool true "$plist"
plutil -replace CFBundleDocumentTypes -json '[
  {"CFBundleTypeName": "Image", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Alternate",
   "LSItemContentTypes": ["public.png", "public.jpeg", "com.compuserve.gif", "org.webmproject.webp",
                          "com.microsoft.bmp", "public.tiff", "com.truevision.tga-image"]},
  {"CFBundleTypeName": "Image", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Alternate",
   "CFBundleTypeExtensions": ["qoi", "ppm"]},
  {"CFBundleTypeName": "Folder", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Alternate",
   "LSItemContentTypes": ["public.folder"]}
]' "$plist"

codesign --force --sign - "$app/Contents/Helpers/Blood Image.app"
codesign --force --sign - "$app"
echo "built $PWD/$app"
