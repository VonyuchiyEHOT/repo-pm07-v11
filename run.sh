#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
WORK="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$WORK/config.env"
mkdir -p "$WORK/out" "$WORK/backups" "$WORK/logs"
LOG="$WORK/logs/run.log"
STAMP="$(date +%Y%m%d_%H%M%S)"
log() { printf '%s [%s] %s\n' "$(date -Is)" "$1" "$2" >> "$LOG"; }
trap 'rc=$?; log ERROR "exit=$rc"; exit "$rc"' ERR
db_query() {
    "$CLIENT" --defaults-file="$AUTH" --batch --raw --skip-column-names --database="$DB" --execute="$1"
}
dump_db() {
    "$DUMP" --defaults-file="$AUTH" --single-transaction --no-tablespaces --set-gtid-purged=OFF --default-character-set=utf8mb4 --result-file="$1" "$DB"
}
run_task() {
db_query "START TRANSACTION; INSERT INTO orders_archive SELECT o.* FROM orders o
WHERE o.event_at < DATE_SUB('$AS_OF',INTERVAL 90 DAY) AND NOT EXISTS(SELECT 1
FROM orders_archive a WHERE a.id=o.id); DELETE FROM orders WHERE event_at <
DATE_SUB('$AS_OF',INTERVAL 90 DAY); COMMIT;"
    db_query "SELECT 'orders',COUNT(*) FROM orders UNION ALL SELECT
'orders_archive',COUNT(*) FROM orders_archive;" > "$WORK/out/archive-counts.txt"
    log INFO "orders archived"
}

log INFO "START db=$DB"
log INFO "rule: orders.event_at older than 90 days, AS_OF=$AS_OF"
# Дополнение (вариант 6 из списка): WARN, если число переносимых строк выше порога
db_query "SELECT COUNT(*) FROM orders WHERE event_at < DATE_SUB('$AS_OF',INTERVAL 90 DAY);" > "$WORK/out/to-archive.txt"
to_archive="$(<"$WORK/out/to-archive.txt")"
if [ "$to_archive" -gt "$ARCHIVE_WARN_LIMIT" ]; then
    log WARN "to_archive=$to_archive > limit=$ARCHIVE_WARN_LIMIT"
else
    log INFO "to_archive=$to_archive <= limit=$ARCHIVE_WARN_LIMIT"
fi
run_task
log INFO "END result=OK"
exit 0
