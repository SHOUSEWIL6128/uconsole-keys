#!/usr/bin/env bash
# uconsole-keys installer
# Usage: ./install.sh [--wm labwc|hyprland|sway|i3|openbox] [--mod ALT|SUPER|CTRL]
#                     [--no-reload] [--reset] [--uninstall]
set -euo pipefail

WM=""; MOD=""; NO_RELOAD=0; RESET=0; UNINSTALL=0
while [ $# -gt 0 ]; do
  case "$1" in
    --wm)  WM="${2:?--wm needs a value}"; shift 2 ;;
    --mod) MOD="${2:?--mod needs a value}"; shift 2 ;;
    --no-reload) NO_RELOAD=1; shift ;;
    --reset) RESET=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

command -v python3 >/dev/null 2>&1 || { echo "python3 is required (sudo apt install python3)"; exit 1; }

HERE="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
CFG="$HOME/.config/uconsole-keys"
TOOL="$BIN/uconsole-keys"

if [ "$UNINSTALL" -eq 1 ]; then
  if [ -x "$TOOL" ]; then "$TOOL" remove ${WM:+--wm "$WM"} || true; fi
  rm -f "$TOOL"
  echo "Removed the tool. Your shortcut list is still in $CFG (delete it if you like)."
  exit 0
fi

mkdir -p "$BIN" "$CFG"
install -m 755 "$HERE/bin/uconsole-keys" "$TOOL"

if [ -f "$CFG/shortcuts.conf" ] && [ "$RESET" -eq 0 ]; then
  echo "Keeping your existing $CFG/shortcuts.conf (use --reset to replace it)."
else
  [ -f "$CFG/shortcuts.conf" ] && cp "$CFG/shortcuts.conf" "$CFG/shortcuts.conf.bak-$(date +%Y%m%d-%H%M%S)"
  cp "$HERE/shortcuts.conf" "$CFG/shortcuts.conf"
fi

args=(apply)
[ -n "$WM" ] && args+=(--wm "$WM")
[ -n "$MOD" ] && args+=(--mod "$MOD")
[ "$NO_RELOAD" -eq 1 ] && args+=(--no-reload)
"$TOOL" "${args[@]}"

echo
"$TOOL" check || true

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo; echo "Note: $BIN is not in your PATH. Shortcuts use the full path, so they still work," \
          "but add it to run 'uconsole-keys' by name." ;;
esac
echo
echo "Edit $CFG/shortcuts.conf, then run: uconsole-keys apply"
