-- 练习 03：子查询、CTE 与窗口函数
-- 完成于 2027-01-02 晚，陪练完成，全部实跑验证
-- 环境：DBeaver Community + SQLite 练习库 practice.db（orders 600 行、users 420 行，模拟数据）
-- 说明：本课 SQL 与 MySQL 基本通用；后续项目阶段会在 MySQL 中再跑一遍

-- 第 1 题（子查询）：已支付订单中，金额高于已支付平均金额的有多少单？
-- 先猜：超过一半。实跑：已支付 521 单，高于平均的 236 单，约占 45.3%。
-- 判断：平均金额约 237.94 元，最高 587.45 元、最低 29.63 元。
-- 订单金额右偏，少数大单把平均数拉高，所以高于平均数的不到一半；
-- 平均数不是中位数，客单价会被大单拉高，不代表典型订单。
SELECT COUNT(*) AS above_avg_orders
FROM orders
WHERE status = '已支付'
  AND amount > (
    SELECT AVG(amount)
    FROM orders
    WHERE status = '已支付'
  );

-- 验算平均、最高、最低金额
SELECT AVG(amount) AS avg_amount,
       MAX(amount) AS max_amount,
       MIN(amount) AS min_amount
FROM orders
WHERE status = '已支付';

-- 第 2 题（CTE 重写）：同一道题，用 WITH 给中间结果起名
-- 结果仍为 236。CTE 和子查询逻辑相同，但多步骤时更易读，工作中更常用。
WITH avg_paid AS (
  SELECT AVG(amount) AS avg_amount
  FROM orders
  WHERE status = '已支付'
)
SELECT COUNT(*) AS above_avg_orders
FROM orders, avg_paid
WHERE orders.status = '已支付'
  AND orders.amount > avg_paid.avg_amount;

-- 第 3 题（CTE 实战）：已支付总消费超过 1000 元的用户，按总消费从高到低排
-- 结果 18 人，第一名 U0044，共 4 单，总消费 1770.20 元。
-- 思路分两步：先按用户汇总，再从汇总结果里筛选。
WITH user_spending AS (
  SELECT user_id,
         SUM(amount) AS total_spent,
         COUNT(*) AS order_count
  FROM orders
  WHERE status = '已支付'
  GROUP BY user_id
)
SELECT user_id, total_spent, order_count
FROM user_spending
WHERE total_spent > 1000
ORDER BY total_spent DESC;

-- 第 4 题（窗口函数 ROW_NUMBER）：每个品类最贵的一笔已支付订单
-- PARTITION BY category 表示按品类分组编号，每组从 1 重新数；
-- OVER 里的 ORDER BY amount DESC 表示组内按金额从大到小排。
-- 结果 4 行：家居 587.45、服饰 497.64、美妆 397.91、食品 197.29。
WITH ranked AS (
  SELECT order_id, category, amount,
         ROW_NUMBER() OVER (
           PARTITION BY category
           ORDER BY amount DESC
         ) AS rn
  FROM orders
  WHERE status = '已支付'
)
SELECT order_id, category, amount
FROM ranked
WHERE rn = 1
ORDER BY amount DESC;

-- 第 5 题（窗口函数 SUM OVER）：按天算已支付 GMV 和累计 GMV
-- 普通 SUM 把所有行加成一个数；SUM(...) OVER (ORDER BY ...) 站在每一行，
-- 回头把从头到这一行的都加起来。数据只有 2026 年 12 月一个月，所以按天累计；
-- 按月累计同理，把分组换成月份即可。
-- 结果 30 行（12月1日至30日），最后一行累计 GMV 为 123969.01 元。
WITH daily AS (
  SELECT order_date,
         SUM(amount) AS daily_gmv
  FROM orders
  WHERE status = '已支付'
  GROUP BY order_date
)
SELECT order_date,
       daily_gmv,
       SUM(daily_gmv) OVER (ORDER BY order_date) AS cumulative_gmv
FROM daily
ORDER BY order_date;

-- 第 6 题（窗口函数 LAG）：每天 GMV 与前一天相比的涨跌幅（环比）
-- LAG 取上一行的值。第一天没有前一天，prev_day_gmv 和 growth_pct 都是 NULL。
-- 最后一行 12月30日比 29 日跌 50.89%。
WITH daily AS (
  SELECT order_date,
         SUM(amount) AS daily_gmv
  FROM orders
  WHERE status = '已支付'
  GROUP BY order_date
)
SELECT order_date,
       daily_gmv,
       LAG(daily_gmv) OVER (ORDER BY order_date) AS prev_day_gmv,
       ROUND(
         (daily_gmv - LAG(daily_gmv) OVER (ORDER BY order_date))
         / LAG(daily_gmv) OVER (ORDER BY order_date) * 100,
         2
       ) AS growth_pct
FROM daily
ORDER BY order_date;

-- 排名并列的区别（面试常问）
-- ROW_NUMBER()：并列也硬分先后，1、2、3 不重复。
-- RANK()：并列同名次，下一名跳号，如 1、1、3。
-- DENSE_RANK()：并列同名次，下一名不跳号，如 1、1、2。

-- 第 7 题（验收）：每个品类金额前三的已支付订单
-- 在第 4 题基础上自己改：筛选改成 rn <= 3（小于等于，不是大于等于），
-- 排序改成 ORDER BY category, rn（先按品类归堆，组内按名次 1、2、3）。
-- ORDER BY 默认从小到大，想从大到小才加 DESC，所以 rn 后面不加 DESC。
-- 结果 12 行，4 个品类各 3 行，实跑验证通过。
WITH ranked AS (
  SELECT order_id, category, amount,
         ROW_NUMBER() OVER (
           PARTITION BY category
           ORDER BY amount DESC
         ) AS rn
  FROM orders
  WHERE status = '已支付'
)
SELECT order_id, category, amount
FROM ranked
WHERE rn <= 3
ORDER BY category, rn;

-- 本课踩过的坑
-- 1. 猜「高于平均金额的订单超过一半」猜错了：平均数被大单拉高，高于平均的只有约 45.3%。
-- 2. DB Fiddle 的 Query 区一次只能跑一句，多句一起跑会报语法错误；现实工作中用
--    DBeaver 这类软件，一个文件写多句，Ctrl+Enter 跑当前句、Alt+X 跑整个脚本。
-- 3. 累计题把最后一天的当日 GMV（2412.42）误看成累计值；累计列最后一行应为总 GMV。
-- 4. 前三名筛选一开始想写 rn >= 3，正确是 rn <= 3；名次越小越靠前。
-- 5. 多句脚本跑完会有多个结果标签页，看结果前先确认列名对不对，别看错旧结果。
