#!/bin/sh
# Installs the system24 or SHADOW theme in T3 Code on macOS and Linux and turns it on.
#   curl -fsSL https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.sh | sh
# T3 Code can stay open. Running it again updates the theme and keeps your accent color.
#   --theme NAME     system24 or shadow. Skips the question
#   --accent COLOR   purple, blue, cyan, green, amber, red, pink or #rrggbb. Skips the question
#   --yes            ask nothing
#   --uninstall      remove both themes, or only the one named with --theme, and go back to T3 Code's own look
set -eu

main() {
    source=https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main
    names='purple, blue, cyan, green, amber, red, pink'
    accent='' yes='' uninstall='' id=''
    while [ $# -gt 0 ]; do
        case $1 in
            --theme) id=$(printf %s "${2:-}" | tr 'A-Z' 'a-z')
                case $id in system24|shadow) shift ;; *) fail '--theme needs system24 or shadow.' ;; esac ;;
            --accent) [ $# -gt 1 ] || fail '--accent needs a color.'; accent=$2; shift ;;
            --yes) yes=1 ;;
            --uninstall) uninstall=1 ;;
            *) fail "Unknown option $1" ;;
        esac
        shift
    done
    start_ui
    T3CODE_HOME=${T3CODE_HOME:-$HOME/.t3}
    export T3CODE_HOME
    themes=$T3CODE_HOME/userdata/themes

    if [ "$uninstall" ]; then
        title 'Removing T3 Code // system24'
        removed='' current=$(run_t3 theme show || true)
        for id in ${id:-system24 shadow}; do
            [ -f "$themes/$id.json" ] || continue
            case $current in
                *"Environment theme: \"$id\""*) run_t3 theme clear >/dev/null || true ;;
            esac
            rm -f "$themes/$id.json"
            removed=1
            step 'Removed' "$(name_of "$id")"
        done
        if [ "$removed" ]; then finish 'Done.'; else finish 'The theme is not installed.'; fi
        return
    fi

    [ -d "$T3CODE_HOME/userdata" ] || fail "T3 Code has not been set up in $T3CODE_HOME. Open it once, then run this again."
    title 'T3 Code system24 setup'
    if [ ! "$id" ]; then
        id=system24
        # An update without a question keeps SHADOW when that is the only one installed.
        if [ -f "$themes/shadow.json" ] && [ ! -f "$themes/system24.json" ]; then id=shadow; fi
        # The script itself may be stdin, so the answer comes from the terminal.
        while [ ! "$yes$accent" ] && { : </dev/tty; } 2>/dev/null; do
            ask "Theme: system24 or shadow. Enter for $id:"
            read -r answer </dev/tty || break
            case $(printf %s "$answer" | tr 'A-Z' 'a-z') in
                '') break ;;
                system24) id=system24; break ;;
                shadow) id=shadow; break ;;
                *) echo "'$answer' is not one of the themes." >/dev/tty ;;
            esac
        done
    fi
    name=$(name_of "$id")
    installed=$themes/$id.json
    first=purple
    [ "$id" = system24 ] || first=cyan

    if [ "$accent" ]; then
        color=$(color_of "$accent") || fail "'$accent' is not a color. Use $names or #rrggbb."
    else
        current=''
        [ ! -f "$installed" ] || current=$(sed -n 's/.*"accent": *"\(#[0-9a-fA-F]\{6\}\)".*/\1/p' "$installed" | head -n 1)
        color=${current:-$(color_of "$first")}
        while [ ! "$yes" ] && { : </dev/tty; } 2>/dev/null; do
            ask "Accent color: $names or #rrggbb. Enter for ${current:-$first}:"
            read -r answer </dev/tty || break
            [ "$answer" ] || break
            if picked=$(color_of "$answer"); then color=$picked; break; fi
            echo "'$answer' is not a color." >/dev/tty
        done
    fi

    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    here=$(dirname "$0")
    if [ -f "$here/install.sh" ] && [ -f "$here/$id.json" ]; then
        cp "$here/$id.json" "$work/original.json"
    else
        curl -fsSL "$source/$id.json" -o "$work/original.json"
    fi
    # The file name becomes the id of the theme.
    sed "s/^  \"accent\": *\"[^\"]*\"/  \"accent\": \"$color\"/" "$work/original.json" >"$work/$id.json"

    step 'Accent' "$color"
    if run_t3 theme set "$work/$id.json" >/dev/null; then
        result="$name is on. T3 Code switches to it by itself."
    else
        mkdir -p "$themes"
        cp "$work/$id.json" "$installed"
        result="$name is installed. Turn it on in T3 Code: Settings, Appearance, $name."
    fi
    version=$(run_t3 --version | sed -n 's/.*[^0-9]*\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' | head -n 1) || true
    case $version in
        0.0.*|0.1.[0-9]) note "T3 Code $version uses only the colors. Update it to 0.1.10 or newer for the frames and labels." ;;
    esac
    step 'Another accent' 'run this again, or duplicate the theme in Settings, Appearance'
    finish "$result"
}

# <shared look>
accent_rgb='189;140;218' accent_256=140
logo() {
    row '219;192;235' 182 '████████╗██████╗      ██████╗ ██████╗ ██████╗ ███████╗'
    row '206;169;227' 182 '╚══██╔══╝╚════██╗    ██╔════╝██╔═══██╗██╔══██╗██╔════╝'
    row '194;149;221' 140 '   ██║    █████╔╝    ██║     ██║   ██║██║  ██║█████╗'
    row '174;129;201' 140 '   ██║    ╚═══██╗    ██║     ██║   ██║██║  ██║██╔══╝'
    row '144;106;166' 97 '   ██║   ██████╔╝    ╚██████╗╚██████╔╝██████╔╝███████╗'
    row '110;81;126' 60 '   ╚═╝   ╚═════╝      ╚═════╝ ╚═════╝ ╚═════╝ ╚══════╝'
}
# Colors and the logo need a terminal. Anything else gets plain lines.
start_ui() {
    fancy=''
    [ -t 1 ] && [ ! "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != dumb ] || return 0
    case ${LC_ALL:-${LC_CTYPE:-${LANG:-}}} in *[Uu][Tt][Ff]*) ;; *) return 0 ;; esac
    width=$(tput cols 2>/dev/null) || width=80
    [ "$width" -ge 60 ] || return 0
    fancy=1
    esc=$(printf '\033')
    bold="$esc[1m" off="$esc[0m"
    accent_on=$(tone "$accent_rgb" "$accent_256")
    dim=$(tone '128;134;139' 245)
}
# Terminal on older macOS versions has only 256 colors.
tone() {
    case ${COLORTERM:-} in truecolor|24bit) printf '%s[38;2;%sm' "$esc" "$1" ;; *) printf '%s[38;5;%sm' "$esc" "$2" ;; esac
}
row() { printf '  %s%s%s\n' "$(tone "$1" "$2")" "$3" "$off"; }
title() {
    [ "$fancy" ] || { echo "$1"; return; }
    echo
    [ "$width" -lt 78 ] || { logo; echo; }
    printf '  %s●%s  %s%s%s\n' "$accent_on" "$off" "$bold" "$1" "$off"
}
gap() { printf '  %s│%s\n' "$accent_on" "$off"; }
step() {
    [ "$fancy" ] || { echo "  $1: $2"; return; }
    gap
    lead="├─●  $(printf '%-16s' "$1")"
    printf '%s\n' "$2" | fold -s -w $((width - 24)) | while IFS= read -r line; do
        printf '  %s%s%s%s%s%s\n' "$accent_on" "$lead" "$off" "$dim" "$line" "$off"
        lead='│                    '
    done
}
note() {
    [ "$fancy" ] || { echo "  $1"; return; }
    gap
    mark='!'
    printf '%s\n' "$1" | fold -s -w $((width - 9)) | while IFS= read -r line; do
        printf '  %s│ %s%s  %s\n' "$accent_on" "$mark" "$off" "$line"
        mark=' '
    done
}
# finish TEXT [STEP...] ends with numbered steps.
finish() {
    if [ "$fancy" ]; then gap; printf '  %s└─►  %s%s\n' "$accent_on" "$1" "$off"; else echo "  $1"; fi
    shift
    number=0
    for text; do
        number=$((number + 1))
        if [ ! "$fancy" ]; then echo "  $number. $text"; continue; fi
        lead="$number."
        printf '%s\n' "$text" | fold -s -w $((width - 12)) | while IFS= read -r line; do
            printf '       %s %s\n' "$lead" "$line"
            lead='  '
        done
    done
    echo
}
fail() { echo "$1" >&2; exit 1; }
# </shared look>
ask() {
    if [ "$fancy" ]; then gap >/dev/tty; printf '  %s│ ?%s  %s ' "$accent_on" "$off" "$1" >/dev/tty; else printf '%s ' "$1" >/dev/tty; fi
}

name_of() { if [ "$1" = shadow ]; then echo SHADOW; else echo "$1"; fi; }

color_of() {
    case $(printf %s "$1" | tr 'A-Z' 'a-z') in
        purple) echo '#bd8cda' ;; blue) echo '#7aa2f7' ;; cyan) if [ "$id" = shadow ]; then echo '#79c7d6'; else echo '#6cc7d9'; fi ;; green) echo '#7fc8a9' ;;
        amber) echo '#e0b26c' ;; red) echo '#e67e80' ;; pink) echo '#e58fb7' ;;
        *) printf %s "$1" | sed -n 's/^#\{0,1\}\([0-9a-fA-F]\{6\}\)$/#\1/p' | grep . ;;
    esac
}

# Runs T3 Code's own command line: the t3 command, or the one inside the macOS app.
run_t3() {
    for t3 in "$T3CODE_HOME/bin/t3" "$(command -v t3 || true)" "$HOME/.local/bin/t3"; do
        if [ -x "$t3" ]; then "$t3" "$@" 2>/dev/null; return; fi
    done
    for app in "/Applications/T3 Code"*.app "$HOME/Applications/T3 Code"*.app; do
        for archive in server.asar app.asar; do
            [ -f "$app/Contents/Resources/$archive" ] || continue
            for program in "$app/Contents/MacOS/"*; do
                ELECTRON_RUN_AS_NODE=1 "$program" "$app/Contents/Resources/$archive/apps/server/dist/bin.mjs" "$@" 2>/dev/null
                return
            done
        done
    done
    return 127
}

main "$@"
