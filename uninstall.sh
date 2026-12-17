#!/usr/bin/env bash
# Removes every widget that install.sh put in place.
set -euo pipefail
cd "$(dirname "$0")"
for dir in plasmoids/*/; do
  id=$(grep -oP '"Id"\s*:\s*"\K[^"]+' "${dir}metadata.json")
  echo "-> removing $id"
  kpackagetool6 -t Plasma/Applet -r "$id" || true
done
