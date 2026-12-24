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
    T3CODE_HOME=${T3CODE_HOME:-$HOME/.t3}
    export T3CODE_HOME
    themes=$T3CODE_HOME/userdata/themes

    if [ "$uninstall" ]; then
        removed='' current=$(run_t3 theme show || true)
        for id in ${id:-system24 shadow}; do
            [ -f "$themes/$id.json" ] || continue
            case $current in
                *"Environment theme: \"$id\""*) run_t3 theme clear >/dev/null || true ;;
            esac
            rm -f "$themes/$id.json"
            removed=1
            echo "$(name_of "$id") removed."
        done
        [ "$removed" ] || echo 'The theme is not installed.'
        return
    fi

    [ -d "$T3CODE_HOME/userdata" ] || fail "T3 Code has not been set up in $T3CODE_HOME. Open it once, then run this again."
    if [ ! "$id" ]; then
        id=system24
        # An update without a question keeps SHADOW when that is the only one installed.
        if [ -f "$themes/shadow.json" ] && [ ! -f "$themes/system24.json" ]; then id=shadow; fi
        # The script itself may be stdin, so the answer comes from the terminal.
        while [ ! "$yes$accent" ] && { : </dev/tty; } 2>/dev/null; do
            printf 'Theme: system24 or shadow. Enter for %s: ' "$id" >/dev/tty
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
            printf 'Accent color: %s or #rrggbb. Enter for %s: ' "$names" "${current:-$first}" >/dev/tty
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

    if run_t3 theme set "$work/$id.json" >/dev/null; then
        echo "$name is on. T3 Code switches to it by itself."
    else
        mkdir -p "$themes"
        cp "$work/$id.json" "$installed"
        echo "$name is installed. Turn it on in T3 Code: Settings, Appearance, $name."
    fi
    version=$(run_t3 --version | sed -n 's/.*[^0-9]*\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' | head -n 1) || true
    case $version in
        0.0.*|0.1.[0-9]) echo "T3 Code $version uses only the colors. Update it to 0.1.10 or newer for the frames and labels." ;;
    esac
    echo 'Another accent later: run this again, or duplicate the theme in Settings, Appearance.'
}

fail() { echo "$1" >&2; exit 1; }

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
