#!/bin/bash
# Save or apply the Rex app's appearance settings (theme, font, tabs, sidebar).
# Rex keeps these in macOS preferences, not in ~/.config/rex, so they are
# copied to and from settings.plist next to this script.
#
#   settings.sh save    copy this Mac's settings into settings.plist
#   settings.sh apply   write settings.plist into this Mac's settings
#
# Quit Rex before applying: a running Rex writes its own settings back on quit.

set -euo pipefail

DOMAIN="com.superlogical.rex"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILE="$DIR/settings.plist"

KEYS=(
    Workspace.appearance
    Workspace.darkThemeID
    Workspace.lightThemeID
    Workspace.customThemes
    Workspace.darkUsesExtendedThemePalette
    Workspace.interfaceStyle
    Workspace.appIcon
    Workspace.cursorShadersEnabled
    Workspace.paneDensity
    Workspace.activityGrouping
    Workspace.sidebarPosition
    Workspace.sidebarShowsActivity
    Workspace.sidebarTextPointSize
    Workspace.sidebarWidth
    Workspace.tabBarEdge
    Workspace.tabIconTintMode
    Workspace.tabStyle
    Workspace.terminalCharacterSpacing
    Workspace.terminalCursorStyle
    Workspace.terminalFontName
    Workspace.terminalFontPointSize
    Workspace.terminalFontSmoothing
    Workspace.terminalUseThemePalette
    Workspace.terminalUsesDisplayP3
)

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
defaults export "$DOMAIN" "$tmp/current.plist" 2>/dev/null || plutil -create xml1 "$tmp/current.plist"

case "${1:-}" in
    save)
        python3 -I - "$tmp/current.plist" "$FILE" "${KEYS[@]}" <<'PY'
import plistlib, sys
src, dest, keys = sys.argv[1], sys.argv[2], sys.argv[3:]
current = plistlib.load(open(src, "rb"))
plistlib.dump({k: current[k] for k in keys if k in current}, open(dest, "wb"))
PY
        echo "Saved Rex settings to $FILE"
        ;;
    apply)
        if pgrep -xq Rex; then
            echo "Rex is running. Quit Rex, then run: $0 apply" >&2
            exit 1
        fi
        python3 -I - "$tmp/current.plist" "$FILE" <<'PY'
import plistlib, sys
current_path, saved_path = sys.argv[1], sys.argv[2]
current = plistlib.load(open(current_path, "rb"))
current.update(plistlib.load(open(saved_path, "rb")))
plistlib.dump(current, open(current_path, "wb"))
PY
        defaults import "$DOMAIN" "$tmp/current.plist"
        echo "Applied Rex settings from $FILE"
        ;;
    *)
        echo "Usage: $0 save|apply" >&2
        exit 1
        ;;
esac
