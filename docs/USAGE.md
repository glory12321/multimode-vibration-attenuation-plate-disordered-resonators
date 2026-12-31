# Running the plate and resonator simulations

[Project home](../README.md) · [中文使用指南](USAGE_zh.md) · [Article](https://doi.org/10.1002/jova.70000)

## 1. Check the working folder

Download the entire repository with **Code → Download ZIP** or clone it. Extract all files to a writable location. Open MATLAB and set **Current Folder** to the folder containing `reproduce.m`, `examples/` and `matlab/`. Preserve the subfolders. The commands below use the MATLAB Command Window.

```matlab
pwd
which reproduce -all
```

The first match should point to `reproduce.m` in this copy. If several copies are on your path, switch to the directory you want to test. The dispatcher sets up its own helper paths. You can run the main workflow offline with base MATLAB. Tests used R2024a on Windows.

## 2. Try a single figure

```matlab
out = reproduce('fig09');
disp(out)
open(fullfile(out,'fig09.png'))
```

The output folder contains four items. Open `fig09.png` to see the arrays and response curves. `layouts.csv` records 86 sites in total. `responses.csv` has 8,004 data rows for the four sizes. `run.json` records the parameters and run mode. For this example the mode is `published` and `searchExecuted` is false.

| Array | 3 × 3 | 4 × 4 | 5 × 5 | 6 × 6 |
|---|---:|---:|---:|---:|
| Expected maximum of five modal peaks, J | 0.2814 | 0.2424 | 0.2197 | 0.2190 |

You can check the values directly in MATLAB by independently running Table 5.

```matlab
t = reproduce('table05');
T = readtable(fullfile(t,'table05.csv'));
J = max(T{:,2:6},[],2);
disp([T.n_a J])
```

Figure 9 and Table 5 use the same published designs. Neither command reads the other command's output.

## 3. Choose the design inputs for a complete run

**Compare with the paper.** This fixes the Appendix C parameters and the layouts in Figure 9. The program assembles the plate and solves the responses, sweeps and 2,000 random layouts from scratch.

```matlab
ref = run_published_cases();
validate_reproduction(ref);
```

**Repeat the optimization.** The following command starts new swarms for the eight tuning problems and four assignments. The new design feeds the subsequent calculations.

```matlab
fresh = run_all_from_scratch();
validate_reproduction(fresh);
```

The complete runs took about 61 and 91 seconds respectively in a single-thread R2024a test, excluding startup and validation. Times vary. Look for `PASS` in the Command Window. Validation checks internal consistency of one complete run. Use [the numerical comparisons](validation.md) to compare with the article. A new search can produce different results.

The two full runs each produce 16 PNG files, 37 numerical CSV files and `run.json`. The optimization route adds `search_tuning.csv`, `search_layouts.csv`, `search_trace.csv` and `search_candidates.csv`. Details are in [search.md](search.md).

## 4. Run any figure or table

Choose a command or open its linked MATLAB example and press **Run**. If MATLAB asks about the folder, choose **Change Folder** for the example, then return to the root before using the dispatcher. Each command computes its prerequisites. You can prepend `out = ` and append a semicolon to capture the result directory. Every item creates a PNG. The last column lists the main files to inspect.

| Item | Standalone command | Calculation | Selected files |
|---|---|---|---|
| [Fig. 1](../examples/run_fig01.m) | `reproduce('fig01')` | Conceptual illustration | `fig01.png` |
| [Fig. 2](../examples/run_fig02.m) | `reproduce('fig02')` | Reduced oscillators and chain attenuation | `fig02_attenuation.csv` · `fig02_response.csv` |
| [Fig. 3](../examples/run_fig03.m) | `reproduce('fig03')` | Bare plate, SM and MIM responses | `fig03_case1.csv` … `fig03_case4.csv` |
| [Fig. 4](../examples/run_fig04.m) | `reproduce('fig04')` | Sites for five array sizes | `fig04_coordinates.csv` |
| [Fig. 5](../examples/run_fig05.m) | `reproduce('fig05')` | Effect of array size | `count_case*.csv` · `count_window_peaks.csv` |
| [Fig. 6](../examples/run_fig06.m) | `reproduce('fig06')` | Sites for five spacings | `fig06_coordinates.csv` |
| [Fig. 7](../examples/run_fig07.m) | `reproduce('fig07')` | Effect of spacing | `spacing_case*.csv` · `spacing_window_peaks.csv` |
| [Fig. 8](../examples/run_fig08.m) | `reproduce('fig08')` | Effect of attached mass | `mass_ratio_case*.csv` · `mass_ratio_window_peaks.csv` |
| [Fig. 9](../examples/run_fig09.m) | `reproduce('fig09')` | Mixed layouts and responses | `layouts.csv` · `responses.csv` |
| [Fig. 10](../examples/run_fig10.m) | `reproduce('fig10')` | Fixed-composition permutations | `random_peaks.csv` · `random_summary.csv` |
| [Fig. 11](../examples/run_fig11.m) | `reproduce('fig11')` | Damping sensitivity | `damping.csv` |
| [Table 1](../examples/run_table01.m) | `reproduce('table01')` | Five bare frequencies | `table01.csv` |
| [Table 2](../examples/run_table02.m) | `reproduce('table02')` | 13 coupled frequencies | `table02.csv` |
| [Table 3](../examples/run_table03.m) | `reproduce('table03')` | Peaks by array size | `table03.csv` |
| [Table 4](../examples/run_table04.m) | `reproduce('table04')` | Incremental reductions | `table04.csv` · `table04_full_precision.csv` |
| [Table 5](../examples/run_table05.m) | `reproduce('table05')` | Five peaks per mixed layout | `table05.csv` |

Use `reproduce('figures')` or `reproduce('tables')` for one group. With no mode specified, the dispatcher uses the paper inputs. With `'Mode','full'` a dependent target runs the entire search and exports only its requested graphic and supporting files. Figures 1, 2, 4 and 6 and Table 1 do not require the swarm.

## 5. Change a setting without editing source

```matlab
p = reproduce('fig09','Mode','full');
q = reproduce('fig10','Samples',10);
s = reproduce('fig03','Config',struct('force',80));
```

The second example draws only ten permutations per size instead of 500. The third changes the point force from 100 N to 80 N. Both are exploratory runs. The optional mode `'quick'` uses a small swarm to test the workflow. See [paper_defaults.m](../matlab/paper/paper_defaults.m) for parameter names and SI units.

To exercise every example independently, run `check_individual()`. With `check_individual('Mode','full')` each dependent item reruns the search, so this takes longer than a single complete study.

## 6. Read the results

- Each run creates its own folder under `results/`. To write elsewhere, use `out = reproduce('fig09','OutputRoot',tempdir);`. Generated folders are never required for a new solve.
- The normalized amplitude is the mean displacement magnitude over 101 free-edge points divided by plate thickness. The 0–100 Hz grid has a step of 0.05 Hz. Each modal peak is sampled within ±2 Hz of the corresponding bare frequency.
- In Figure 10, `Maximum_Mode1_5` is the maximum of those five peaks and `Global_Maximum` is the maximum over the entire band. The search objective is the order-100 power mean.
- Figure 1 is schematic. Figure 2 gives a sampled damped MIM peak of 3.626672 compared with 3.6251 in the text. At the undamped pole, the raw response is infinite and the plotting column contains NaN.
- For Table 4, rounding peaks to six decimals first gives 22.57% for mode 5 from 6% to 8% attached mass. The full-precision export gives 22.58%.

## 7. Troubleshooting

| Symptom | What to check |
|---|---|
| MATLAB cannot find `reproduce` | Run `pwd` and `which reproduce -all`. Select the folder with `reproduce.m` and verify that the whole ZIP was extracted. |
| No plot window appears | Check the path printed by `disp(out)` and open the PNG in a file viewer. Batch execution saves figures without displaying them. |
| `pagemldivide` is unavailable | Check `version('-release')`. The reference tests used R2024a. |
| The validator rejects a figure directory | Pass the directory returned by a complete run of `run_published_cases()` or `run_all_from_scratch()`. |
| The layouts differ from the publication | Inspect `mode` in `run.json`. Use `published` with the default settings for direct comparison. |
| FEM frequencies differ from the article | Tables 1 and 2 use an independent MITC4 plate model. See [finite elements and sign checks](fem.md) for the optional COMSOL 6.3 model. |

The optional command `reproduce_solid(comsolRoot,'both')` requires Windows and a compatible COMSOL installation. Set `comsolRoot` to the Multiphysics directory containing `bin`, `java` and `apiplugins`. The bare fifth frequency and the sign of the plate load in the coupled model require particular care. Keep machine-specific COMSOL logs local.
