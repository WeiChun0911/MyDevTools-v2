#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() {
  echo "[mydevtools] $*"
}

fail() {
  echo "[mydevtools] Error: $*" >&2
  exit 1
}

install_symlink_force() {
  local source_file="$1"
  local target_file="$2"

  [[ -e "${source_file}" || -L "${source_file}" ]] || fail "source not found: ${source_file}"
  mkdir -p "$(dirname "${target_file}")"
  rm -rf "${target_file}"
  ln -s "${source_file}" "${target_file}"
  log "Linked ${target_file} -> ${source_file}"
}

verify_result() {
  local merge_tool diff_tool
  merge_tool="$(git config --global --get merge.tool || true)"
  diff_tool="$(git config --global --get diff.tool || true)"

  log "Installed symlinks:"
  ls -ld "${HOME}/.gitconfig" "${HOME}/.zshrc" "${HOME}/.myzsh" "${HOME}/.ssh/config"
  log "merge.tool = ${merge_tool:-<empty>}"
  log "diff.tool  = ${diff_tool:-<empty>}"
}

main() {
  install_symlink_force "${SCRIPT_DIR}/.gitconfig" "${HOME}/.gitconfig"
  install_symlink_force "${SCRIPT_DIR}/.zshrc" "${HOME}/.zshrc"
  install_symlink_force "${SCRIPT_DIR}/zsh" "${HOME}/.myzsh"
  install_symlink_force "${SCRIPT_DIR}/ssh/config" "${HOME}/.ssh/config"
  verify_result
}

main "$@"
