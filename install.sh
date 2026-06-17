#!/usr/bin/env bash
set -euo pipefail

APP_NAME="shelp"
PREFIX="${HOME}/.local"
BIN_DIR="${PREFIX}/bin"
INSTALL_DIR="${PREFIX}/share/${APP_NAME}"
CHEATSHEET_DIR="${INSTALL_DIR}/cheatsheets"
SCRIPT_INSTALL_DIR="${INSTALL_DIR}/scripts"
SOURCE_FILE="${INSTALL_DIR}/source_dir"
ZSHRC="${HOME}/.zshrc"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'
PATH_MARKER="# Added by shelp installer"
OVERWRITE_CHEATSHEETS="${SHELP_OVERWRITE_CHEATSHEETS:-0}"

script_dir() {
  cd "$(dirname "${BASH_SOURCE[0]}")" && pwd
}

fail() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

topic_command_name() {
  local topic="$1"

  case "$topic" in
    kubernetes) printf '%s\n' "sk8s" ;;
    *) printf 's%s\n' "$topic" ;;
  esac
}

write_wrapper() {
  local command_path="$1"
  local source_path="$2"

  cp "$source_path" "$command_path"
  chmod +x "$command_path"
}

create_generated_command() {
  local command_name="$1"
  local command_path="${BIN_DIR}/${command_name}"

  cat >"$command_path" <<'EOF'
#!/usr/bin/env bash
exec shelp --command "$(basename "$0")" "$@"
EOF
  chmod +x "$command_path"
}

add_path_to_zshrc() {
  local zshrc_dir
  zshrc_dir="$(dirname "$ZSHRC")"

  mkdir -p "$zshrc_dir"
  touch "$ZSHRC"

  if ! grep -Fqx "$PATH_LINE" "$ZSHRC"; then
    {
      printf '\n%s\n' "$PATH_MARKER"
      printf '%s\n' "$PATH_LINE"
    } >>"$ZSHRC"
    printf 'Added ~/.local/bin to PATH in %s\n' "$ZSHRC"
  fi
}

install_project() {
  local root cheatsheet topic command_name executable
  root="$(script_dir)"

  [ -d "$root/bin" ] || fail "missing bin directory"
  [ -d "$root/cheatsheets" ] || fail "missing cheatsheets directory"

  mkdir -p "$BIN_DIR" "$CHEATSHEET_DIR" "$SCRIPT_INSTALL_DIR"

  for cheatsheet in "$root"/cheatsheets/*.txt; do
    [ -f "$cheatsheet" ] || continue
    if [ "$OVERWRITE_CHEATSHEETS" = "1" ] || [ ! -f "$CHEATSHEET_DIR/$(basename "$cheatsheet")" ]; then
      cp "$cheatsheet" "$CHEATSHEET_DIR"/
    fi
  done

  cp "$root"/scripts/*.sh "$SCRIPT_INSTALL_DIR"/
  chmod +x "$SCRIPT_INSTALL_DIR"/*.sh
  printf '%s\n' "$root" >"$SOURCE_FILE"

  for executable in "$root"/bin/*; do
    [ -f "$executable" ] || continue
    write_wrapper "$BIN_DIR/$(basename "$executable")" "$executable"
  done

  for cheatsheet in "$CHEATSHEET_DIR"/*.txt; do
    [ -f "$cheatsheet" ] || continue
    topic="$(basename "$cheatsheet" .txt)"
    command_name="$(topic_command_name "$topic")"
    create_generated_command "$command_name"
  done

  add_path_to_zshrc

  export PATH="$BIN_DIR:$PATH"

  printf '\nInstalled %s successfully.\n' "$APP_NAME"
  printf 'Open a new terminal or run: source ~/.zshrc\n'
  printf 'Try: shelp\n'
}

install_project "$@"
