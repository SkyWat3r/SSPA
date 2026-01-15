#!/usr/bin/env bash
set -Eeuo pipefail

CONF="/etc/sspa/sspa_process.conf"
[[ -f "$CONF" ]] || exit 1
source "$CONF"

mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE"

log() {
  echo "$(date -Is) [SSPA-PROCESS] $1" | tee -a "$LOG_FILE" >/dev/null
}

mapfile -t ALLOWED < <(sed 's/#.*//' "$ALLOWED_PROCESS_FILE" | sed '/^$/d')

is_allowed() {
  for a in "${ALLOWED[@]}"; do
    [[ "$1" == "$a" ]] && return 0
  done
  return 1
}

log "Start monitoring"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | tail -n +2 | while read -r pid cmd cpu mem; do
  cpu=${cpu%.*}
  mem=${mem%.*}

  if (( cpu >= CPU_THRESHOLD || mem >= MEM_THRESHOLD )); then
    log "High usage: PID=$pid CMD=$cmd CPU=${cpu}% MEM=${mem}%"
  fi

  if ! is_allowed "$cmd"; then
    log "Suspicious process: PID=$pid CMD=$cmd"
  fi
done

for svc in "${CRITICAL_SERVICES[@]}"; do
  if ! systemctl is-active --quiet "$svc"; then
    log "Service DOWN: $svc"
    if (( AUTO_RESTART == 1 )); then
      if (( DRY_RUN == 1 )); then
        log "DRY_RUN: would restart $svc"
      else
        systemctl restart "$svc" && log "Service restarted: $svc"
      fi
    fi
  else
    log "Service OK: $svc"
  fi
done

log "End monitoring"
