# SampleGap

本项目的源代码及配套文档采用 [MIT 许可证](./LICENSE) 开源。

固定采样间隔的时间戳审计库。输入按采集顺序排列的非负 Int64 时间戳、标准周期和容差，单位须一致。不要预先排序，否则会掩盖回退。

## 在安装 MoonBit 后复现

从 [MoonBit 官网](https://www.moonbitlang.com/download/) 安装工具链。以下步骤在 Windows 上用 moonc 1.0.0-rc3 验证。项目只依赖标准库。

~~~sh
git clone https://github.com/yuyuko52260/SampleGap.git
cd SampleGap
moon version --all
moon check --target wasm-gc
moon build --target wasm-gc
moon test --target wasm-gc
moon run demo --target wasm-gc
~~~

250 Hz 设备的标称间隔为 4 ms。示例输入为 [0, 4, 12, 12, 2, 8] ms，容差为零。输出行号从零开始，指向区间的右端点。

~~~text
row 2: estimated missing = 1
row 3: duplicate
row 4: clock moved backward
row 5: off-grid interval = 6
~~~

## 语义

audit(xs, period, tolerance) 的周期必须大于零，容差非负且小于半个周期。参数无效或有负时间戳返回 None。Some([]) 表示未发现异常，也包括长度不足两点的情况。

只在正间隔落在正整数倍周期的容差内时推断缺失数。用整数商和余数比较，避免浮点舍入及超大时间戳加法溢出。回退后从新时间戳开始下一次比较，离格间隔不计入推定缺失量。单次扫描时间 O(n)，事件存储 O(k)。

时间戳不能证明硬件掉包。停机、时钟重置和网络延迟也可能产生相似记录。本原型仅分析相邻间隔，不修复数据，不推断首尾缺失，不估计累计时钟漂移。

## 分块检测与 CSV 报告

在本仓库运行 `moon run demo`。示例先显示批量检测结果，再把带表头的合成数据分两块输入，跨块的 4 → 12 ms 仍会在全局索引 2 报告缺失 1 点。

- `Stream::new(period, tolerance)` 使用与 audit 相同的参数约束。`feed` 只返回新增事件，空块不改变状态。负时间戳或累计长度超过 Int32 上限会拒绝整块，修正后可重试。
- `read_ticks(text, column)` 接受带表头的等宽无引号 CSV 文本，列号从零开始。时间戳必须是非负十进制整数。缺列、非法数字或溢出返回 None。文件读取由调用方负责。
- `report_csv(events)` 返回 index,event,value 三列。gap 的值是估计缺失点数，off_grid 的值是实际间隔，其余留空。索引不计表头。
- `summarize(events)` 分别统计重复、回退、离格、缺口次数和估计缺失总量。缺失量溢出或缺口数量非正时返回 None。

## 验证与开发记录

`moon test --target wasm-gc` 覆盖整数边界、容差、CSV 错误处理、失败回滚及一条七点序列的全部 64 种分块方式。另覆盖 100、250、500、1000 Hz 采样及百万点长序列。长序列分成 100 块，在索引 500000 的块边界模拟漏采一点，分别校验整批和分块输出。测试数据均为合成数据。初始批处理与五组测试来自申报前本地原型。使用 AI 辅助开发、测试及撰写文档。