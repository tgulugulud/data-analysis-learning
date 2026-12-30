# SQL 练习怎么跑（第一次，约 25 分钟）

不用装数据库。仓库根目录下有一份模拟数据 `data/orders_sample.csv`
和一个运行脚本 `sql/run_query.py`（只用 Python 标准库）。

## 第 0 步：确认环境（2 分钟）

在仓库根目录执行，先验证数据载入正常：

```bash
python3 sql/run_query.py "SELECT COUNT(*) AS total FROM orders;"
```

看到 `total` 为 600 就对了。

## 第 1 步：做练习 01 的 5 道题（15 分钟）

打开 `01-select-where-group-by.sql`，每道题先自己写，
写完一条就用脚本跑一条验证，例如练习 3：

```bash
python3 sql/run_query.py "SELECT category, COUNT(*) AS n, ROUND(SUM(amount),2) AS gmv FROM orders WHERE status='已支付' GROUP BY category;"
```

规矩：跑之前先口头说清这条查询的分母是谁、退款算不算。
说不清就先别跑，回去想口径。

## 第 2 步：对校验值（5 分钟）

你的结果应该和 `data/README.md` 的校验值对上：

- 已支付 521 单、已退款 79 单
- 类目订单量：美妆 164、服饰 145、食品 120、家居 92
- 练习 4（订单量超过 100 的类目）应返回美妆、服饰、食品三行，家居不返回

对不上时先查三件事：有没有漏 `status='已支付'`、分组字段对不对、
`HAVING` 和 `WHERE` 有没有用反。

## 第 3 步：验收（3 分钟）

不看任何提示，独立写出练习 5（按类目统计已支付订单量，降序取前十），
跑通且结果与校验值一致，练习 01 才算完成，在 `sql/README.md` 打勾，
并在 `learning-log.md` 记一行。

## 常见坑

- `WHERE` 筛的是行，`HAVING` 筛的是分组后的结果；聚合条件写进 `WHERE` 会报错或算错。
- `COUNT(*)` 数订单，`COUNT(DISTINCT user_id)` 数人数，面试最爱在这里挖坑。
- 金额求和记得 `ROUND(..., 2)`，浮点数直接输出会带一串小数尾巴。
