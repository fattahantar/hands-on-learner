#!/usr/bin/env bash
# Download pinned third-party browser assets and verify their npm integrity hash.
# Requires: curl, tar, openssl. Nothing is loaded from a CDN at runtime.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENDOR="$HERE/vendor"
mkdir -p "$VENDOR"

for tool in curl tar openssl; do
  command -v "$tool" >/dev/null 2>&1 || { echo "Missing prerequisite: $tool" >&2; exit 1; }
done

# name | version | file inside the package | output name | sha512 integrity (from the npm registry)
ASSETS=(
  "mermaid|12.4.1|dist/mermaid.min.js|mermaid.min.js|sha512-8uCLCSeow+N6CrNzAB54lbNFipC1DOPXZeOTeSlfvJaNUohg0A9eebmJNxs4Ik/OyEDqmF2thvyCzkwkmNnTtg=="
  "marked|18.4.2|lib/marked.umd.js|marked.umd.js|sha512-EHujIgGWudiac7qfNcbxZNaxyQej0dGsZhcxGzbnO4HeqaAntrvOnVE5RGrDRMMLjnmooblSINei/xD05Ma0wQ=="
  "dompurify|3.5.1|dist/purify.min.js|purify.min.js|sha512-9fRTM0QJhaSDzR2y4Ym59AW3J3wvNIsQrFQmDilCsExEA/Daks2t5UXh75tE38PB7v8S2/3+JP1UT89Zo9YvEg=="
)

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

for entry in "${ASSETS[@]}"; do
  IFS='|' read -r name version inner out integrity <<<"$entry"
  if [ -s "$VENDOR/$out" ]; then
    echo "Already present: $out"
    continue
  fi
  tarball="$TMP/$name.tgz"
  echo "Downloading $name@$version ..."
  curl -fsSL --max-time 180 -o "$tarball" "https://registry.npmjs.org/$name/-/$name-$version.tgz"
  actual="sha512-$(openssl dgst -sha512 -binary "$tarball" | openssl base64 -A)"
  if [ "$actual" != "$integrity" ]; then
    echo "Integrity check FAILED for $name@$version" >&2
    exit 1
  fi
  tar -xzf "$tarball" -C "$TMP" "package/$inner"
  mv "$TMP/package/$inner" "$VENDOR/$out"
  rm -rf "$TMP/package"
  echo "Verified and installed $out"
done

echo "Done. Assets are in $VENDOR (MIT / Apache-2.0 licensed upstream projects)."
