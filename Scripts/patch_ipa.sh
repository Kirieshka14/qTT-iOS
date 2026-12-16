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

DYLIB_LOAD_PATH="@executable_path/Frameworks/qTT.dylib"

if command -v insert_dylib >/dev/null 2>&1; then
    insert_dylib --strip-codesig --inplace "$DYLIB_LOAD_PATH" "$EXEC_PATH"
else
    python3 - "$EXEC_PATH" "$DYLIB_LOAD_PATH" <<'PY'
import sys, lief

exec_path, dylib_path = sys.argv[1], sys.argv[2]
fat = lief.MachO.parse(exec_path)
if fat is None:
    raise RuntimeError(f"Failed to parse Mach-O binary: {exec_path}")

for bin_obj in fat:
    if bin_obj.has_code_signature:
        bin_obj.remove_signature()
    already = any(lib.name == dylib_path for lib in bin_obj.libraries)
    if not already:
        bin_obj.add_library(dylib_path)

fat.write(exec_path)
print(f"Injected {dylib_path} into {exec_path} via LIEF")
PY
fi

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
