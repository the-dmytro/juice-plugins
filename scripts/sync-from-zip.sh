#!/bin/sh
# Refresh a vendored Juice plugin from a freshly downloaded tryjuice.ai zip.
# Usage: scripts/sync-from-zip.sh claude|chatgpt path/to/juice-<variant>.zip
set -eu

variant="${1:?usage: $0 claude|chatgpt <zip>}"
zip="${2:?usage: $0 claude|chatgpt <zip>}"
case "$variant" in claude|chatgpt) ;; *) echo "variant must be claude or chatgpt" >&2; exit 1 ;; esac

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
dest="$repo_root/plugins/$variant/juice"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

unzip -q "$zip" -d "$work"
# The zip may contain the plugin at its root or inside a single top-level folder.
src="$(dirname "$(find "$work" -name plugin.json -path '*/.claude-plugin/*' | head -n1)")/.."
src="$(cd "$src" && pwd)"
[ -f "$src/plugin.json" ] || { echo "no plugin.json found in $zip" >&2; exit 1; }

rm -rf "$dest"
mkdir -p "$dest"
cp -R "$src"/. "$dest"/
# The marketplace lives at the repo root; drop the vendor's self-referencing one.
rm -f "$dest/.claude-plugin/marketplace.json"
find "$dest" -name .DS_Store -delete

version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$dest/plugin.json" | head -n1)"
echo "Synced $variant plugin (version $version) into $dest"
echo "Remember to bump the version in .claude-plugin/marketplace.json and .cursor-plugin/marketplace.json if it changed."
