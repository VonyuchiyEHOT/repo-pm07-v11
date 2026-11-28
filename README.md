# ПМ.07, вариант 11 · Кафе

MySQL 8. Базы: `pm07_v11` (рабочая) и `pm07_v11_restore` (для проверки копии).
Таблицы: `dishes`, `orders`, `staff`, а ещё `access_probe` и `orders_archive`.

Что делает скрипт: переносит заказы старше 90 дней из `orders` в `orders_archive`.
Моё дополнение: если строк для переноса больше `ARCHIVE_WARN_LIMIT`, в журнал пишется WARN.

## Файлы
- `input.sql` - данные варианта.
- `setup-grants.sql` - создаёт базы и пользователей admin, app_user, readonly (пароли надо подставить свои).
- `checks.sql` - запросы для проверки: количество строк, сумма id, сумма amount.
- `run.sh` - сам скрипт.
- `config.env.example` и `auth/client.cnf.example` - примеры настроек без паролей.
- `evidence.sh` - команды, из которых я брал результаты для рисунков.

## Как запустить
1. Выполнить `setup-grants.sql` под root, потом загрузить `input.sql` под admin в `pm07_v11`.
2. Скопировать `config.env.example` в `config.env`, а `auth/client.cnf.example` в `auth/client.cnf` и вписать пароль admin.
3. Запустить:
```
bash ./run.sh
echo $?
tail -n 8 logs/run.log
cat out/archive-counts.txt
```
Должно быть: код 0, `orders 3`, `orders_archive 1`. Если запустить второй раз, в архиве всё равно будет одна строка.

## Расписание
Я запускал по расписанию через Планировщик заданий Windows (задача `PM07_V11`, каждый день в 03:00).
На Linux то же самое делается через cron:
```
0 3 * * * /bin/bash "$HOME/pm07/run.sh" >> "$HOME/pm07/logs/cron.log" 2>&1
```
Журнал: `logs/run.log`. Пароли в репозиторий не входят.
