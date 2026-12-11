#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
cd "$(dirname "$0")/.."
domain="plasma_applet_$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Id"])')"
sources=$(mktemp)
find package -name '*.qml' -o -name '*.js' | sort > "$sources"
xgettext --from-code=UTF-8 --language=JavaScript \
    -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 \
    --package-name="$domain" --msgid-bugs-address="https://github.com/aleff-eco/marknote-widget/issues" \
    -f "$sources" -o "po/$domain.pot"
rm -f "$sources"
for po in po/*.po; do
    msgmerge -q --update --backup=none "$po" "po/$domain.pot"
done
echo "po/$domain.pot"
