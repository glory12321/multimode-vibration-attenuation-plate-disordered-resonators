# MATLAB 使用指南

[项目首页](../README_zh.md) · [English guide](USAGE.md) · [论文 DOI](https://doi.org/10.1002/jova.70000)

## 1. 下载和打开工程

1. 在 GitHub 项目页面点击 **Code → Download ZIP**，或直接使用已经下载的源码 ZIP。
2. 完整解压到一个可以写入的文件夹，保留所有子目录。无需另外下载数据包。
3. 打开 MATLAB，将“当前文件夹”切换到能够同时看到 `reproduce.m`、`examples` 和 `matlab` 的目录。后面的命令都在 MATLAB 命令窗口运行。

```matlab
pwd
which reproduce -all
```

检查第一条匹配路径是否指向刚解压的 `reproduce.m`。如果电脑上有多个版本，先切换到本次要测试的目录。主程序会临时添加所需函数路径，运行后恢复原路径。主流程可离线运行，仅需基础 MATLAB，测试环境为 Windows 和 MATLAB R2024a。

## 2. 用图 9 检查第一次运行

```matlab
out = reproduce('fig09');
disp(out)
open(fullfile(out,'fig09.png'))
```

命令窗口会显示一个新建目录的绝对路径。打开它可以看到以下四个文件。

| 文件 | 看什么 |
|---|---|
| `fig09.png` | 上方是四种混合阵列，下方是裸板和受控板的频响曲线 |
| `layouts.csv` | 共 86 个安装点。记录阵列尺寸、行列号、归一化坐标和振子类型 |
| `responses.csv` | 四组阵列各有 2,001 个频点，合计 8,004 行数值 |
| `run.json` | 软件版本、参数、调谐、布局和耗时。本例中 `mode` 为 `published`，`searchExecuted` 为 `false` |

采用默认参数时，图中四个标题里的 $J$ 应接近下面的数值。

| 阵列 | 3×3 | 4×4 | 5×5 | 6×6 |
|---|---:|---:|---:|---:|
| 五个模态窗口的最大峰值 $J$ | 0.2814 | 0.2424 | 0.2197 | 0.2190 |

还可以单独求解表 5，再取每行五个峰值的最大值，交叉核对图 9。下面这段代码会独立完成表 5 的整个计算，不读取前面的图 9 结果。

```matlab
t = reproduce('table05');
T = readtable(fullfile(t,'table05.csv'));
J = max(T{:,2:6},[],2);
disp([T.n_a J])
```

## 3. 运行整篇论文

### 核对发表结果

保持论文附录 C 给出的调谐参数和图 9 的布局，重新组装板模型，计算频响、扫描和 2,000 个随机布局。推荐先用这条命令对照文章。

```matlab
ref = run_published_cases();
validate_reproduction(ref);
```

### 从随机粒子群重新设计

程序重新优化四组 SM 参数、四组 MIM 参数和四种阵列布局，再用新方案生成图表。不同搜索可能找到不同布局，需要独立报告新设计的性能。

```matlab
fresh = run_all_from_scratch();
validate_reproduction(fresh);
```

本机单线程测试中两条路径分别耗时约 61 秒和 91 秒，不含启动及事后校验。运行时间因设备而异。看到 `PASS` 表示整篇结果通过内部一致性检查。与文章逐项比对的记录见[数值核验](validation.md)。

两次运行各有独立目录，均包含 16 张 PNG、37 个数值 CSV 和 `run.json`。重新寻优时还会保存下列四个文件。

| 文件 | 用途 |
|---|---|
| `search_tuning.csv` | 查看八组调谐参数 |
| `search_layouts.csv` | 查看四个入选布局、种子和目标值 |
| `search_trace.csv` | 查看粒子群各代的最好目标值 |
| `search_candidates.csv` | 核查候选方案的粗网格与细网格排名 |

## 4. 单独运行每一张图或表

直接在工程根目录输入下表命令，或打开链接中的 MATLAB 函数，点击“运行”。如果 MATLAB 提示更改文件夹，可切换到示例所在目录。使用 `reproduce` 命令之前请返回工程根目录。无需按图号顺序运行。

每个命令都生成一张对应的 PNG。下表最后一列列出主要输出文件，星号代表不同调谐工况。需要保留输出目录时可采用 `out = reproduce('fig05');` 这样的写法。

| 编号 | MATLAB 命令 | 内容 | 主要文件 |
|---|---|---|---|
| [图 1](../examples/run_fig01.m) | `reproduce('fig01')` | 减振原理示意图 | `fig01.png` |
| [图 2](../examples/run_fig02.m) | `reproduce('fig02')` | 单元链衰减与主系统响应 | `fig02_attenuation.csv` · `fig02_response.csv` |
| [图 3](../examples/run_fig03.m) | `reproduce('fig03')` | 裸板、单质量振子与双质量振子响应 | `fig03_case1.csv` … `fig03_case4.csv` |
| [图 4](../examples/run_fig04.m) | `reproduce('fig04')` | 五种阵列尺寸的安装位置 | `fig04_coordinates.csv` |
| [图 5](../examples/run_fig05.m) | `reproduce('fig05')` | 阵列数量扫描 | `count_case*.csv` · `count_window_peaks.csv` |
| [图 6](../examples/run_fig06.m) | `reproduce('fig06')` | 五种间距的安装位置 | `fig06_coordinates.csv` |
| [图 7](../examples/run_fig07.m) | `reproduce('fig07')` | 间距扫描 | `spacing_case*.csv` · `spacing_window_peaks.csv` |
| [图 8](../examples/run_fig08.m) | `reproduce('fig08')` | 总质量比扫描 | `mass_ratio_case*.csv` · `mass_ratio_window_peaks.csv` |
| [图 9](../examples/run_fig09.m) | `reproduce('fig09')` | 混合振子布局与响应 | `layouts.csv` · `responses.csv` |
| [图 10](../examples/run_fig10.m) | `reproduce('fig10')` | 保持各类型数量的随机排列 | `random_peaks.csv` · `random_summary.csv` |
| [图 11](../examples/run_fig11.m) | `reproduce('fig11')` | 内阻尼敏感性 | `damping.csv` |
| [表 1](../examples/run_table01.m) | `reproduce('table01')` | 裸板前五阶固有频率 | `table01.csv` |
| [表 2](../examples/run_table02.m) | `reproduce('table02')` | 无阻尼耦合系统前十三阶固有频率 | `table02.csv` |
| [表 3](../examples/run_table03.m) | `reproduce('table03')` | 不同阵列尺寸的峰值 | `table03.csv` |
| [表 4](../examples/run_table04.m) | `reproduce('table04')` | 逐级增加质量比的峰值降幅 | `table04.csv` · `table04_full_precision.csv` |
| [表 5](../examples/run_table05.m) | `reproduce('table05')` | 四种混合布局的五阶峰值 | `table05.csv` |

只计算图可用 `reproduce('figures')`，只计算表可用 `reproduce('tables')`。默认使用论文设计。对于需要调谐的目标，加入 `'Mode','full'` 会重新执行搜索，并只输出目标图或表及相关中间文件。图 1、2、4、6 和表 1 无需运行粒子群。

## 5. 不改源代码，单独改变工况

```matlab
p = reproduce('fig09','Mode','full');
q = reproduce('fig10','Samples',10);
s = reproduce('fig03','Config',struct('force',80));
```

第一行重新寻优并生成图 9。第二行每种尺寸仅取 10 个随机布局，适合先检查流程。第三行把点力从 100 N 改为 80 N。后两行已改变论文的计算条件。`'Mode','quick'` 会采用小规模粒子群，适合快速测试。所有可调整参数见 [paper_defaults.m](../matlab/paper/paper_defaults.m)。

若要逐个检测 16 个示例入口，运行 `check_individual()`。用 `check_individual('Mode','full')` 时，每个需要调谐的入口都会重新寻优，耗时长于整篇一次性计算。

## 6. 看懂结果

- 默认结果保存在 `results/` 下，每次运行均创建新目录。若工程路径没有写权限，可用 `out = reproduce('fig09','OutputRoot',tempdir);` 写入临时目录。移动旧结果不影响下一次求解。
- 在 0–100 Hz 内每隔 0.05 Hz 计算一次。自由边上取 101 个测点，先取各点位移幅值，再求均值并除以板厚。各模态峰值取裸板对应固有频率上下 2 Hz 内的最大值。
- 图 10 的 `Maximum_Mode1_5` 代表五个模态峰值中的最大值，`Global_Maximum` 代表全频段峰值。寻优采用相应频带内响应的 100 阶幂平均，见[寻优说明](search.md)。
- 图 1 为原理示意。图 2 根据附录近似公式算出的阻尼 MIM 峰值为 3.626672，原文给出 3.6251。单位频比处裸系统为无阻尼极点，原始列保留无穷大，绘图列用 NaN 断开曲线。
- 表 4 第五阶从 6% 增至 8% 时，先把峰值保留六位小数可得 22.57%，完整精度可得 22.58%。两种计算分别见 `table04.csv` 和 `table04_full_precision.csv`。

## 7. 常见问题

| 现象 | 处理方法 |
|---|---|
| 找不到 `reproduce` | 输入 `pwd` 和 `which reproduce -all`，确认当前目录内有 `reproduce.m`，并检查压缩包是否完整解压。 |
| 运行结束没有弹出图片 | 输入 `disp(out)`，在对应目录直接打开 PNG。批处理模式会保存图片。 |
| 提示没有 `pagemldivide` | 运行 `version('-release')` 检查版本。建议使用已验证的 R2024a 环境。 |
| 单图运行后验证函数报错 | `validate_reproduction` 只接受整篇计算目录。请传入由 `run_published_cases()` 或 `run_all_from_scratch()` 返回的目录。 |
| 计算的振子布局和论文不同 | 检查 `run.json` 中的 `mode`。核对论文要使用默认配置与 `published` 模式。 |
| 有限元频率与论文有差异 | 表 1、2 的 MATLAB 列采用独立 MITC4 单元。原论文使用 COMSOL 三维实体。请查看[有限元对比](fem.md)。 |

可选命令 `reproduce_solid(comsolRoot,'both')` 需要 Windows 和相应的 COMSOL 6.3 环境。`comsolRoot` 是包含 `bin`、`java`、`apiplugins` 的 Multiphysics 目录。解释结果时，请留意裸板第五阶频率差异及耦合模型板端力的方向。COMSOL 日志可能包含本机信息，请保留在本地。
