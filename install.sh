#!/bin/sh
# Install these dotfiles: copy each config dir from this repo into ~/.config,
# plus the helper scripts in bin/ and the keyview overlay.
# An existing config dir is backed up first as <dir>.bak.<timestamp>.
# Portable: works with GNU and BSD (Chimera) userlands.

set -e

REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BINDIR="$HOME/.local/bin"
STAMP=$(date +%Y%m%d-%H%M%S)

for name in waybar mako mango sway foot rofi wezterm; do
  src="$REPO/$name"
  dest="$CONFIG/$name"

  [ -d "$src" ] || { echo "skip $name (not in repo)"; continue; }

  if [ -d "$dest" ]; then
    cp -R "$dest" "$dest.bak.$STAMP"
    echo "backed up $name -> $dest.bak.$STAMP"
  fi
  mkdir -p "$dest"
  cp -R "$src/." "$dest/"
  echo "installed $name -> $dest"
done

# helper scripts (screenshot, ...)
if [ -d "$REPO/bin" ]; then
  mkdir -p "$BINDIR"
  for f in "$REPO"/bin/*; do
    [ -f "$f" ] || continue
    cp "$f" "$BINDIR/"
    chmod +x "$BINDIR/$(basename "$f")"
    echo "installed $(basename "$f") -> $BINDIR"
  done
fi

# keyview: system-wide keystroke overlay (autostarted from mango/autostart.conf)
if [ -f "$REPO/keyview/keyview" ]; then
  mkdir -p "$BINDIR"
  cp "$REPO/keyview/keyview" "$BINDIR/keyview"
  chmod +x "$BINDIR/keyview"
  echo "installed keyview -> $BINDIR"
  echo "  needs gtk4-layer-shell and your user in the 'input' group"
fi

# ensure bar and waybar scripts are executable
[ -f "$CONFIG/sway/bar.sh" ] && chmod +x "$CONFIG/sway/bar.sh"
[ -d "$CONFIG/waybar/scripts" ] && chmod +x "$CONFIG/waybar/scripts"/* 2>/dev/null || true

echo
echo "Done. Make sure ~/.local/bin is in your PATH, then restart waybar and reload mango/sway."
