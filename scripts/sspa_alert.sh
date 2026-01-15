#!/usr/bin/env bash
set -Eeuo pipefail

CONF="/etc/sspa/sspa_alert.conf"
source "$CONF"

LOG_ALERT="/var/log/sspa/sspa_alert.log"
touch "$LOG_ALERT"

log() {
  echo "$(date -Is) [SSPA-ALERT] $1" >> "$LOG_ALERT"
}

ALERT_CONTENT=""

for file in "${LOG_FILES[@]}"; do
  [[ -f "$file" ]] || continue
  for keyword in "${CRITICAL_KEYWORDS[@]}"; do
    matches=$(grep -i "$keyword" "$file" | tail -n 5 || true)
    [[ -n "$matches" ]] && ALERT_CONTENT+=$'\n'"[$file] $matches"
  done
done

if [[ -n "$ALERT_CONTENT" ]]; then
  echo "$ALERT_CONTENT" | $MAIL_CMD -s "SSPA ALERT - Incident détecté" "$ALERT_EMAIL"
  log "Critical alert sent by email"
fi
