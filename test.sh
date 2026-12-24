#!/bin/sh
# Installs, recolors and removes the theme with the t3 on PATH, in a temporary data folder.
# Usage: sh test.sh sh install.sh   or   sh test.sh powershell install.ps1
set -eu
shell=$1 script=$2
T3CODE_HOME=$(mktemp -d)
if command -v cygpath >/dev/null; then T3CODE_HOME=$(cygpath -m "$T3CODE_HOME"); fi
export T3CODE_HOME
trap 'rm -rf "$T3CODE_HOME"' EXIT
mkdir "$T3CODE_HOME/userdata"
theme=$T3CODE_HOME/userdata/themes/system24.json
settings=$T3CODE_HOME/userdata/settings.json

case $script in
    *.ps1) dash=-; run() { "$shell" -NoProfile -ExecutionPolicy Bypass -File "$script" "$@"; } ;;
    *) dash=--; run() { "$shell" "$script" "$@"; } ;;
esac
fail() { echo "Failed: $1"; exit 1; }

run ${dash}yes
grep -q '"accent": "#bd8cda"' "$theme" || fail 'purple is the first accent'
grep -q '"defaultTheme": "system24"' "$settings" || fail 'T3 Code uses the theme'
run ${dash}accent green
grep -q '"accent": "#7fc8a9"' "$theme" || fail 'a named accent'
run ${dash}yes
grep -q '"accent": "#7fc8a9"' "$theme" || fail 'an update keeps the accent'
if run ${dash}accent mauve; then fail 'an unknown color is refused'; fi
run ${dash}uninstall
[ ! -f "$theme" ] || fail 'the theme is removed'
if grep system24 "$settings"; then fail 'T3 Code forgets the theme'; fi
echo 'Install, recolor, update and removal work'
