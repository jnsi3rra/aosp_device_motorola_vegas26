#!/bin/bash
# Install the vegas26 PixelOS 17 device trees and patches into a PixelOS `seventeen` checkout.
# Usage: scripts/apply-pixelos.sh <pixelos-tree-root> [<vendor-extra-repo>] [--debug]
# Run after `repo sync` with local_manifests/vegas26-pixelos17.xml. --debug also applies patches/debug
# (adbd honours ro.adb.secure; only for images you build for your own phone with WITH_ADB_INSECURE=true).
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
T=${1:?usage: apply-pixelos.sh <pixelos-tree-root> [<vendor-extra-repo>] [--debug]}
EXTRA=""; DEBUG=0
for a in "${@:2}"; do
  case "$a" in --debug) DEBUG=1 ;; *) EXTRA=$(cd "$a" && pwd) ;; esac
done
cd "$T"
[ -d vendor/lineage ] || { echo "not a PixelOS tree: $T" >&2; exit 1; }
GIT="git -c user.name=vegas26-pixelos -c user.email=vegas26-pixelos@invalid"

# 1. Device trees.
for d in vegas26 mt6835-common; do
  mkdir -p device/motorola/$d
  rsync -a --delete --exclude=.git "$HERE/device/motorola/$d/" device/motorola/$d/
done

# 2. Platform patches (directory name = repo path with / replaced by _).
apply_dir() {
  for p in "$1"/*/; do
    repo=$(basename "$p" | tr _ /)
    echo "== $repo"
    $GIT -C "$repo" am -q --3way "$p"*.patch
  done
}
apply_dir "$HERE/patches/platform"
[ $DEBUG = 1 ] && apply_dir "$HERE/patches/debug"

# 3. Vendor delta over jimmielin's vendor tree. aosp-compat/ is for the plain AOSP build only:
#    PixelOS has the same libraries in hardware/lineage/compat.
if [ -n "$EXTRA" ]; then
  V=vendor/motorola/mt6835-common-vegas26
  [ -d $V/proprietary ] || { echo "missing $V: sync the vendor repos from the local manifest" >&2; exit 1; }
  (cd "$EXTRA" && sha256sum -c --quiet files.sha256)
  rsync -a --exclude=.git --exclude=README.md --exclude=files.sha256 --exclude=removed-files.txt \
    --exclude=aosp-compat "$EXTRA/" $V/
  echo "Vendor delta applied."
else
  echo "No vendor delta given: extract the blobs from your stock dump (device/motorola/vegas26/extract-files.py)."
fi
