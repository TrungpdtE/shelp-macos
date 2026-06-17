#!/usr/bin/env bash
set -euo pipefail

APP_NAME="shelp"
PREFIX="${HOME}/.local"
BIN_DIR="${PREFIX}/bin"
INSTALL_DIR="${PREFIX}/share/${APP_NAME}"
ZSHRC="${HOME}/.zshrc"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'
PATH_MARKER="# Added by shelp installer"

remove_installed_commands() {
  local cheatsheet_dir command topic command_path
  cheatsheet_dir="${INSTALL_DIR}/cheatsheets"

  rm -f "${BIN_DIR}/shelp" "${BIN_DIR}/supdate" "${BIN_DIR}/shelp-config"

  if [ -d "$cheatsheet_dir" ]; then
    for command_path in "$cheatsheet_dir"/*.txt; do
      [ -f "$command_path" ] || continue
      topic="$(basename "$command_path" .txt)"
      case "$topic" in
        kubernetes) command="sk8s" ;;
        *) command="s${topic}" ;;
      esac
      rm -f "${BIN_DIR}/${command}"
    done
  fi

  rm -f "${BIN_DIR}/sterminal" \
    "${BIN_DIR}/smacos" \
    "${BIN_DIR}/sgit" \
    "${BIN_DIR}/sgithub" \
    "${BIN_DIR}/sdocker" \
    "${BIN_DIR}/spython" \
    "${BIN_DIR}/sjava" \
    "${BIN_DIR}/snode" \
    "${BIN_DIR}/spostgres" \
    "${BIN_DIR}/snetwork" \
    "${BIN_DIR}/sssh" \
    "${BIN_DIR}/sprocess" \
    "${BIN_DIR}/sdisk" \
    "${BIN_DIR}/sbrew"
}

remove_path_line() {
  local tmp

  [ -f "$ZSHRC" ] || return 0

  tmp="$(mktemp)"
  awk -v marker="$PATH_MARKER" -v path_line="$PATH_LINE" '
    $0 == marker {
      pending_marker = $0
      next
    }
    $0 == path_line {
      if (pending_marker != "") {
        pending_marker = ""
        next
      }
      print
      next
    }
    pending_marker != "" {
      print pending_marker
      pending_marker = ""
    }
    { print }
    END {
      if (pending_marker != "") {
        print pending_marker
      }
    }
  ' "$ZSHRC" >"$tmp"
  mv "$tmp" "$ZSHRC"
}

remove_installed_commands
rm -rf "$INSTALL_DIR"
remove_path_line

printf 'Uninstalled %s.\n' "$APP_NAME"
