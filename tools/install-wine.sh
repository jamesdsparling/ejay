#!/bin/sh
# Download the Wine build chosen in docs/wine.md, verify it and unpack it to .wine-app/ in the main checkout.
# Works from a task worktree. Needs no root and changes nothing outside the project.
# Usage: tools/install-wine.sh; then run .wine-app/bin/wine
set -eu
base=https://github.com/Sikarugir-App
engine=WS12WineSikarugir10.0_8.tar.xz
engine_sum=2a6bcf2a3bf13cddf825599b6bc1e3659cbf71e1282c6d77141a92f6ac8d4c68
# only used for the libraries the engine lacks (FreeType, GnuTLS, ...)
template=Template-1.0.31.tar.xz
template_sum=39f8d3ee1bfbb6f106cddef7a6106159b49d4ac5427e7f138f1284e7091a81f5
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
out=$main/.wine-app
if [ -x "$out/bin/wine" ]; then echo "already installed: $out/bin/wine"; exit 0; fi
[ ! -e "$out" ] || { echo "$out exists but is not this build: move it away first" >&2; exit 1; }

partial=$main/.wine-app.partial
rm -rf "${partial:?}"
mkdir "$partial"
trap 'rm -rf "${partial:?}"' EXIT
fetch() { # URL SHA256
  curl -fsSL --retry 3 -o "$partial/archive" "$1"
  echo "$2  $partial/archive" | shasum -a 256 -c - >/dev/null || { echo "$1: wrong checksum" >&2; exit 1; }
}
fetch "$base/Engines/releases/download/v1.0/$engine" "$engine_sum"
tar -xJf "$partial/archive" -C "$partial"
fetch "$base/Template/releases/download/v1.0/$template" "$template_sum"
mkdir "$partial/template"
tar -xJf "$partial/archive" -C "$partial/template"
mv "$partial/template/Template-1.0.31.app/Contents/Frameworks" "$partial/Frameworks"
rm -rf "${partial:?}/template" "${partial:?}/archive"

# macOS drops DYLD_* when a system shell starts, so the wrappers set it right before Wine.
# winemenubuilder writes menu entries and file associations to ~/.local/share, so they always disable it.
mkdir "$partial/bin"
for p in wine wineserver; do
  cat > "$partial/bin/$p" <<EOF
#!/bin/sh
d=\$(cd "\$(dirname "\$0")/.." && pwd)
export DYLD_FALLBACK_LIBRARY_PATH="\$d/Frameworks:/usr/lib"
export WINEDLLOVERRIDES="\${WINEDLLOVERRIDES:+\$WINEDLLOVERRIDES;}winemenubuilder.exe=d"
exec "\$d/wswine.bundle/bin/$p" "\$@"
EOF
  chmod +x "$partial/bin/$p"
done
"$partial/bin/wine" --version
mv "$partial" "$out"
trap - EXIT
echo "installed: $out/bin/wine"
