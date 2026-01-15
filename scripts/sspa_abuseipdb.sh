#!/usr/bin/env bash
set -Eeuo pipefail

CONF="/etc/sspa/abuseipdb.conf"
[[ -f "$CONF" ]] || exit 1
source "$CONF"

IP="$1"
[[ -z "$IP" ]] && exit 1

response=$(curl -sG "$ABUSEIPDB_API_URL" \
  --data-urlencode "ipAddress=$IP" \
  --data-urlencode "maxAgeInDays=$ABUSEIPDB_MAX_AGE" \
  -H "Key: $ABUSEIPDB_API_KEY" \
  -H "Accept: application/json")

score=$(echo "$response" | jq -r '.data.abuseConfidenceScore // 0')
reports=$(echo "$response" | jq -r '.data.totalReports // 0')
country=$(echo "$response" | jq -r '.data.countryCode // "N/A"')

echo "$score;$reports;$country"
