-- Контроль: в pm07_v11 и pm07_v11_restore ожидаются 4 / 10 / 100 по каждой таблице.
SELECT 'dishes' AS tbl, COUNT(*) AS row_count, SUM(id) AS id_sum, SUM(amount) AS amount_sum FROM `dishes`
UNION ALL
SELECT 'orders', COUNT(*), SUM(id), SUM(amount) FROM `orders`
UNION ALL
SELECT 'staff', COUNT(*), SUM(id), SUM(amount) FROM `staff`;

SELECT * FROM access_probe;
SELECT * FROM `dishes` WHERE id=1;
SELECT * FROM `orders` WHERE id=1;
SELECT * FROM `staff` WHERE id=1;
