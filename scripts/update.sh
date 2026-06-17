#!/usr/bin/env bash
set -euo pipefail

script_dir() {
  cd "$(dirname "${BASH_SOURCE[0]}")" && pwd
}

SCRIPT_DIR="$(script_dir)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCE_FILE="${PROJECT_ROOT}/source_dir"

if [ ! -d "$PROJECT_ROOT/.git" ] && [ -f "$SOURCE_FILE" ]; then
  PROJECT_ROOT="$(cat "$SOURCE_FILE")"
fi

if [ ! -d "$PROJECT_ROOT/.git" ]; then
  printf 'update.sh: this copy is not a git repository.\n' >&2
  printf 'Clone shelp from GitHub, install from that checkout, then run update again.\n' >&2
  exit 1
fi

if command -v git >/dev/null 2>&1; then
  git -C "$PROJECT_ROOT" pull --ff-only
else
  printf 'update.sh: git is required for updates.\n' >&2
  exit 1
fi

SHELP_OVERWRITE_CHEATSHEETS=1 "$PROJECT_ROOT/install.sh"
