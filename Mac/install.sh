#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_FILE="${SCRIPT_DIR}/.gitconfig"
TARGET_FILE="${HOME}/.gitconfig"
BACKUP_DIR="${HOME}/.mydevtools-backup"

log() {
  echo "[mydevtools] $*"
}

fail() {
  echo "[mydevtools] Error: $*" >&2
  exit 1
}

validate_source() {
  [[ -f "${SOURCE_FILE}" ]] || fail "source file not found: ${SOURCE_FILE}"
}

backup_target_if_exists() {
  [[ -e "${TARGET_FILE}" || -L "${TARGET_FILE}" ]] || return 0

  mkdir -p "${BACKUP_DIR}"
  local timestamp backup_file
  timestamp="$(date +%Y%m%d-%H%M%S)"
  backup_file="${BACKUP_DIR}/.gitconfig.${timestamp}"

  log "Backing up ${TARGET_FILE} -> ${backup_file}"
  mv "${TARGET_FILE}" "${backup_file}"
}

install_symlink() {
  log "Creating symlink ${TARGET_FILE} -> ${SOURCE_FILE}"
  ln -s "${SOURCE_FILE}" "${TARGET_FILE}"
}

verify_result() {
  local merge_tool diff_tool
  merge_tool="$(git config --global --get merge.tool || true)"
  diff_tool="$(git config --global --get diff.tool || true)"

  log "Installed symlink:"
  ls -l "${TARGET_FILE}"
  log "merge.tool = ${merge_tool:-<empty>}"
  log "diff.tool  = ${diff_tool:-<empty>}"
}

main() {
  validate_source
  backup_target_if_exists
  install_symlink
  verify_result
}

main "$@"
