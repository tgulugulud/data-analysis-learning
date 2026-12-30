#!/usr/bin/env python3
"""仓库自检：数据校验值、面试题 SQL 可运行、样本量计算器量级。

本地运行：python3 scripts/check_repo.py
CI 每次 push 自动运行，任何一项对不上都会报错，避免文档和数据悄悄漂移。
"""

import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "sql"))
sys.path.insert(0, str(ROOT / "python"))

from run_query import load_orders  # noqa: E402
from ab_test_sample_size import sample_size_per_group  # noqa: E402


def main() -> None:
    conn = sqlite3.connect(":memory:")
    load_orders(conn)

    total, paid, refunded = conn.execute(
        "SELECT COUNT(*), SUM(status = '已支付'), SUM(status = '已退款') FROM orders"
    ).fetchone()
    assert (total, paid, refunded) == (600, 521, 79), (total, paid, refunded)

    users = conn.execute("SELECT COUNT(*) FROM users").fetchone()[0]
    assert users == 420, users

    matched = conn.execute(
        "SELECT COUNT(*) FROM orders o JOIN users u ON o.user_id = u.user_id"
    ).fetchone()[0]
    assert matched == 600, matched

    text = (ROOT / "interview" / "sql-interview-questions.md").read_text(encoding="utf-8")
    blocks = re.findall(r"```sql\n(.*?)```", text, re.S)
    assert len(blocks) == 12, len(blocks)
    for block in blocks:
        conn.execute(block).fetchall()

    n = sample_size_per_group(0.03, 0.003)
    assert 45_000 < n < 60_000, n

    print("check_repo 通过：orders 600 行（已支付 521），users 420 行，"
          "JOIN 全匹配，12 道面试题 SQL 全部可运行，样本量计算器量级正确。")


if __name__ == "__main__":
    main()
