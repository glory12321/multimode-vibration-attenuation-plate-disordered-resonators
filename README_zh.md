# 基于耗散型振子无序配置的悬臂板多模态减振与吸振 · MATLAB 复现工程

[English](README.md) · [逐图逐表运行指南](docs/USAGE_zh.md) · [数值核验](docs/validation.md) · [发表论文](https://doi.org/10.1002/jova.70000)

本工程复现 Wei 等发表于 *Journal of Vibration and Acoustics*（2026）的论文中的**图 1–11 和表 1–5**。可以按论文给出的四种布局重新求解频响，也可以用粒子群算法搜索新布局。

![上排为 3×3 至 6×6 的四种混合振子阵列，下排对比裸板与四种阵列在 0–100 Hz 内的频响。](docs/figures/fig09.png)

**图 9　四种 MIM 振子混合阵列及其频响。** 图中曲线由 MATLAB 按论文布局重新求解。各阵列的振子总质量均为板质量的 10%。以自由端平均振幅与板厚之比衡量响应，6×6 阵列在前五阶模态中的最大峰值为 **0.2190**，比 3×3 阵列的 **0.2814** 低 **22.19%**。

主流程已在 Windows 的 MATLAB R2024a 中验证，仅需基础 MATLAB。无需单独下载历史矩阵、频响数据和优化结果，也无需安装 COMSOL。

## 第一次运行，先看图 9

1. 在 GitHub 选择 **Code → Download ZIP**，将整个压缩包解压。如果已下载 ZIP，直接解压即可。
2. 在 MATLAB 的“当前文件夹”中打开能直接看到 `reproduce.m` 的目录。
3. 在命令窗口粘贴以下三行。

```matlab
out = reproduce('fig09');
disp(out)
open(fullfile(out,'fig09.png'))
```

运行成功后会看到四种混合阵列及频响曲线。论文 6×6 布局的五阶最大峰值约为 **0.2190**。命令窗口显示的目录中还有 `layouts.csv`、`responses.csv` 和 `run.json`。如果系统没有自动打开图片，请到该目录查看 `fig09.png`。

## 选择计算方式

| 想完成的工作 | MATLAB 命令 |
|---|---|
| 按发表设计重算全部图表 | `ref = run_published_cases();` |
| 重新寻优并生成全部图表 | `fresh = run_all_from_scratch();` |
| 只算表 4，自动完成质量比扫描 | `t = reproduce('table04');` |
| 重新寻优后只画图 9 | `p = reproduce('fig09','Mode','full');` |
| 在编辑器中单独运行某个图表 | 打开 [examples](examples) 中的相应文件，点击“运行” |

**核对原文时选第一项。** 程序使用附录 C 的调谐参数和图 9 的布局，重新求解所有动力学响应。第二项重新优化 8 组调谐和 4 个布局，得到的方案与论文可能不同。

整篇计算完成后，使用 `validate_reproduction(ref)` 或 `validate_reproduction(fresh)` 检查本次结果。每次求解都会在 `results/` 下新建目录。所有图表的命令、输出文件、核对方法与常见问题见[中文使用指南](docs/USAGE_zh.md)。

## 与原文对照时要注意的细节

- 图 1 是程序绘制的原理示意。图 2 使用附录近似调谐公式，MIM 峰值与正文存在小幅差异。
- 表 1、2 的主程序采用独立的 MATLAB MITC4 有限元。另有可选的 [COMSOL 三维实体重建](docs/fem.md)，记录了裸板第五阶差异及板端力符号对耦合频率的影响。
- 表 4 同时导出按六位小数峰值计算和按完整精度峰值计算的降幅。

详细说明见[逐项核验](docs/validation.md)和[粒子群设置](docs/search.md)。

## 引用

Wei 等，*Multimode Vibration Attenuation and Absorption in a Plate With Disordered Dissipative Resonators*，Journal of Vibration and Acoustics，2026，e70000。[论文 DOI](https://doi.org/10.1002/jova.70000) · [BibTeX](paper/publication.bib) · [引用信息](CITATION.cff)
