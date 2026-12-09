#!/usr/bin/env bash
# common.sh - colors, logging, config loading
NEXUS_ROOT="${NEXUS_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
C_RESET=$'\033[0m'; C_CYAN=$'\033[96m'; C_MAG=$'\033[95m'; C_GRN=$'\033[92m'; C_RED=$'\033[91m'; C_YEL=$'\033[93m'
LOG_FILE="$NEXUS_ROOT/logs/nexus.log"
log() { mkdir -p "$NEXUS_ROOT/logs"; printf '%s [%s] %s\n' "$(date '+%F %T')" "$1" "$2" >> "$LOG_FILE"; }
info() { printf '%s[INFO]%s %s\n' "$C_CYAN" "$C_RESET" "$1"; log INFO "$1"; }
ok()   { printf '%s[ OK ]%s %s\n' "$C_GRN" "$C_RESET" "$1"; log OK "$1"; }
warn() { printf '%s[WARN]%s %s\n' "$C_YEL" "$C_RESET" "$1" >&2; log WARN "$1"; }
die()  { printf '%s[FAIL]%s %s\n' "$C_RED" "$C_RESET" "$1" >&2; log ERROR "$1"; exit 1; }
load_config() {
  local f="${1:-$NEXUS_ROOT/config/nexus.conf}"
  [[ -f $f ]] || die "Config not found: $f"
  while IFS='=' read -r k v; do
    [[ $k =~ ^[A-Z_]+$ && $v =~ ^[0-9]+$ ]] && printf -v "$k" '%s' "$v"
  done < <(grep -v '^[[:space:]]*#' "$f")
}
