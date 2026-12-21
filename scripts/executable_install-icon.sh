#!/usr/bin/env bash

# Install a custom SVG icon into a user icon theme.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ~/scripts/install-icon.sh <icon.svg> <icon-name> [alias-name ...]

Install an SVG into the user's icon theme. The icon name and aliases should
match the Icon= name used by desktop entries (without .svg).

Options are configured with environment variables:
  ICON_THEME   User icon theme to override (default: char-white)
  XDG_DATA_HOME  Base data directory (default: ~/.local/share)

Examples:
  ~/scripts/install-icon.sh ~/.local/share/chezmoi/assets/icons/obsidian.svg obsidian md.obsidian.Obsidian
  ICON_THEME=Papirus ~/scripts/install-icon.sh ~/Pictures/example.svg example
EOF
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

if [[ ${1:-} == -h || ${1:-} == --help ]]; then
  usage
  exit 0
fi

[[ $# -ge 2 ]] || { usage >&2; exit 2; }

src=$1
icon_name=$2
shift 2
aliases=("$@")

theme=${ICON_THEME:-char-white}
data_home=${XDG_DATA_HOME:-$HOME/.local/share}

[[ -f "$src" ]] || die "SVG file not found: $src"
[[ "$src" == *.svg ]] || die "Expected an SVG file: $src"
[[ "$theme" =~ ^[[:alnum:]_.+-]+$ ]] || die "Invalid icon theme name: $theme"
[[ "$theme" != hicolor ]] || die "Choose a visual icon theme, not hicolor"

for name in "$icon_name" "${aliases[@]}"; do
  [[ "$name" =~ ^[[:alnum:]_.+-]+$ ]] || die "Invalid icon name: $name"
done

install_theme_icon() {
  local theme_name=$1
  local dest_dir="$data_home/icons/$theme_name/apps/scalable"
  local primary="$icon_name.svg"

  mkdir -p "$dest_dir"
  install -m 0644 "$src" "$dest_dir/$primary"
  for alias in "${aliases[@]}"; do
    ln -sfn "$primary" "$dest_dir/$alias.svg"
  done
  printf 'Installed %s into %s\n' "$icon_name" "$dest_dir"
}

install_theme_icon "$theme"
if command -v kbuildsycoca6 >/dev/null 2>&1; then
  kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
  kbuildsycoca5 --noincremental >/dev/null 2>&1 || true
fi
