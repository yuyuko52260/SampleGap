# SampleGap

本项目的源代码及配套文档采用 [MIT 许可证](./LICENSE) 开源。

固定采样间隔的时间戳审计库。输入按采集顺序排列的非负 Int64 时间戳、标准周期和容差，单位须一致。不要预先排序，否则会掩盖回退。

## 先试一份数据

[下载完整仓库](https://github.com/yuyuko52260/SampleGap/archive/refs/heads/main.zip)，解压后用新版 Edge 或 Chrome 打开 `web/index.html`。无需服务器或账号，网页在本机处理数据。默认示例应显示 **6 个采样点、4 个异常间隔、估计缺失 1 点**。修改参数后点击“运行审计”，可下载完整报告。图中橙色柱表示异常，时间回退的符号见表格。密集数据可能重叠，以导出的逐行结果为准。

| 仓库样例 | 列号 | 周期 | 容差 | 预期结果 |
| --- | ---: | ---: | ---: | --- |
| [混合异常](examples/mixed.csv) | 0 | 4 | 0 | 依次出现缺口、重复、回退、离格 |
| [抖动](examples/jitter.csv) | 1 | 10 | 1 | 19 和 21 各推断缺 1 点，12 为离格 |
| [大整数](examples/large.csv) | 0 | 4 | 0 | 3 个接近 Int64 上限的时间戳，零异常 |

## 命令行与自动化

在仓库根目录用 Node.js 18 或更新版本运行，无需 npm 安装。参数顺序为文件、周期、列号、容差。文件名为 `-` 时读取标准输入。

~~~sh
node cli.cjs examples/mixed.csv 4 0 0 > report.csv
node cli.cjs examples/jitter.csv 10 1 1 --strict
node cli.cjs examples/large.csv 4
~~~

标准输出只含 CSV，摘要写入标准错误。正常返回 0，第二条命令预期返回 1（严格模式检测到异常），输入无效返回 2。网页和 CLI 至少需要两条数据。网页限制文件 4 MB，表格最多展示 50 条异常。两种入口均一次性读取文本，大规模连续采集请调用流式 API。

## 作为 MoonBit 库使用

在自己的模块根目录运行 `moon add yuyuko52260/samplegap@0.1.0`。在目标包的 `moon.pkg` 导入列表中加入 `"yuyuko52260/samplegap" @sg,`。可直接参考 [demo/moon.pkg](demo/moon.pkg) 和 [完整示例](demo/main.mbt)。

~~~moonbit
fn main {
  let s = @sg.Stream::new(4L, 0L).unwrap()
  let first = s.feed([0L, 4L]).unwrap()
  let second = s.feed([12L, 16L]).unwrap()
  println(first.length()) // 0
  println(@sg.report_csv(second)) // index,event,value 后跟 2,gap,1
}
~~~

示例只对已知有效输入使用 unwrap。外部数据应处理 None，避免把非法输入当作零异常。[Mooncakes 库](https://mooncakes.io/docs/yuyuko52260/samplegap) 提供核心接口，网页及 CLI 随 GitHub 仓库分发。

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

### 性能复测

在仓库根目录执行 `node scripts/benchmark.cjs`。每个规模预热一次，再取五次运行的中位数。输入为中点处漏一个样本的合成 CSV，每次均校验输出。Windows x64、Node.js 18.19.0、moonc rc3 的一次本地结果如下。

| 数据行数 | 端到端中位耗时 |
| ---: | ---: |
| 10,000 | 13.9 ms |
| 100,000 | 121.9 ms |
| 1,000,000 | 1,518.9 ms |

计时包含内存中 CSV 解析、批量检测、汇总和报告生成，不含读盘、样本构造或网页绘图。事件密度、硬件和运行时会影响结果，以上数据不代表实时采集延迟。

### 正确性验证

核心判定在 `audit.mbt`，批量与流式共享同一分类函数。`oracle_wbtest.mbt` 用独立的逐周期搜索对照 34,816 组周期、容差和间隔组合。运行 `node scripts/build.cjs` 从 MoonBit 的 `bridge/` 重建网页和 CLI 共用的 `web/core.js`，请勿直接编辑生成文件。运行 `node scripts/check.cjs` 验证两种入口共享的解析和报表逻辑，以及 CLI 退出码。

`moon test --target wasm-gc` 覆盖整数边界、容差、CSV 错误处理、失败回滚及一条七点序列的全部 64 种分块方式。另覆盖 100、250、500、1000 Hz 采样及百万点长序列。长序列分成 100 块，在索引 500000 的块边界模拟漏采一点，分别校验整批和分块输出。测试数据均为合成数据。初始批处理与五组测试来自申报前本地原型。使用 AI 辅助开发、测试及撰写文档。
