#!/usr/bin/env bash
# Installs (or upgrades) every widget in ./plasmoids for the current user.
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v kpackagetool6 >/dev/null; then
  echo "kpackagetool6 not found. These widgets need KDE Plasma 6." >&2
  exit 1
fi

for dir in plasmoids/*/; do
  dir="${dir%/}"
  echo "-> $(basename "$dir")"
  kpackagetool6 -t Plasma/Applet -u "$dir" >/dev/null 2>&1 \
    || kpackagetool6 -t Plasma/Applet -i "$dir"
done

command -v playerctl >/dev/null || echo "note: 'playerctl' is missing; the record player needs it (sudo apt install playerctl)"
echo
echo "Done. Right-click the desktop > Add or Manage Widgets > search 'pixel'."
echo "If a widget does not show up: kquitapp6 plasmashell; kstart plasmashell"
