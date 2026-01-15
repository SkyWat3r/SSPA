#!/usr/bin/env bash
set -Eeuo pipefail

CONF="/etc/sspa/sspa_backup.conf"
[[ -f "$CONF" ]] || { echo "Backup config not found"; exit 1; }
source "$CONF"

DATE="$(date +%Y%m%d_%H%M%S)"
ARCHIVE_NAME="sspa_logs_$DATE.tar.gz"
ENCRYPTED_NAME="$ARCHIVE_NAME.enc"

mkdir -p "$ARCHIVE_DIR" "$HASH_DIR"
LOG_FILE="/var/log/sspa/sspa_backup.log"
touch "$LOG_FILE"

log() {
  echo "$(date -Is) [SSPA-BACKUP] $1" | tee -a "$LOG_FILE" >/dev/null
}

log "Starting backup process"

# =====================================
# 1️⃣ Compression
# =====================================
TMP_ARCHIVE="/tmp/$ARCHIVE_NAME"

if (( DRY_RUN == 1 )); then
  log "DRY_RUN: would create archive $TMP_ARCHIVE"
else
  tar -czf "$TMP_ARCHIVE" "${LOG_PATHS[@]}" 2>/dev/null
  log "Archive created: $TMP_ARCHIVE"
fi

# =====================================
# 2️⃣ Encryption
# =====================================
if (( DRY_RUN == 1 )); then
  log "DRY_RUN: would encrypt archive"
else
  openssl enc -aes-256-cbc -pbkdf2 \
    -salt \
    -in "$TMP_ARCHIVE" \
    -out "$ARCHIVE_DIR/$ENCRYPTED_NAME" \
    -pass pass:"$ENCRYPTION_PASSWORD"

  rm -f "$TMP_ARCHIVE"
  log "Archive encrypted: $ENCRYPTED_NAME"
fi

# =====================================
# 3️⃣ Integrity check (SHA-256)
# =====================================
if (( DRY_RUN == 1 )); then
  log "DRY_RUN: would generate SHA-256 hash"
else
  sha256sum "$ARCHIVE_DIR/$ENCRYPTED_NAME" > "$HASH_DIR/$ENCRYPTED_NAME.sha256"
  log "SHA-256 hash generated"
fi

# =====================================
# 4️⃣ Rotation
# =====================================
if (( DRY_RUN == 1 )); then
  log "DRY_RUN: would rotate backups older than $RETENTION_DAYS days"
else
  find "$ARCHIVE_DIR" -type f -mtime +"$RETENTION_DAYS" -delete
  find "$HASH_DIR" -type f -mtime +"$RETENTION_DAYS" -delete
  log "Old backups rotated (>$RETENTION_DAYS days)"
fi

log "Backup process completed"
