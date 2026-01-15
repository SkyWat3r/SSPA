#!/usr/bin/env bash
set -Eeuo pipefail

DATE=$(date +%Y%m%d)
REPORT="/var/lib/sspa/reports/daily_report_$DATE.txt"
mkdir -p /var/lib/sspa/reports

echo "SSPA DAILY REPORT - $DATE" > "$REPORT"
echo "Host: $(hostname)" >> "$REPORT"

for log in /var/log/sspa/*.log; do
  echo -e "\n===== $log =====" >> "$REPORT"
  tail -n 20 "$log" >> "$REPORT"
done
