#!/usr/bin/env bash
set -Eeuo pipefail

CONF="/etc/sspa/sspa_audit.conf"
[[ -f "$CONF" ]] || { echo "Audit config not found"; exit 1; }
source "$CONF"

mkdir -p "$(dirname "$AUDIT_LOG")" "$REPORT_DIR"
touch "$AUDIT_LOG"

DATE="$(date +%Y%m%d_%H%M%S)"
REPORT="$REPORT_DIR/audit_report_$DATE.txt"

log() {
  echo "$(date -Is) [SSPA-AUDIT] $1" | tee -a "$AUDIT_LOG" >/dev/null
}

section() {
  echo -e "\n==== $1 ====\n" >> "$REPORT"
}

log "Starting security audit"
echo "SSPA SECURITY AUDIT REPORT - $DATE" > "$REPORT"
echo "Host: $(hostname)" >> "$REPORT"

# =====================================
# 1️⃣ Dangerous permissions
# =====================================
section "Dangerous file permissions (777 / 666)"

for perm in "${PERMS_TO_CHECK[@]}"; do
  echo "Files with permission $perm:" >> "$REPORT"
  find / -xdev -type f -perm "$perm" 2>/dev/null >> "$REPORT" || true
done

# =====================================
# 2️⃣ SSH configuration audit
# =====================================
section "SSH configuration audit"

if [[ -f "$SSHD_CONFIG" ]]; then
  grep -Ei "Protocol|PermitRootLogin|PasswordAuthentication" "$SSHD_CONFIG" >> "$REPORT" || true

  if grep -Eq "^Protocol\s+1" "$SSHD_CONFIG"; then
    echo "WARNING: SSH Protocol 1 is enabled (weak)" >> "$REPORT"
  else
    echo "OK: SSH Protocol 1 not enabled" >> "$REPORT"
  fi
else
  echo "SSHD config not found" >> "$REPORT"
fi

# =====================================
# 3️⃣ Open ports audit
# =====================================
section "Open ports audit"

OPEN_PORTS=$(ss -tuln | awk 'NR>1 {print $5}' | awk -F: '{print $NF}' | sort -n | uniq)

echo "Open ports:" >> "$REPORT"
echo "$OPEN_PORTS" >> "$REPORT"

if [[ -f "$ALLOWED_PORTS_FILE" ]]; then
  echo -e "\nUnauthorized open ports:" >> "$REPORT"
  for port in $OPEN_PORTS; do
    if ! grep -Fxq "$port" "$ALLOWED_PORTS_FILE"; then
      echo "Port $port is NOT authorized" >> "$REPORT"
    fi
  done
else
  echo "Allowed ports file not found" >> "$REPORT"
fi

# =====================================
# 4️⃣ Privileged users audit
# =====================================
section "Privileged users (sudo / root)"

echo "Users with UID 0:" >> "$REPORT"
awk -F: '($3 == 0) {print $1}' /etc/passwd >> "$REPORT"

echo -e "\nUsers in sudo group:" >> "$REPORT"
getent group sudo | cut -d: -f4 | tr ',' '\n' >> "$REPORT"

log "Security audit completed"
log "Report generated: $REPORT"
