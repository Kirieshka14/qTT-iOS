#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 4 ]; then
    echo "Usage: $0 <input.ipa> <qTT.dylib> <qTTResources.bundle> <output.ipa> [display_name]"
    exit 1
fi

INPUT_IPA="$1"
DYLIB="$2"
BUNDLE="$3"
OUTPUT_IPA="$4"
DISPLAY_NAME="${5:-qTT}"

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
cp "$DYLIB" "$APP_DIR/Frameworks/qTT.dylib"
cp -R "$BUNDLE" "$APP_DIR/qTTResources.bundle"

insert_dylib --strip-codesig --inplace "@executable_path/Frameworks/qTT.dylib" "$EXEC_PATH"

if [ -n "$DISPLAY_NAME" ]; then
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
