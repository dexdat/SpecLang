#!/usr/bin/env bash
#
# release-rehearse.sh — repo-owned release rehearsal (RELEASE-003).
#
# Rehearses the release path END TO END WITHOUT PUBLISHING:
#   1. reads the release identity (package name + version) from package.json
#   2. builds the release tree (npm run build)
#   3. packs the publish artifact (npm pack) into a scratch dir
#   4. prints the computed version and the artifact sha256
#   5. exits nonzero if any step fails
#
# Nothing is uploaded; no registry is contacted; no credential is needed.
# The optional --publish-dry-run arm additionally proves the publish WIRE with
# `npm publish --dry-run`, which does everything publish does except sending
# the tarball to the registry (still no credential, still no upload).
#
# Usage:
#   scripts/release-rehearse.sh                 # build + pack + version + sha256
#   scripts/release-rehearse.sh --publish-dry-run
#
# npm script equivalents: `npm run release:rehearse`,
# `npm run release:publish-dry-run`. See docs/RELEASING.md.
#
# Exit codes: 0 rehearsal OK; 1 any step failed.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PUBLISH_DRY_RUN=0
case "${1:-}" in
  "") ;;
  --publish-dry-run) PUBLISH_DRY_RUN=1 ;;
  *) echo "FAIL: unknown argument '${1}'; usage: $0 [--publish-dry-run]" >&2; exit 1 ;;
esac

for tool in npm node sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || { echo "FAIL: required tool '$tool' not on PATH" >&2; exit 1; }
done

# --- 1. Release identity: package.json is the single source of truth ----------
PKG_NAME="$(node -p "require('./package.json').name")"
VERSION="$(node -p "require('./package.json').version")"
if [ -z "$PKG_NAME" ] || [ -z "$VERSION" ]; then
  echo "FAIL: package.json name/version must both be non-empty (got name='$PKG_NAME' version='$VERSION')" >&2
  exit 1
fi
echo "release-rehearse: package=$PKG_NAME version=$VERSION"

# --- 2. Build exactly what a release would ship --------------------------------
npm run build

# --- 3. Pack the artifact (no publish; tarball lands in a scratch dir) ---------
PACK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/speclang-release-rehearse.XXXXXX")"
cleanup() { rm -rf "$PACK_DIR"; }
trap cleanup EXIT

PACK_OUTPUT="$(npm pack --pack-destination "$PACK_DIR")"
TARBALL_NAME="$(printf '%s\n' "$PACK_OUTPUT" | tail -n 1)"
TARBALL_PATH="$PACK_DIR/$TARBALL_NAME"
if [ -z "$TARBALL_NAME" ] || [ ! -f "$TARBALL_PATH" ]; then
  echo "FAIL: npm pack produced no tarball (output was: $PACK_OUTPUT)" >&2
  exit 1
fi

# --- 4. Report the rehearsed artifact ------------------------------------------
SHA256="$(sha256sum "$TARBALL_PATH" | awk '{print $1}')"
echo "RELEASE_REHEARSAL_OK package=$PKG_NAME version=$VERSION artifact=$TARBALL_NAME sha256=$SHA256"

# --- 5. Optional publish-wire rehearsal (dry-run; no upload, no credential) ----
if [ "$PUBLISH_DRY_RUN" = "1" ]; then
  # Runs prepublishOnly (npm run build) + the full publish pipeline locally.
  npm publish --dry-run
  echo "RELEASE_PUBLISH_DRY_RUN_OK package=$PKG_NAME version=$VERSION"
fi
