#!/usr/bin/env bash
# Post-process a Godot 4.7.2 web export so each deploy uses a new pack URL.
# Usage: tools/version_web_build.sh <export dir> <build id (7-40 hex chars)>
# Renames index.pck to index-<id>.pck, points GODOT_CONFIG.mainPack at it and
# passes "build=<id>" to the game as a user argument (shown on the launch scene).
set -euo pipefail
dir="$1"
id="$2"
[[ "$id" =~ ^[0-9a-f]{7,40}$ ]] || { echo "build id must be 7-40 lowercase hex chars" >&2; exit 1; }
html="$dir/index.html"
pack="index-$id.pck"
test -s "$dir/index.pck"
grep -q '"executable":"index"' "$html"
grep -q '"fileSizes":{"index.pck":' "$html"
grep -q '"args":\[\],' "$html"
mv "$dir/index.pck" "$dir/$pack"
sed -i \
  -e "s/\"fileSizes\":{\"index.pck\":/\"fileSizes\":{\"$pack\":/" \
  -e "s/\"args\":\[\],/\"args\":[\"--\",\"build=$id\"],\"mainPack\":\"$pack\",/" \
  "$html"
grep -q "\"mainPack\":\"$pack\"" "$html"
grep -q "\"fileSizes\":{\"$pack\":" "$html"
grep -q "\"args\":\[\"--\",\"build=$id\"\]" "$html"
test -s "$dir/$pack"
test ! -e "$dir/index.pck"
echo "Versioned web build: $pack"
