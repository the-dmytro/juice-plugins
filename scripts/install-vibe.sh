#!/bin/sh
# Install Juice into Mistral Vibe from this checkout.
# Vibe has no plugin marketplace: it loads plugin folders from
# ~/.vibe/plugins (user) or ./.vibe/plugins (project). This copies the
# committed ChatGPT/Agent Plugins variant there; rerun it to update.
# Usage: scripts/install-vibe.sh [--project DIR]
set -eu

usage() { echo "usage: $0 [--project DIR]" >&2; exit 2; }

name=juice
variant=plugins/chatgpt/juice
marker=.vibe-install-source
repo_root="$(cd "$(dirname "$0")/.." && pwd)"

case $# in
    0) plugins_dir="${VIBE_HOME:-$HOME/.vibe}/plugins" ;;
    2) [ "$1" = --project ] || usage; plugins_dir="$(cd "$2" && pwd)/.vibe/plugins" ;;
    *) usage ;;
esac
dest="$plugins_dir/$name"

if [ -e "$dest" ] && [ ! -f "$dest/$marker" ]; then
    echo "refusing to replace $dest: it was not installed by this script" >&2
    exit 1
fi
git -C "$repo_root" rev-parse --verify -q HEAD >/dev/null ||
    { echo "$repo_root is not a Git checkout with a commit" >&2; exit 1; }

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
git -C "$repo_root" archive --format=tar "HEAD:$variant" | tar -x -C "$staging"
git -C "$repo_root" rev-parse HEAD > "$staging/$marker"

mkdir -p "$plugins_dir"
rm -rf "$dest"
mv "$staging" "$dest"
trap - EXIT

echo "Installed $name into $dest"
echo "In Vibe, run /reload-plugins (or start a new session), then /mcp login juice."
