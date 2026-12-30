#!/usr/bin/env python3
"""把 data/ 下的模拟订单和用户数据载入内存 SQLite，运行一条 SQL 并打印结果。

用法（在仓库根目录执行）：
    python3 sql/run_query.py "SELECT category, COUNT(*) AS n FROM orders WHERE status='已支付' GROUP BY category ORDER BY n DESC;"

只用 Python 标准库，不需要安装任何东西。
练习规矩不变：先自己写，再运行验证；AI 写的查询也要先指出分母和口径再跑。
"""

import csv
import sqlite3
import sys
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parent.parent / "data"


def load_orders(conn: sqlite3.Connection) -> int:
    conn.execute(
        """
        CREATE TABLE orders (
            order_id   TEXT,
            user_id    TEXT,
            category   TEXT,
            channel    TEXT,
            amount     REAL,
            status     TEXT,
            order_date TEXT
        )
        """
    )
    with (DATA_DIR / "orders_sample.csv").open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    conn.executemany(
        "INSERT INTO orders VALUES (:order_id, :user_id, :category, :channel,"
        " :amount, :status, :order_date)",
        rows,
    )
    conn.execute(
        """
        CREATE TABLE users (
            user_id       TEXT,
            city          TEXT,
            age_group     TEXT,
            member_level  TEXT,
            register_date TEXT
        )
        """
    )
    with (DATA_DIR / "users_sample.csv").open(encoding="utf-8", newline="") as f:
        users = list(csv.DictReader(f))
    conn.executemany(
        "INSERT INTO users VALUES (:user_id, :city, :age_group,"
        " :member_level, :register_date)",
        users,
    )
    return len(rows)


def main() -> None:
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    conn = sqlite3.connect(":memory:")
    total = load_orders(conn)
    cursor = conn.execute(sys.argv[1])
    columns = [d[0] for d in cursor.description] if cursor.description else []
    results = cursor.fetchall()
    if columns:
        print(" | ".join(columns))
        print("-+-".join("-" * len(c) for c in columns))
    for row in results:
        print(" | ".join("" if v is None else str(v) for v in row))
    print(f"\n（orders 表共 {total} 行，本次查询返回 {len(results)} 行）")


if __name__ == "__main__":
    main()
