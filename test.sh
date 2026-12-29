#!/bin/sh
# Installs, recolors and removes both themes with the t3 on PATH, in a temporary data folder.
# Usage: sh test.sh sh install.sh   or   sh test.sh powershell install.ps1
set -eu
shell=$1 script=$2
T3CODE_HOME=$(mktemp -d)
if command -v cygpath >/dev/null; then T3CODE_HOME=$(cygpath -m "$T3CODE_HOME"); fi
export T3CODE_HOME
trap 'rm -rf "$T3CODE_HOME"' EXIT
mkdir "$T3CODE_HOME/userdata"
theme=$T3CODE_HOME/userdata/themes/system24.json
shadow=$T3CODE_HOME/userdata/themes/shadow.json
settings=$T3CODE_HOME/userdata/settings.json

case $script in
    *.ps1) dash=-; run() { "$shell" -NoProfile -ExecutionPolicy Bypass -File "$script" "$@"; } ;;
    *) dash=--; run() { "$shell" "$script" "$@"; } ;;
esac
fail() { echo "Failed: $1"; exit 1; }

# The command of the README: the script comes through a pipe, and Enter answers every question.
# It downloads the published theme, so only the script itself is the one under test.
case $script in
    *.ps1)
        printf '\n\n\n' | "$shell" -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -Raw '$script' | iex"
        grep -q '"accent": "#bd8cda"' "$theme" || fail 'the piped command installs system24'
        run -Uninstall ;;
esac

run ${dash}yes
grep -q '"accent": "#bd8cda"' "$theme" || fail 'purple is the first accent'
grep -q '"defaultTheme": "system24"' "$settings" || fail 'T3 Code uses the theme'
run ${dash}accent green
grep -q '"accent": "#7fc8a9"' "$theme" || fail 'a named accent'
run ${dash}yes
grep -q '"accent": "#7fc8a9"' "$theme" || fail 'an update keeps the accent'
if run ${dash}accent mauve; then fail 'an unknown color is refused'; fi
run ${dash}theme SHADOW ${dash}yes
grep -q '"accent": "#79c7d6"' "$shadow" || fail 'cyan is the first accent of SHADOW'
grep -q '"defaultTheme": "shadow"' "$settings" || fail 'T3 Code uses SHADOW'
[ -f "$theme" ] || fail 'SHADOW leaves system24 in place'
run ${dash}uninstall ${dash}theme system24
[ ! -f "$theme" ] || fail 'only system24 is removed'
grep -q '"defaultTheme": "shadow"' "$settings" || fail 'SHADOW stays on'
run ${dash}accent red
grep -q '"accent": "#e67e80"' "$shadow" || fail 'an update without a name keeps SHADOW'
if run ${dash}theme mauve ${dash}yes; then fail 'an unknown theme is refused'; fi
run ${dash}theme system24 ${dash}yes
run ${dash}uninstall
[ ! -f "$theme" ] && [ ! -f "$shadow" ] || fail 'both themes are removed'
if grep -E 'system24|shadow' "$settings"; then fail 'T3 Code forgets the theme'; fi
echo 'Install, recolor, update and removal work'
