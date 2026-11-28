#!/usr/bin/env bash
# Помощник для скриншотов: печатает по шагам всё, что нужно для рисунков 1-15.
# Запуск: bash ./evidence.sh <номер рисунка 1..15>. Скриншотьте экран терминала после каждого запуска.
# Нужны профили клиента (chmod 600, в репозиторий не входят): auth/root.cnf, auth/admin.cnf, auth/app.cnf, auth/ro.cnf
set -u
cd "$(dirname "${BASH_SOURCE[0]}")"
DB=pm07_v11; RDB=pm07_v11_restore
P="$PWD"; command -v cygpath >/dev/null && P="$(cygpath -m "$PWD")"
q() { local prof="$1"; shift; mysql --defaults-file="auth/$prof.cnf" --table -e "$*"; }
CHK="SELECT 'dishes' t,COUNT(*) n,SUM(id) id_sum,SUM(amount) amount_sum FROM dishes UNION ALL SELECT 'orders',COUNT(*),SUM(id),SUM(amount) FROM orders UNION ALL SELECT 'staff',COUNT(*),SUM(id),SUM(amount) FROM staff;"
case "${1:-}" in
1)  date -Is; q admin "SELECT VERSION(),CURRENT_USER(),DATABASE(); SHOW DATABASES LIKE 'pm07%'; USE $DB; SHOW TABLES; $CHK" ;;
2)  echo "Рисунок 2 делается в DBeaver (readonly): SELECT COUNT(*) FROM dishes; результат должен совпасть с рис. 1" ;;
3)  date -Is
    q admin "USE $DB; SELECT CURRENT_USER() AS role; CREATE TABLE check_admin (id int); SHOW TABLES LIKE 'check_admin'; DROP TABLE check_admin;"
    q app "USE $DB; SELECT CURRENT_USER() AS role; INSERT INTO access_probe(id,value) VALUES(9001,20); UPDATE access_probe SET value=30 WHERE id=9001; SELECT * FROM access_probe WHERE id=9001; DELETE FROM access_probe WHERE id=9001; SELECT * FROM access_probe;"
    q ro "USE $DB; SELECT CURRENT_USER() AS role; SELECT * FROM access_probe;" ;;
4)  q ro "USE $DB; SELECT CURRENT_USER() AS role;"
    q ro "USE $DB; INSERT INTO access_probe VALUES (2,20);"
    q ro "USE $DB; DELETE FROM access_probe WHERE id=1;" ;;
5)  q app "USE $DB; SELECT CURRENT_USER() AS role;"
    q app "USE $DB; CREATE TABLE forbidden_app(id int);"
    q app "CREATE USER 'forbidden_probe'@'%' IDENTIFIED BY 'Probe-Only-7Q9!23';" ;;
6)  mysqldump --defaults-file=auth/admin.cnf --single-transaction --no-tablespaces --set-gtid-purged=OFF --default-character-set=utf8mb4 --result-file=manual.sql $DB
    echo "dump exit=$?"; ls -l "$PWD/manual.sql"; sha256sum "$PWD/manual.sql" ;;
7)  q admin "USE $DB; $CHK SELECT * FROM dishes WHERE id=1; SELECT * FROM orders WHERE id=1; SELECT * FROM staff WHERE id=1;" | tee rows-before.txt ;;
8)  mysql --defaults-file=auth/admin.cnf --default-character-set=utf8mb4 -e "USE $RDB; SELECT DATABASE() AS target; SOURCE $P/manual.sql;" && echo "restore exit=$?"
    q admin "USE $RDB; SELECT DATABASE(); $CHK SELECT * FROM dishes WHERE id=1; SELECT * FROM orders WHERE id=1; SELECT * FROM staff WHERE id=1;" | tee rows-after.txt
    sha256sum "$PWD/manual.sql" ;;
9)  cat config.env; echo ----; sed -n '/^run_task()/,/^}/p' run.sh ;;
10) bash ./run.sh; echo "exit=$?"; tail -n 8 logs/run.log; cat out/archive-counts.txt
    echo "--- повторный запуск (идемпотентность)"; bash ./run.sh; echo "exit=$?"; cat out/archive-counts.txt
    q admin "USE $DB; SELECT id,name,event_at FROM orders_archive;" ;;
11) cp -f run.sh run-test.sh; cp -f config.env config-test.env
    sed -i 's#config.env#config-test.env#' run-test.sh; sed -i 's#^DB=.*#DB="pm07_missing_test"#' config-test.env
    bash ./run-test.sh; echo "exit=$?"; tail -n 8 logs/run.log ;;
12) crontab -l ;;
13) date -Is; crontab -l; grep CRON /var/log/syslog | tail -n 6; tail -n 8 logs/run.log; cat out/archive-counts.txt ;;
14) # состояние до дополнения: на тестовой базе restore, порог по умолчанию 100
    cp -f run.sh run-warn.sh; cp -f config.env config-warn.env
    sed -i 's#config.env#config-warn.env#' run-warn.sh; sed -i "s#^DB=.*#DB=\"$RDB\"#" config-warn.env
    q admin "USE $RDB; SELECT COUNT(*) AS to_archive FROM orders WHERE event_at < DATE_SUB('2026-11-04',INTERVAL 90 DAY);"
    grep -n 'ARCHIVE_WARN_LIMIT' config-warn.env run-warn.sh; grep to_archive logs/run.log | tail -n 2 ;;
15) sed -i 's#^ARCHIVE_WARN_LIMIT=.*#ARCHIVE_WARN_LIMIT="0"#' config-warn.env
    bash ./run-warn.sh; echo "exit=$?"; tail -n 8 logs/run.log ;;
*)  echo "usage: bash evidence.sh N   (N = номер рисунка 1..15)"; exit 1 ;;
esac
