#!/usr/bin/env bash
set -euo pipefail

# Run from the repository root, or pass an output directory as the first argument.
output_dir="${1:-inventory/installed-apps-$(date +%F)}"
mkdir -p "$output_dir"

if ! command -v pacman >/dev/null 2>&1; then
  printf 'Error: pacman was not found. Run this script on Arch Linux.\n' >&2
  exit 1
fi

LC_ALL=C pacman -Qqen | LC_ALL=C sort -u > "$output_dir/pacman-explicit-repo.txt"
LC_ALL=C pacman -Qqem | LC_ALL=C sort -u > "$output_dir/pacman-explicit-foreign.txt"
LC_ALL=C pacman -Q  | LC_ALL=C sort > "$output_dir/pacman-all-with-versions.txt"
LC_ALL=C pacman -Qm | LC_ALL=C sort > "$output_dir/pacman-foreign-with-versions.txt"

if command -v flatpak >/dev/null 2>&1; then
  {
    printf 'application\tname\tversion\torigin\tinstallation\n'
    flatpak list --app --columns=application,name,version,origin,installation | LC_ALL=C sort
  } > "$output_dir/flatpak-apps.txt"
else
  printf '# Flatpak is not installed.\n' > "$output_dir/flatpak-apps.txt"
fi

{
  for app_dir in \
    "$HOME/.local/share/applications" \
    /usr/local/share/applications \
    /usr/share/applications
  do
    if [[ -d "$app_dir" ]]; then
      find "$app_dir" -type f -name '*.desktop' -printf '%f\n'
    fi
  done
} 2>/dev/null | LC_ALL=C sort -u > "$output_dir/desktop-launchers.txt"

printf 'Inventory saved to: %s\n' "$output_dir"
printf 'Review the files before committing them to the public repository.\n'
