#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
cd "$(dirname "$0")/.."
id=$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Id"])')
version=$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
rm -rf package/contents/locale
for po in po/*.po; do
    language=$(basename "$po" .po)
    mkdir -p "package/contents/locale/$language/LC_MESSAGES"
    msgfmt --check -o "package/contents/locale/$language/LC_MESSAGES/plasma_applet_$id.mo" "$po"
done
mkdir -p dist
output="dist/marknote-notes-$version.plasmoid"
rm -f "$output"
(cd package && zip -qr "../$output" . -x '*.swp')
echo "$output"
