# 学习日志

| 日期 | 内容 | 时长 | 收获一句话 |
| --- | --- | --- | --- |
| 2026-12-31 | 建仓库；判断力第一课辛普森悖论（12-29 拆解） | - | 平均数变好先问构成变没变 |
| 2026-12-31 | SQL 练习 01 陪练完成：SELECT / WHERE / GROUP BY / HAVING / ORDER BY / LIMIT，5 道题全部跑通验证 | 约 40 分钟 | WHERE 筛行、HAVING 筛组；分号只放在整句最后 |
| 2026-12-31 | SQL 练习 02 JOIN 陪练完成：普通 JOIN 与 LEFT JOIN 行数判断、LEFT JOIN + IS NULL 查未下单用户、COUNT(order_id) 与 COUNT(*) 区别、按城市汇总、HAVING 筛复购用户，5 道题全部实跑验证 | - | JOIN 前先想左表有没有匹配不上的行；数订单用 COUNT(order_id) 不用 COUNT(*) |
| 2027-01-02 | SQL 练习 03 子查询、CTE 与窗口函数陪练完成：高于平均金额订单 236/521、CTE 筛总消费超 1000 元用户 18 人、ROW_NUMBER 取每品类最贵订单、SUM OVER 按天累计 GMV、LAG 环比、验收每品类前三 12 行，全部实跑验证；练习环境由 DB Fiddle 换为 DBeaver + SQLite | - | 平均数被大单拉高，高于平均的不到一半；前三名是 rn <= 3，ORDER BY 不写 DESC 就是从小到大 |
