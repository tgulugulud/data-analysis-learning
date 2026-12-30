-- 练习表 orders：每行一笔订单
-- 字段：order_id, user_id, category（类目）, amount（金额）, status（已支付/已退款）, order_date

-- 练习 1：查所有已支付订单的类目和金额
-- TODO: 自己先写

-- 练习 2：查金额大于 200 的已支付订单
-- TODO

-- 练习 3：每个类目有多少单、总金额多少、平均每单多少钱（只算已支付）
-- 判断力点：AVG(amount) 的分母是订单数，不是人数
-- TODO

-- 练习 4：只看订单量超过 100 的类目（提示：筛分组结果用 HAVING，不是 WHERE）
-- TODO

-- 练习 5（验收题）：按类目统计订单量并排序取前十
-- TODO: 不看 AI 独立写出

-- 参考答案（做完再看）
-- 练习 5：
-- SELECT category, COUNT(*) AS order_count
-- FROM orders
-- GROUP BY category
-- ORDER BY order_count DESC
-- LIMIT 10;
