#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
version="$(sed -n 's/^version=//p' module/module.prop)"
out="dist/shellrootoff_${version}.zip"

mkdir -p dist
rm -f "$out"

# The module installer expects module.prop and the scripts at the zip root.
(cd module && zip -r9 -q "../$out" .)

echo "Built $out"
