-- Вариант 11, MySQL 8. Выполняется начальным администратором (root).
-- Замените ADMIN_PASSWORD, APP_PASSWORD, READ_PASSWORD своими учебными паролями.
SELECT VERSION(), CURRENT_USER(), DATABASE();

CREATE DATABASE pm07_v11 CHARACTER SET utf8mb4;
CREATE DATABASE pm07_v11_restore CHARACTER SET utf8mb4;

CREATE USER 'admin'@'%' IDENTIFIED BY 'ADMIN_PASSWORD';
CREATE USER 'app_user'@'%' IDENTIFIED BY 'APP_PASSWORD';
CREATE USER 'readonly'@'%' IDENTIFIED BY 'READ_PASSWORD';

GRANT ALL PRIVILEGES ON pm07_v11.* TO 'admin'@'%';
GRANT ALL PRIVILEGES ON pm07_v11_restore.* TO 'admin'@'%';
GRANT SELECT,INSERT,UPDATE,DELETE ON pm07_v11.* TO 'app_user'@'%';
GRANT SELECT ON pm07_v11.* TO 'readonly'@'%';

SHOW GRANTS FOR 'admin'@'%';
SHOW GRANTS FOR 'app_user'@'%';
SHOW GRANTS FOR 'readonly'@'%';
