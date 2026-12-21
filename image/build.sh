#!/usr/bin/env bash
# Build the OAN Frappe image from the vendored Containerfile and smoke-test it as the runtime user.
# Usage: FRAPPE_BRANCH=v16.56.0 ./build.sh <apps.json> <tag> [<tag>...]
set -euo pipefail

: "${FRAPPE_BRANCH:?FRAPPE_BRANCH is required}"
FRAPPE_PATH="${FRAPPE_PATH:-https://github.com/frappe/frappe}"
APPS_JSON="${1:?apps.json path is required}"
shift
test "$#" -ge 1 || { echo "at least one image tag is required" >&2; exit 2; }

cd "$(dirname "$0")"

# The image runs as a non-root user and COPY keeps the source modes, so never build from 0600 files.
chmod -R u=rwX,go=rX .

tag_args=()
for tag in "$@"; do tag_args+=(--tag "${tag}"); done

DOCKER_BUILDKIT=1 docker buildx build \
  --build-arg FRAPPE_PATH="${FRAPPE_PATH}" \
  --build-arg FRAPPE_BRANCH="${FRAPPE_BRANCH}" \
  --secret id=apps_json,src="${APPS_JSON}" \
  "${tag_args[@]}" \
  --file Containerfile \
  --load .

# Anything the runtime user cannot read crashes the pod at startup, not at build time.
unreadable="$(docker run --rm --entrypoint sh "$1" -c \
  'find /usr/local/bin /usr/local/lib /templates /home/frappe/frappe-bench/apps -xdev ! -readable 2>/dev/null')"
if [ -n "${unreadable}" ]; then
  echo "image has files the runtime user cannot read:" >&2
  echo "${unreadable}" >&2
  exit 1
fi
