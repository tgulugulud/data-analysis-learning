# SQL 面试题（基于本仓库模拟数据）

用法：先自己手写并运行验证，再展开参考答案对比。
面试时先说口径（退款算不算、分母是谁），再写 SQL，这是加分项。

表结构：orders（order_id, user_id, category, channel, amount, status, order_date），
users（user_id, city, age_group, member_level, register_date）。

## 基础与聚合

### 1. 每个渠道的已支付订单量和 GMV，按 GMV 从高到低排

<details><summary>参考答案</summary>

```sql
SELECT channel, COUNT(*) AS paid_orders, ROUND(SUM(amount), 2) AS gmv
FROM orders
WHERE status = '已支付'
GROUP BY channel
ORDER BY gmv DESC;
```

</details>

### 2. 哪个类目的退款率最高？（订单口径）

<details><summary>参考答案</summary>

```sql
SELECT category,
       COUNT(*) AS total_orders,
       SUM(status = '已退款') AS refund_orders,
       ROUND(SUM(status = '已退款') * 1.0 / COUNT(*), 4) AS refund_rate
FROM orders
GROUP BY category
ORDER BY refund_rate DESC;
```

注意：分母是全部订单，不是已支付订单。口径说反，结论就反。

</details>

### 3. 每日已支付 GMV 趋势

<details><summary>参考答案</summary>

```sql
SELECT order_date, COUNT(*) AS paid_orders, ROUND(SUM(amount), 2) AS gmv
FROM orders
WHERE status = '已支付'
GROUP BY order_date
ORDER BY order_date;
```

</details>

### 4. 客单价和人均消费分别是多少？为什么不一样？

<details><summary>参考答案</summary>

```sql
SELECT ROUND(SUM(amount) / COUNT(*), 2) AS avg_per_order,
       ROUND(SUM(amount) / COUNT(DISTINCT user_id), 2) AS avg_per_user
FROM orders
WHERE status = '已支付';
```

客单价分母是订单数，人均消费分母是去重人数；有复购时两者必然不同。

</details>

### 5. 有多少用户复购过（已支付订单数大于等于 2）？

<details><summary>参考答案</summary>

```sql
SELECT COUNT(*) AS repeat_users
FROM (
    SELECT user_id
    FROM orders
    WHERE status = '已支付'
    GROUP BY user_id
    HAVING COUNT(*) >= 2
) AS t;
```

</details>

### 6. 消费金额最高的 10 个用户

<details><summary>参考答案</summary>

```sql
SELECT user_id, COUNT(*) AS paid_orders, ROUND(SUM(amount), 2) AS total_amount
FROM orders
WHERE status = '已支付'
GROUP BY user_id
ORDER BY total_amount DESC
LIMIT 10;
```

</details>

## 多表连接

### 7. 已支付订单量最高的 5 个城市

<details><summary>参考答案</summary>

```sql
SELECT u.city, COUNT(*) AS paid_orders, ROUND(SUM(o.amount), 2) AS gmv
FROM orders o
JOIN users u ON o.user_id = u.user_id
WHERE o.status = '已支付'
GROUP BY u.city
ORDER BY paid_orders DESC
LIMIT 5;
```

</details>

### 8. 各会员等级的人均消费

<details><summary>参考答案</summary>

```sql
SELECT u.member_level,
       COUNT(DISTINCT o.user_id) AS buyers,
       ROUND(SUM(o.amount) / COUNT(DISTINCT o.user_id), 2) AS avg_per_user
FROM orders o
JOIN users u ON o.user_id = u.user_id
WHERE o.status = '已支付'
GROUP BY u.member_level
ORDER BY avg_per_user DESC;
```

注意 JOIN 后数人数必须去重，否则买得多的人会被重复计数。

</details>

### 9. 2026 年 12 月新注册用户贡献了多少已支付 GMV？

<details><summary>参考答案</summary>

```sql
SELECT COUNT(DISTINCT o.user_id) AS new_buyers,
       COUNT(*) AS paid_orders,
       ROUND(SUM(o.amount), 2) AS gmv
FROM orders o
JOIN users u ON o.user_id = u.user_id
WHERE o.status = '已支付'
  AND u.register_date >= '2026-12-01';
```

面试追问点：“新用户”的回溯期定义不同，结果完全不同，先确认口径。

</details>

## 业务判断型

### 10. 每个类目的 GMV 占比

<details><summary>参考答案</summary>

```sql
SELECT category,
       ROUND(SUM(amount), 2) AS gmv,
       ROUND(SUM(amount) * 1.0 / (SELECT SUM(amount) FROM orders WHERE status = '已支付'), 4) AS gmv_share
FROM orders
WHERE status = '已支付'
GROUP BY category
ORDER BY gmv DESC;
```

</details>

### 11. 哪个渠道的订单质量最好？先说你用什么指标判断，再写 SQL

<details><summary>参考思路</summary>

不能只看 GMV。至少同时看订单量、客单价、退款率：
量大但退款率高，可能是投流买来的低质量订单。

```sql
SELECT channel,
       COUNT(*) AS total_orders,
       SUM(status = '已支付') AS paid_orders,
       ROUND(SUM(status = '已退款') * 1.0 / COUNT(*), 4) AS refund_rate,
       ROUND(SUM(CASE WHEN status = '已支付' THEN amount ELSE 0 END), 2) AS gmv
FROM orders
GROUP BY channel
ORDER BY gmv DESC;
```

</details>

### 12. 找出只买过一次、且金额超过 300 元的用户（高价值流失风险）

<details><summary>参考答案</summary>

```sql
SELECT user_id, COUNT(*) AS paid_orders, ROUND(SUM(amount), 2) AS total_amount
FROM orders
WHERE status = '已支付'
GROUP BY user_id
HAVING COUNT(*) = 1 AND SUM(amount) > 300
ORDER BY total_amount DESC;
```

</details>

## 验收标准

- 12 题全部不看答案手写跑通，行数和口径能自圆其说
- 每题能用一句话说清分母是谁、退款算不算
- 第 11 题能先讲判断指标，再写 SQL（面试最看重这一点）
