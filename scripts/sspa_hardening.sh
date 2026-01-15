#!/usr/bin/env bash
set -Eeuo pipefail

CONF="/etc/sspa/sspa_hardening.conf"
[[ -f "$CONF" ]] || { echo "Hardening config not found"; exit 1; }
source "$CONF"

mkdir -p "$(dirname "$HARDEN_LOG")"
touch "$HARDEN_LOG"

log() {
  echo "$(date -Is) [SSPA-HARDEN] $1" | tee -a "$HARDEN_LOG" >/dev/null
}

log "Starting system hardening"

# =====================================
# 1️⃣ Fix dangerous permissions
# =====================================
log "Fixing dangerous permissions"

for perm in "${FIX_PERMS[@]}"; do
  files=$(find / -xdev -type f -perm "$perm" 2>/dev/null || true)
  for f in $files; do
    if (( DRY_RUN == 1 )); then
      log "DRY_RUN: would fix permission $perm on $f"
    else
      chmod go-w "$f"
      log "Fixed permission on $f (was $perm)"
    fi
  done
done

# =====================================
# 2️⃣ Harden SSH configuration
# =====================================
log "Hardening SSH configuration"

if [[ -f "$SSHD_CONFIG" ]]; then
  if grep -q "^Protocol 1" "$SSHD_CONFIG"; then
    if (( DRY_RUN == 1 )); then
      log "DRY_RUN: would disable SSH Protocol 1"
    else
      sed -i 's/^Protocol 1/#Protocol 1/' "$SSHD_CONFIG"
      log "Disabled SSH Protocol 1"
    fi
  fi

  if ! grep -q "^PermitRootLogin no" "$SSHD_CONFIG"; then
    if (( DRY_RUN == 1 )); then
      log "DRY_RUN: would set PermitRootLogin no"
    else
      echo "PermitRootLogin no" >> "$SSHD_CONFIG"
      log "Set PermitRootLogin no"
    fi
  fi
else
  log "SSHD config not found"
fi

# =====================================
# 3️⃣ Disable unnecessary services
# =====================================
log "Disabling unnecessary services"

if [[ -f "$SERVICES_TO_DISABLE_FILE" ]]; then
  while read -r svc; do
    [[ -z "$svc" || "$svc" =~ ^# ]] && continue
    if systemctl is-enabled --quiet "$svc"; then
      if (( DRY_RUN == 1 )); then
        log "DRY_RUN: would disable service $svc"
      else
        systemctl disable --now "$svc"
        log "Service disabled: $svc"
      fi
    fi
  done < "$SERVICES_TO_DISABLE_FILE"
fi

# =====================================
# 4️⃣ Configure firewall (iptables)
# =====================================
log "Configuring firewall"

if (( DRY_RUN == 1 )); then
  log "DRY_RUN: would flush iptables and apply rules"
else
  iptables -F
  iptables -P INPUT DROP
  iptables -P FORWARD DROP
  iptables -P OUTPUT ACCEPT

  iptables -A INPUT -i lo -j ACCEPT
  iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

  if [[ -f "$ALLOWED_PORTS_FILE" ]]; then
    while read -r port; do
      [[ -z "$port" || "$port" =~ ^# ]] && continue
      iptables -A INPUT -p tcp --dport "$port" -j ACCEPT
      log "Firewall rule added: allow TCP $port"
    done < "$ALLOWED_PORTS_FILE"
  fi

  log "Firewall rules applied"
fi

log "System hardening completed"
