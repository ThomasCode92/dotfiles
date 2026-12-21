#!/usr/bin/env bash

# Install and apply the Catppuccin KDE global theme non-interactively.
# Also installs the Catppuccin Mocha Konsole color scheme.
# Values match the rest of the dotfiles:
#   flavour 1 = Mocha, accent 13 = Blue, window decoration 2 = Classic.
# --no-cursor keeps the current cursor theme untouched.

set -euo pipefail

readonly REPO_URL="https://github.com/catppuccin/kde.git"
readonly KONSOLE_REPO_URL="https://github.com/catppuccin/konsole.git"
readonly FLAVOUR=1
readonly ACCENT=13
readonly WINDOW_DECORATION=2

case "${XDG_CURRENT_DESKTOP:-}" in
  "" | *[Kk][Dd][Ee]* | *[Pp][Ll][Aa][Ss][Mm][Aa]*) ;;
  *)
    echo "❌ Current desktop (${XDG_CURRENT_DESKTOP}) is not KDE Plasma; skipping Catppuccin KDE theme." >&2
    exit 1
    ;;
esac

for tool in git tar kpackagetool6 kwriteconfig6 plasma-apply-lookandfeel; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "❌ Missing required command: $tool" >&2
    exit 1
  fi
done

echo "🎨 Installing latest Catppuccin KDE theme..."

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

git clone --quiet --depth 1 "$REPO_URL" "$work_dir/catppuccin-kde"

(
  cd "$work_dir/catppuccin-kde"
  ./install.sh --quiet --no-cursor "$FLAVOUR" "$ACCENT" "$WINDOW_DECORATION" auto
)

echo "🖥️ Installing Catppuccin Mocha Konsole color scheme..."

konsole_dir="${XDG_DATA_HOME:-$HOME/.local/share}/konsole"
mkdir -p "$konsole_dir"

git clone --quiet --depth 1 "$KONSOLE_REPO_URL" "$work_dir/catppuccin-konsole"
install -m 0644 \
  "$work_dir/catppuccin-konsole/themes/catppuccin-mocha.colorscheme" \
  "$konsole_dir/catppuccin-mocha.colorscheme"

echo "✅ Catppuccin KDE theme and Konsole color scheme installed"
