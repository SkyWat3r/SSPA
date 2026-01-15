#!/usr/bin/env bash

DASH="/var/lib/sspa/dashboard.html"
LOG_DIR="/var/log/sspa"

mkdir -p /var/lib/sspa

date_now="$(date)"

# ===== Stats =====
intrusions=$(grep -c "Intrusion suspicion" "$LOG_DIR"/sspa_intrusion.log 2>/dev/null || echo 0)
blocks=$(grep -c "block IP\|blocked IP\|would block IP" "$LOG_DIR"/sspa_intrusion.log 2>/dev/null || echo 0)
services_down=$(grep -c "Service DOWN" "$LOG_DIR"/sspa_process.log 2>/dev/null || echo 0)
suspicious_proc=$(grep -c "Suspicious process" "$LOG_DIR"/sspa_process.log 2>/dev/null || echo 0)

# ===== Global status =====
if (( intrusions == 0 && services_down == 0 )); then
  STATUS="OK"
  COLOR="green"
elif (( intrusions < 5 && services_down < 2 )); then
  STATUS="WARNING"
  COLOR="orange"
else
  STATUS="CRITICAL"
  COLOR="red"
fi

# ===== HTML =====
{
echo "<!DOCTYPE html>"
echo "<html><head><title>SSPA Dashboard</title>"
echo "<style>"
echo "body{font-family:Arial;background:#111;color:#eee}"
echo ".card{border:1px solid #333;padding:15px;margin:15px;border-radius:10px}"
echo ".green{color:#4CAF50}.orange{color:#FFC107}.red{color:#F44336}"
echo "pre{background:#000;padding:10px;overflow:auto}"
echo "</style>"
echo "</head><body>"

echo "<h1>🛡️ SSPA Security Dashboard</h1>"
echo "<p>Last update: $date_now</p>"

echo "<div class='card'>"
echo "<h2>System Status</h2>"
echo "<p class='$COLOR'><b>$STATUS</b></p>"
echo "</div>"

echo "<div class='card'>"
echo "<h2>Summary</h2>"
echo "<ul>"
echo "<li>Intrusion alerts: $intrusions</li>"
echo "<li>Blocked IPs: $blocks</li>"
echo "<li>Services DOWN: $services_down</li>"
echo "<li>Suspicious processes: $suspicious_proc</li>"
echo "</ul>"
echo "</div>"

for log in "$LOG_DIR"/sspa_*.log; do
  echo "<div class='card'>"
  echo "<h2>$(basename "$log")</h2>"
  echo "<pre>"
  tail -n 20 "$log" 2>/dev/null
  echo "</pre>"
  echo "</div>"
done

echo "</body></html>"
} > "$DASH"
