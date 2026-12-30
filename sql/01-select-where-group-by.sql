-- 练习 01：查询、筛选、分组聚合
-- 完成于 2026-12-31 凌晨，陪练完成（零基础起步，逐题敲代码并在 DB Fiddle 验证）
-- 练习表 orders：每行一笔订单
-- 字段：order_id, user_id, category（类目）, channel（渠道）, amount（金额）, status（已支付/已退款）, order_date
-- 数据：data/orders_sample.csv，共 600 单，已支付 521 单

-- 练习 1：查所有已支付订单的类目和金额（结果 521 行）
SELECT category, amount
FROM orders
WHERE status = '已支付';

-- 验算行数：COUNT(*) 返回符合条件的行数
SELECT COUNT(*) AS paid_orders FROM orders WHERE status = '已支付';

-- 练习 2：查金额大于 200 的已支付订单（结果 263 行）
-- 两个条件同时成立用 AND 连接
SELECT category, amount
FROM orders
WHERE status = '已支付' AND amount > 200;

-- 练习 3：每个类目有多少单、总金额多少、平均每单多少钱（只算已支付）
-- 判断力点：AVG(amount) 的分母是订单数，不是人数
-- 结果：家居平均每单最贵，约 320.45 元
SELECT category, COUNT(*) AS order_count, SUM(amount) AS total_amount, AVG(amount) AS avg_amount
FROM orders
WHERE status = '已支付'
GROUP BY category;

-- 练习 4：只看订单量超过 100 的类目
-- WHERE 在分组前筛行，HAVING 在分组后筛组
-- 结果：美妆、服饰、食品（家居 92 单被筛掉）
SELECT category, COUNT(*) AS order_count, SUM(amount) AS total_amount, AVG(amount) AS avg_amount
FROM orders
WHERE status = '已支付'
GROUP BY category
HAVING COUNT(*) > 100;

-- 练习 5（验收题）：按类目统计已支付订单量并排序取前十
-- 结果：美妆 164、服饰 145、食品 120、家居 92
SELECT category, COUNT(*) AS order_count
FROM orders
WHERE status = '已支付'
GROUP BY category
ORDER BY order_count DESC
LIMIT 10;

-- 本课踩过的坑
-- 1. WHERE / HAVING 不能单独成句，必须跟在 SELECT 后面。
-- 2. 一条查询只能有一个分号，放在整句最后面；分号提前，句子就断了。
-- 3. 文字条件用单引号，数字条件不加引号。
