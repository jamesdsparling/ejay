#!/bin/sh
# Verify the disc image and extract it to .re/disc/ in the main checkout (works from a task worktree).
# Usage: tools/extract-disc.sh [ISO]
set -eu
sum=40856940ee2291b0c8cb99b4fb07f40c0022e2461744e986711aae5f92aadf8a
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
iso=${1:-$main/Dance_eJay4.iso}
out=$main/.re/disc
[ -f "$iso" ] || { echo "no disc image at $iso" >&2; exit 1; }
if [ -d "$out" ]; then echo "already extracted: $out"; exit 0; fi
echo "$sum  $iso" | shasum -a 256 -c - >/dev/null || { echo "$iso: wrong checksum" >&2; exit 1; }
mkdir -p "$main/.re"
rm -rf "$out.partial"
# bsdtar cannot read this CD-Bridge image; 7z can
7z x -bd -y -o"$out.partial" "$iso" >/dev/null
mv "$out.partial" "$out"
echo "extracted to $out"
