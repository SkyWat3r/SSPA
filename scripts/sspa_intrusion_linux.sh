#!/usr/bin/env bash
set -Eeuo pipefail

# ===============================
# SSPA - INTRUSION DETECTION (LINUX)
# ===============================

CONF="${1:-/etc/sspa/sspa_linux.conf}"
[[ -f "$CONF" ]] || { echo "Config file not found"; exit 1; }
source "$CONF"

ABUSE_SCRIPT="/usr/local/bin/sspa_abuseipdb.sh"

LOG_FILE="/var/log/sspa/sspa_intrusion.log"
mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE"

log() {
  echo "$(date -Is) [SSPA-INTRUSION] $1" | tee -a "$LOG_FILE" >/dev/null
}

# ===============================
# Load whitelist
# ===============================
WHITELIST_FILE="${WHITELIST_FILE:-/etc/sspa/whitelist.txt}"
WHITELIST=()
[[ -f "$WHITELIST_FILE" ]] && mapfile -t WHITELIST < "$WHITELIST_FILE"

is_whitelisted() {
  local ip="$1"
  for w in "${WHITELIST[@]}"; do
    [[ "$ip" == "$w" ]] && return 0
  done
  return 1
}

# ===============================
# Detect failed SSH attempts (Kali → journalctl)
# ===============================
FAILED_LINES=$(journalctl -u ssh --since "-${WINDOW_MINUTES} minutes" --no-pager \
  | grep -E "Failed password|Invalid user" || true)

[[ -z "$FAILED_LINES" ]] && {
  log "No failed SSH authentication attempts detected"
  exit 0
}

# ===============================
# Extract IPs
# ===============================
IPS=$(echo "$FAILED_LINES" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c)

for entry in $IPS; do :; done

echo "$IPS" | while read -r count ip; do
  [[ -z "$ip" ]] && continue

  if (( count < FAILED_THRESHOLD )); then
    continue
  fi

  if is_whitelisted "$ip"; then
    log "Whitelisted IP $ip seen with $count failed attempts (ignored)"
    continue
  fi

  log "Intrusion suspicion: IP $ip with $count failed attempts"

  # ===============================
  # AbuseIPDB enrichment (BONUS)
  # ===============================
  if (( ABUSEIPDB_ENABLED == 1 )) && [[ -x "$ABUSE_SCRIPT" ]]; then
    abuse_data=$("$ABUSE_SCRIPT" "$ip" || true)
    abuse_score=$(echo "$abuse_data" | cut -d';' -f1)
    abuse_reports=$(echo "$abuse_data" | cut -d';' -f2)
    abuse_country=$(echo "$abuse_data" | cut -d';' -f3)

    log "AbuseIPDB: IP=$ip score=$abuse_score reports=$abuse_reports country=$abuse_country"

    if (( abuse_score >= ABUSEIPDB_SCORE_THRESHOLD )); then
      log "High reputation risk detected for IP $ip"
    fi
  fi

  # ===============================
  # Firewall blocking
  # ===============================
  if (( DRY_RUN == 1 )); then
    log "DRY_RUN: would block IP $ip (iptables)"
  else
    iptables -C INPUT -s "$ip" -j DROP 2>/dev/null || {
      iptables -A INPUT -s "$ip" -j DROP
      log "IP blocked via iptables: $ip"
    }
  fi
done
