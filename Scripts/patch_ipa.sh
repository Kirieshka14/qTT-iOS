#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 4 ]; then
    echo "Usage: $0 <input.ipa> <qTT.dylib> <qTTResources.bundle> <output.ipa> [display_name] [icon_png]"
    exit 1
fi

INPUT_IPA="$1"
DYLIB="$2"
BUNDLE="$3"
OUTPUT_IPA="$4"
DISPLAY_NAME="${5:-qTT}"
ICON_PNG="${6:-}"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

unzip -q "$INPUT_IPA" -d "$WORKDIR"
APP_DIR="$(find "$WORKDIR/Payload" -maxdepth 1 -name "*.app" | head -n 1)"
if [ -z "$APP_DIR" ]; then
    echo "ERROR: No .app found inside Payload/"
    exit 1
fi

EXEC_NAME="$(python3 -c 'import plistlib,sys; print(plistlib.load(open(sys.argv[1],"rb"))["CFBundleExecutable"])' "$APP_DIR/Info.plist")"
EXEC_PATH="$APP_DIR/$EXEC_NAME"

mkdir -p "$APP_DIR/Frameworks"

# Remove conflicting pre-injected third-party TikTok tweaks (e.g. DLTikTok, BHTikTok, LRD)
for foreign in DLTikTok.dylib BHTikTok.dylib BHTikTokPlus.dylib TikTokLRD.dylib libellekit.dylib CydiaSubstrate.framework; do
    if [ -e "$APP_DIR/Frameworks/$foreign" ]; then
        echo "Removing conflicting pre-injected tweak: $foreign"
        rm -rf "$APP_DIR/Frameworks/$foreign"
    fi
done

cp "$DYLIB" "$APP_DIR/Frameworks/qTT.dylib"
cp -R "$BUNDLE" "$APP_DIR/qTTResources.bundle"

DYLIB_LOAD_PATH="@executable_path/Frameworks/qTT.dylib"

python3 - "$EXEC_PATH" "$DYLIB_LOAD_PATH" <<'PY'
import sys, lief

exec_path, dylib_path = sys.argv[1], sys.argv[2]
fat = lief.MachO.parse(exec_path)
if fat is None:
    raise RuntimeError(f"Failed to parse Mach-O binary: {exec_path}")

foreign_names = ("DLTikTok", "BHTikTok", "TikTokLRD", "CydiaSubstrate", "libellekit", "Substitute")

for bin_obj in fat:
    # Keep LC_CODE_SIGNATURE intact so iOS signers (SideStore/AltStore/zsign) can re-sign in place
    for lib in list(bin_obj.libraries):
        if any(f in lib.name for f in foreign_names):
            print(f"Stripping foreign LC_LOAD_DYLIB: {lib.name}")
            bin_obj.remove(lib)
    already = any(lib.name == dylib_path for lib in bin_obj.libraries)
    if not already:
        bin_obj.add_library(dylib_path)

fat.write(exec_path)
print(f"Injected {dylib_path} into {exec_path} via LIEF")
PY

# Replace app icon with custom qTT logo and update Info.plist
if [ -n "$ICON_PNG" ] && [ -f "$ICON_PNG" ]; then
    python3 - "$APP_DIR" "$ICON_PNG" "$DISPLAY_NAME" <<'PY'
import os, plistlib, sys
from PIL import Image

app_dir, icon_png, display_name = sys.argv[1], sys.argv[2], sys.argv[3]
src = Image.open(icon_png).convert("RGBA")
# Flatten alpha onto solid background for iOS SpringBoard icon compliance
bg = Image.new("RGB", src.size, (22, 24, 35))
bg.paste(src, mask=src.split()[3])

sizes = {
    "AppIcon_qTT60x60@2x.png": 120,
    "AppIcon_qTT60x60@3x.png": 180,
    "AppIcon_qTT76x76@2x~ipad.png": 152,
    "AppIcon_qTT83.5x83.5@2x~ipad.png": 167,
    "AppIcon_TikTok60x60@2x.png": 120,
    "AppIcon_TikTok60x60@3x.png": 180,
    "AppIcon_TikTok76x76@2x~ipad.png": 152,
}
for fname, px in sizes.items():
    bg.resize((px, px), Image.Resampling.LANCZOS).save(os.path.join(app_dir, fname), "PNG")

plist_path = os.path.join(app_dir, "Info.plist")
with open(plist_path, "rb") as f:
    pl = plistlib.load(f)

if display_name:
    pl["CFBundleDisplayName"] = display_name

pl["CFBundleIcons"] = {
    "CFBundlePrimaryIcon": {
        "CFBundleIconFiles": ["AppIcon_qTT60x60"],
        "UIPrerenderedIcon": True,
    }
}
pl["CFBundleIcons~ipad"] = {
    "CFBundlePrimaryIcon": {
        "CFBundleIconFiles": ["AppIcon_qTT60x60", "AppIcon_qTT76x76", "AppIcon_qTT83.5x83.5"],
        "UIPrerenderedIcon": True,
    }
}

with open(plist_path, "wb") as f:
    plistlib.dump(pl, f, fmt=plistlib.FMT_BINARY)
print("Replaced iOS AppIcon with custom qTT logo")
PY
elif [ -n "$DISPLAY_NAME" ]; then
    python3 - "$APP_DIR/Info.plist" "$DISPLAY_NAME" <<'PY'
import plistlib, sys
path, name = sys.argv[1], sys.argv[2]
with open(path, "rb") as f:
    pl = plistlib.load(f)
pl["CFBundleDisplayName"] = name
with open(path, "wb") as f:
    plistlib.dump(pl, f, fmt=plistlib.FMT_BINARY)
PY
fi

# Strip Watch/Plugins that break free-account sideloading
rm -rf "$APP_DIR/Watch" "$APP_DIR/PlugIns"

OUT_ABS="$(cd "$(dirname "$OUTPUT_IPA")" && pwd)/$(basename "$OUTPUT_IPA")"
(cd "$WORKDIR" && zip -qry "$OUT_ABS" Payload)
echo "Patched IPA created: $OUT_ABS"
