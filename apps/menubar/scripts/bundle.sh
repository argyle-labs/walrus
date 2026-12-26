#!/bin/sh
set -eu
binary=$1 plist=$2 app=$3
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$binary" "$app/Contents/MacOS/WalrusMenuBar"
cp "$plist" "$app/Contents/Info.plist"
codesign --force --sign - "$app"
