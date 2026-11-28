# ПМ.07, вариант 11 · Кафе

MySQL 8, Ubuntu Server 22.04. Исходная база `pm07_v11`, проверочная `pm07_v11_restore`.
Таблицы: `dishes`, `orders`, `staff` (+ `access_probe`, `orders_archive`).

Операция: архивация заказов старше 90 дней из `orders` в `orders_archive`.
Дополнение: предупреждение WARN, если число переносимых строк больше `ARCHIVE_WARN_LIMIT`.

## Файлы
- `input.sql` — исходные данные варианта.
- `setup-grants.sql` — база, учётные записи admin / app_user / readonly и права (пароли-заглушки).
- `checks.sql` — контрольные запросы (COUNT, SUM(id), SUM(amount), строка id=1).
- `run.sh` — скрипт операции.
- `config.env.example`, `auth/client.cnf.example` — примеры конфигурации без паролей.

## Запуск
```bash
mkdir -p ~/pm07 && cd ~/pm07
cp config.env.example config.env
mkdir -p auth && cp auth/client.cnf.example auth/client.cnf   # впишите свой пароль
chmod 600 auth/client.cnf
bash ./run.sh; echo "exit=$?"
tail -n 8 logs/run.log
cat out/archive-counts.txt
```
Ожидание для `AS_OF=2026-11-04`: код 0, `orders` = 3, `orders_archive` = 1; повторный запуск архивную строку не дублирует.

## Расписание (cron)
```
SHELL=/bin/bash
0 3 * * * /bin/bash "$HOME/pm07/run.sh" >> "$HOME/pm07/logs/cron.log" 2>&1
```
Журнал: `logs/run.log`. Пароли и `auth/client.cnf` в репозиторий не входят.
