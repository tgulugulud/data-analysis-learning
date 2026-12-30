#!/usr/bin/env python3
"""A/B 测试样本量计算器（两组转化率比较，正态近似）。

用法示例：
    python3 ab_test_sample_size.py --baseline 0.03 --relative-mde 0.10
    python3 ab_test_sample_size.py --baseline 0.03 --absolute-mde 0.003 --power 0.8
    python3 ab_test_sample_size.py --self-test

口径说明：
- baseline 是对照组转化率（小数，如 3% 写 0.03），分母必须先说清：
  是曝光人数、点击人数还是进直播间人数，不同分母算出的样本量完全不同。
- MDE 是"小到什么程度的变化就不值得上线了"，不是你希望看到的涨幅。
  MDE 定得越小，需要的样本量越大（近似按 1/MDE^2 增长）。
- 结果是每组需要的样本量，总样本量是它的两倍（两组等分时）。
- 这是正态近似，适合规划阶段估量级；转化率极低或样本很小时要用精确方法复核。
"""

import argparse
import math
from statistics import NormalDist


def sample_size_per_group(baseline: float, absolute_mde: float,
                          alpha: float = 0.05, power: float = 0.8) -> int:
    """返回每组所需样本量（向上取整）。"""
    if not 0 < baseline < 1:
        raise ValueError("baseline 必须是 0 到 1 之间的小数，如 3% 写 0.03")
    if absolute_mde <= 0:
        raise ValueError("MDE 必须大于 0")
    p1 = baseline
    p2 = baseline + absolute_mde
    if p2 >= 1:
        raise ValueError("baseline + MDE 不能达到或超过 1")
    if not 0 < alpha < 1 or not 0 < power < 1:
        raise ValueError("alpha 和 power 必须是 0 到 1 之间的小数")

    z_alpha = NormalDist().inv_cdf(1 - alpha / 2)  # 双侧检验
    z_power = NormalDist().inv_cdf(power)
    p_bar = (p1 + p2) / 2
    numerator = (
        z_alpha * math.sqrt(2 * p_bar * (1 - p_bar))
        + z_power * math.sqrt(p1 * (1 - p1) + p2 * (1 - p2))
    ) ** 2
    return math.ceil(numerator / absolute_mde ** 2)


def self_test() -> None:
    # 已知量级校验：基线 3%、相对提升 10%（绝对 +0.3 个百分点），
    # alpha=0.05、power=0.8 时，每组约需 5 万量级样本。
    n = sample_size_per_group(0.03, 0.003)
    assert 45_000 < n < 60_000, n
    # MDE 减半，样本量约变 4 倍（近似关系，允许偏差）。
    n_half = sample_size_per_group(0.03, 0.0015)
    assert 3.5 < n_half / n < 4.5, (n, n_half)
    # 基线越高（方差越大），同样绝对 MDE 需要的样本越多。
    assert sample_size_per_group(0.30, 0.03) > sample_size_per_group(0.03, 0.03)
    print(f"self-test 通过：基线 3%、绝对 MDE 0.3 个百分点时，每组需 {n:,} 个样本。")


def main() -> None:
    parser = argparse.ArgumentParser(description="A/B 测试样本量计算器（转化率，两组等分）")
    parser.add_argument("--baseline", type=float, help="对照组转化率，小数，如 0.03")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--relative-mde", type=float,
                       help="相对最小可检测效应，如 0.10 表示相对提升 10%")
    group.add_argument("--absolute-mde", type=float,
                       help="绝对最小可检测效应，如 0.003 表示 +0.3 个百分点")
    parser.add_argument("--alpha", type=float, default=0.05, help="显著性水平，默认 0.05（双侧）")
    parser.add_argument("--power", type=float, default=0.8, help="统计功效，默认 0.8")
    parser.add_argument("--daily-traffic", type=int,
                       help="可选：每天能进实验的总流量，用于估算需要跑几天")
    parser.add_argument("--self-test", action="store_true", help="运行内置校验后退出")
    args = parser.parse_args()

    if args.self_test:
        self_test()
        return
    if args.baseline is None or (args.relative_mde is None and args.absolute_mde is None):
        parser.error("需要 --baseline，并且 --relative-mde / --absolute-mde 二选一")

    absolute_mde = (args.baseline * args.relative_mde
                    if args.relative_mde is not None else args.absolute_mde)
    n = sample_size_per_group(args.baseline, absolute_mde, args.alpha, args.power)

    print(f"对照组转化率：{args.baseline:.2%}")
    print(f"目标转化率：  {args.baseline + absolute_mde:.2%}"
          f"（绝对 +{absolute_mde:.2%}，相对 +{absolute_mde / args.baseline:.1%}）")
    print(f"alpha={args.alpha}（双侧），power={args.power}")
    print(f"每组样本量：{n:,}，两组合计：{2 * n:,}")
    if args.daily_traffic:
        days = math.ceil(2 * n / args.daily_traffic)
        print(f"每天进实验 {args.daily_traffic:,} 人时，至少跑 {days} 天"
              "（还要凑满完整周周期，避免只测周末或只测工作日）。")
    print("提醒：先确认分母口径（曝光/点击/进房），口径错了，样本量算得再准也没用。")


if __name__ == "__main__":
    main()
