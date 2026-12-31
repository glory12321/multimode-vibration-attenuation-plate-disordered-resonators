# Multimode Vibration Attenuation and Absorption in a Plate With Disordered Dissipative Resonators

[中文说明](README_zh.md) · [User guide](docs/USAGE.md) · [逐图逐表运行指南](docs/USAGE_zh.md) · [Numerical checks](docs/validation.md)

MATLAB code for **Figures 1–11 and Tables 1–5** of Wei et al., *Journal of Vibration and Acoustics* (2026), [10.1002/jova.70000](https://doi.org/10.1002/jova.70000). Recompute the responses of the four published cantilever plate designs or use particle swarm optimization to find new layouts.

![Four mixed resonator arrays from 3 × 3 to 6 × 6 above frequency response curves for each array and the bare plate from 0 to 100 Hz.](docs/figures/fig09.png)

**Figure 9. Mixed arrays of mass-in-mass (MIM) resonators and their frequency responses.** The curves were computed in MATLAB using the published layouts. Each array adds 10% of the plate mass. Across the first five modes, the largest normalized free-edge response peak is **0.2814** for the 3 × 3 array and **0.2190** for the 6 × 6 array, a **22.19%** reduction.

**Requirements.** The main workflow uses base MATLAB, tested on Windows with R2024a. It builds the plate matrices and generates the responses and random layouts at run time. No separate data download, optimization toolbox or COMSOL installation is needed for this workflow.

## Start with Figure 9

1. On GitHub, choose **Code → Download ZIP** and extract the entire archive. You can also clone the repository.
2. In MATLAB, set **Current Folder** to the directory containing `reproduce.m`.
3. Paste the following into the Command Window.

```matlab
out = reproduce('fig09');
disp(out)
open(fullfile(out,'fig09.png'))
```

You should see four mixed arrays and their frequency responses. The five-mode maximum for the published 6 × 6 layout is about **0.2190**. The new output directory also contains `layouts.csv`, `responses.csv` and `run.json`.

## Choose a calculation

| Goal | Command |
|---|---|
| Compare all figures and tables with the paper | `ref = run_published_cases();` |
| Start a new swarm, optimize the designs and generate all items | `fresh = run_all_from_scratch();` |
| Recompute just Table 4, including its mass-ratio sweep | `t = reproduce('table04');` |
| Optimize and plot just Figure 9 | `p = reproduce('fig09','Mode','full');` |
| Run a single item from the MATLAB editor | Open its [example](examples) and press **Run** |

**For a paper comparison**, the first command fixes the Appendix C tunings and the Figure 9 layouts, then solves the model again. **For a new design**, the second command optimizes eight tunings and four layouts. The selected designs and the resulting responses can differ from those in the paper.

To check a complete run, call `validate_reproduction(ref)` or `validate_reproduction(fresh)` using the folder returned by that run. Each call to the solver creates a separate subdirectory in `results/`. See the [user guide](docs/USAGE.md) for all 16 commands, expected outputs and troubleshooting.

## Interpreting the results

- Figure 1 is a programmatically drawn schematic. Figure 2 uses the approximate tuning equations in the appendix.
- Tables 1 and 2 include a separate MATLAB MITC4 finite element calculation. The optional [COMSOL reconstruction](docs/fem.md) documents the fifth bare-mode discrepancy and the effect of the plate load sign.
- Table 4 exports reductions computed both from full-precision peaks and from peaks rounded to six decimals.

Read the [validation results](docs/validation.md) and [optimizer settings](docs/search.md) when comparing your numbers with the article.

## Citation

Rongyao Wei et al. (2026). *Multimode Vibration Attenuation and Absorption in a Plate With Disordered Dissipative Resonators*. Journal of Vibration and Acoustics, e70000. [DOI 10.1002/jova.70000](https://doi.org/10.1002/jova.70000) · [BibTeX](paper/publication.bib) · [Citation metadata](CITATION.cff)
