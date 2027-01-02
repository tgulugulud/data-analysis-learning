# SQL 练习怎么跑

练习环境：本地软件 DBeaver Community + SQLite 练习库。
一个文件里可以写多句查询：Ctrl+Enter 只跑光标所在的一句，Alt+X 跑整个脚本。

## 第 0 步：连接练习库

1. 打开 DBeaver Community。
2. 新建数据库连接，选 SQLite，浏览选择练习库文件 `practice.db`，不要点「创建」新建空库。
3. 连接成功后新建 SQL 编辑器，先跑验证句：

```sql
SELECT COUNT(*) AS orders_count
FROM orders;

SELECT COUNT(*) AS users_count
FROM users;
```

结果为 600 和 420，说明 orders、users 两张表都在。

没有练习库文件时，可以在 DBeaver 的 SQL 编辑器里整份运行
`sql/00-setup-orders.sql`，建好 orders（600 行）和 users（420 行）两张表。

## 第 1 步：做练习

打开对应的练习文件，每道题先自己写，写完用 Ctrl+Enter 跑当前句验证。
规矩：跑之前先口头说清这条查询的分母是谁、退款算不算。
说不清就先别跑，回去想口径。

校验值：

- 已支付 521 单、已退款 79 单
- 类目订单量：美妆 164、服饰 145、食品 120、家居 92

对不上时先查三件事：有没有漏 `status='已支付'`、分组字段对不对、
`HAVING` 和 `WHERE` 有没有用反。

## 第 2 步：验收

不看任何提示独立写出验收题，跑通且结果与校验值一致才算完成，
在 `sql/README.md` 打勾，并在 `learning-log.md` 记一行。

## 常见坑

- `WHERE` 筛的是行，`HAVING` 筛的是分组后的结果；聚合条件写进 `WHERE` 会报错或算错。
- `COUNT(*)` 数订单，`COUNT(DISTINCT user_id)` 数人数，面试最爱在这里挖坑。
- 金额求和记得 `ROUND(..., 2)`，浮点数直接输出会带一串小数尾巴。
- 多句脚本跑完会有多个结果标签页，看结果前先确认列名对不对，别看错旧结果。
