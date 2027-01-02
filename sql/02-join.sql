-- 练习 02：多表连接（JOIN）
-- 完成于 2026-12-31 下午，陪练完成，5 道题全部实跑验证
-- 数据：orders 600 行、users 420 行，其中 100 个用户没下过单（模拟数据）
-- 关联键：orders.user_id = users.user_id

-- 第 1 题：行数判断
-- 普通 JOIN 只保留两边都匹配的行：600 笔订单全部能匹配到用户，结果 600 行。
SELECT COUNT(*) AS inner_join_rows
FROM orders
JOIN users ON orders.user_id = users.user_id;

-- LEFT JOIN 保留左表全部行：600 笔订单行 + 100 个未下单用户各一行，结果 700 行。
-- 判断句：JOIN 前先想清楚，左表有没有匹配不上的行，要不要保留。
SELECT COUNT(*) AS left_join_rows
FROM users
LEFT JOIN orders ON users.user_id = orders.user_id;

-- 第 2 题：查没下过单的用户（结果 100 人）
-- LEFT JOIN 后，未匹配用户的 orders 字段全是 NULL，用 IS NULL 筛出来。
SELECT users.user_id
FROM users
LEFT JOIN orders ON users.user_id = orders.user_id
WHERE orders.order_id IS NULL;

-- 第 3 题：每个用户的订单数（含 0 单用户，结果 420 行，第一行 6、最后一行 0）
-- 核心坑：COUNT(orders.order_id) 只数非空值，未下单用户算 0；
-- COUNT(*) 数的是行数，会把未下单用户错误地算成 1。
SELECT users.user_id, COUNT(orders.order_id) AS order_count
FROM users
LEFT JOIN orders ON users.user_id = orders.user_id
GROUP BY users.user_id
ORDER BY order_count DESC;

-- 第 4 题：按城市统计已支付订单量和总金额（上海最高，24,264.3 元）
-- 城市在 users 表、金额在 orders 表，必须 JOIN 后再分组。
SELECT users.city, COUNT(*) AS order_count, SUM(orders.amount) AS total_amount
FROM orders
JOIN users ON orders.user_id = users.user_id
WHERE orders.status = '已支付'
GROUP BY users.city
ORDER BY total_amount DESC;

-- 第 5 题（验收）：复购用户（订单数大于等于 2）
-- 结果第一行订单数 6，与预判一致，实跑验证通过。
SELECT users.user_id, COUNT(orders.order_id) AS order_count
FROM users
LEFT JOIN orders ON users.user_id = orders.user_id
GROUP BY users.user_id
HAVING COUNT(orders.order_id) >= 2
ORDER BY order_count DESC;

-- 本课踩过的坑
-- 1. 字段名多打一个 s：orders.users_id 是错的，正确是 orders.user_id。
-- 2. COUNT (*) 函数名和括号之间有空格，MySQL 报错；写成 COUNT(*)。
-- 3. SELECT 里漏写 AS total_amount，ORDER BY 就找不到这个别名。
-- 4. 在 DBeaver 里先确认连接的是练习库，再跑查询；表不在时整份运行 sql/00-setup-orders.sql 建表。
-- 5. 结果区不显示总行数时，用 SELECT COUNT(*) 单独验算行数。
