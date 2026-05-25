#!/usr/bin/env bash
#
# sync-upstream.sh — fetch pinned upstream DefectDojo source into ./build/upstream/
#
# Reads pinned versions from UPSTREAM.md. Idempotent.
#
# Usage:
#   ./scripts/sync-upstream.sh            # fetch upstream
#   DRY_RUN=1 ./scripts/sync-upstream.sh  # show what would be fetched
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build/upstream"
DRY_RUN="${DRY_RUN:-0}"

# Components hardcoded for now — F2 will parse from UPSTREAM.md table.
declare -a COMPONENTS=(
  "django-DefectDojo|https://github.com/DefectDojo/django-DefectDojo|2.41.4"
)

mkdir -p "${BUILD_DIR}"

for entry in "${COMPONENTS[@]}"; do
  IFS='|' read -r name url tag <<< "${entry}"
  target="${BUILD_DIR}/${name}"
  if [[ "${DRY_RUN}" == "1" ]]; then
    echo "[DRY_RUN] would fetch ${name} (${tag}) → ${target}"
    continue
  fi
  if [[ -d "${target}/.git" ]]; then
    current_tag="$(git -C "${target}" describe --tags --exact-match 2>/dev/null || echo unknown)"
    if [[ "${current_tag}" == "${tag}" ]]; then
      echo "[skip] ${name}: already at ${tag}"
      continue
    fi
    echo "[bump] ${name}: ${current_tag} → ${tag}"
    rm -rf "${target}"
  fi
  echo "[fetch] ${name} ${tag} from ${url}"
  git clone --depth 1 --branch "${tag}" "${url}" "${target}"
done

echo "sync-upstream.sh: OK"
