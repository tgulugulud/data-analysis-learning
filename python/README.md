# Python 练习

目标：pandas 核心操作够用，代码让 AI 辅助写，自己负责提需求和验收。

## 进度（第 5–10 周）

- [ ] pandas 读取、筛选、分组聚合
- [ ] 数据清洗：缺失值、重复值、口径对齐
- [ ] matplotlib / plotly 画图
- [ ] BI 看板（FineBI 或 Tableau 二选一）

## 验收标准

换一个数据口径，知道该改哪、结果为什么变。

## 参考工具（不算学习进度）

- `ab_test_sample_size.py`：A/B 测试样本量计算器，只用标准库。
  例：基线转化率 3%、想检测相对 +10% 的变化，
  `python3 python/ab_test_sample_size.py --baseline 0.03 --relative-mde 0.10`
  结果是每组约 53,211 个样本。阶段三学 A/B 测试时用它验算，
  并理解为什么 MDE 减半、样本量约变四倍。
