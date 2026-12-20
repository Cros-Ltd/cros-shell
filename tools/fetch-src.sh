#!/usr/bin/env bash
# Downloads the pinned Chromium lite tarball, verifies its sha256, extracts it, and
# turns the tree into a git repo with a baseline commit (tag cros-baseline) so that
# `git apply --3way` works. Idempotent: if the baseline for the same pin is already
# ready, it does nothing. The target <dir> belongs to the script (it is recreated).
# Usage: fetch-src.sh <dir>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
VERSION_FILE="${REPO_ROOT}/pins/chromium.version"
SHA_FILE="${REPO_ROOT}/pins/chromium.tarball.sha256"
BASE_TAG="cros-baseline"

[ "$#" -eq 1 ] || { echo "usage: $0 <dir>" >&2; exit 2; }
dest="$1"
[ -n "$dest" ] && [ "$dest" != "/" ] || { echo "invalid dir" >&2; exit 2; }
[ -f "$VERSION_FILE" ] || { echo "missing ${VERSION_FILE}" >&2; exit 2; }
ver="$(tr -d '[:space:]' < "$VERSION_FILE")"
[ -n "$ver" ] || { echo "${VERSION_FILE} is empty" >&2; exit 2; }

tarball="chromium-${ver}-lite.tar.xz"
url="https://commondatastorage.googleapis.com/chromium-browser-official/${tarball}"
parent="$(dirname "$dest")"
[ -d "$parent" ] || mkdir -p "$parent"
tb="${parent}/${tarball}"

if [ -d "${dest}/.git" ] \
  && git -C "$dest" rev-parse --verify --quiet "$BASE_TAG" >/dev/null; then
  msg="$(git -C "$dest" log -1 --format=%s "$BASE_TAG")"
  case "$msg" in
    "cros baseline: chromium ${ver}")
      echo "baseline ${ver} ready in ${dest}; nothing to do."
      exit 0
      ;;
  esac
fi

need_dl=1
if [ -f "$tb" ] && [ -f "$SHA_FILE" ]; then
  if (cd "$parent" && sha256sum -c "$SHA_FILE" --status 2>/dev/null); then
    need_dl=0
  else
    echo "existing tarball has a mismatched sha; downloading again."
    rm -f "$tb"
  fi
fi
if [ "$need_dl" -eq 1 ]; then
  echo "downloading ${url} ..."
  curl -fSL --retry 3 -o "$tb" "$url"
fi

if [ -f "$SHA_FILE" ]; then
  (cd "$parent" && sha256sum -c "$SHA_FILE") || exit 1
else
  actual="$(sha256sum "$tb" | awk '{print $1}')"
  echo "${actual}  ${tarball}" > "$SHA_FILE"
  echo "sha256 recorded in ${SHA_FILE}; commit this file."
fi

tmp="$(mktemp -d "${parent}/.fetch-src.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
tar -xJf "$tb" -C "$tmp"
rm -rf "$dest"
if [ "$(ls -A "$tmp" | wc -l)" -eq 1 ] && [ -d "$tmp/$(ls -A "$tmp")" ]; then
  mv "$tmp/$(ls -A "$tmp")" "$dest"
else
  mkdir -p "$dest"
  find "$tmp" -mindepth 1 -maxdepth 1 -exec mv '{}' "$dest"/ \;
fi
rmdir "$tmp"
trap - EXIT

git init -q -b main "$dest"
git -C "$dest" add -A
git -C "$dest" -c user.name="cros-fetch" -c user.email="cros-fetch@local" \
  commit -qm "cros baseline: chromium ${ver}"
git -C "$dest" tag -f "$BASE_TAG" >/dev/null
echo "baseline ${ver} ready in ${dest}."
