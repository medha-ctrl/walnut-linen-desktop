#!/usr/bin/env bash
# Builds one .plasmoid file per widget into ./dist (handy for GitHub releases).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
for dir in plasmoids/*/; do
  name=$(basename "$dir")
  (cd "$dir" && zip -qr "../../dist/$name.plasmoid" .)
  echo "dist/$name.plasmoid"
done
