# Reproduction checks

[Run instructions](../README.md) · [中文说明](../README_zh.md) · [Design search](search.md) · [Finite elements](fem.md)

## How to repeat the checks

Set the current MATLAB folder to the project root. No old data or pre-existing result directory is needed.

```matlab
p = run_published_cases();
validate_reproduction(p);
s = run_all_from_scratch();
validate_reproduction(s);
individual = check_individual();
separateSearches = check_individual('Mode','full');
```

The two complete commands were run in separate, empty test directories containing only the MATLAB source files. The optional COMSOL code was absent from these directories. A Windows MATLAB R2024a single-thread test took 60.8 seconds for the fixed designs and 90.6 seconds for a new search, including figure export and 2,000 permutations, excluding startup and validation. Runtime varies with hardware, graphics and numerical libraries.

Each complete run produced 16 images and 37 numerical CSV files. The full run added four search CSV files containing eight tuned cases, four layouts, 1,088 trajectory rows and 360 shortlisted candidates. The deterministic seed is 20260825. The full optimizer overwrites both tuning matrices and all layout choices before generating candidates. The results under `results` are never inputs to a subsequent solve.

The validator reads only one fresh run directory. It checks the static limit and pole in Fig. 2, frequency vectors, geometry, modal ordering, sweep peaks and their frequencies, reductions, nominal damping, permutation uniqueness, type counts, medians and the worst five-mode peak. It recalculates the 24 selected coarse and fine objective values from the independently exported response curves when the search ran. Repeated values are compared with tolerance `2e-8*(1+abs(reference))`. The tests check internal consistency. The publication comparisons below were performed separately, after the simulations.

## Fixed-design results

The separate published-design entry points produced 16 images with identical decoded RGB pixels to the complete fixed-design run on this machine. The largest absolute numerical difference over the 55 single-item CSV exports, including repeated intermediates, was 1.0 × 10⁻¹⁵. The layouts in Fig. 9, the precision of the paper's input parameters and the random generator matter when comparing different environments.

| Item | What was compared | Measured result |
|---|---|---|
| Fig. 1 | Original MATLAB drawing of the mechanism | Conceptual curves. There is no numerical target. |
| Fig. 2 | 4,001 frequency ratios against the original calculation | Maximum absolute error 8.60 × 10⁻¹³ for attenuation and 9.77 × 10⁻¹⁵ for damped response |
| Fig. 3 | 16,008 controlled amplitudes | Maximum relative difference 5.75 × 10⁻⁷ or less |
| Figs. 4 and 6 | 90 and 180 mounting points against the centered grid definition | Coordinate differences below 5.1 × 10⁻¹⁶ |
| Figs. 5, 7 and 8 | 40,020 controlled amplitudes per sweep, plus all 75 peak frequencies | Maximum relative differences 8.57 × 10⁻⁷, 7.97 × 10⁻⁶ and 5.75 × 10⁻⁷. All sampled peak frequencies match. |
| Fig. 9 | 86 assignments and 8,004 controlled amplitudes | All types match. Maximum absolute amplitude difference 1.84 × 10⁻⁸ or less. |
| Fig. 10 | 2,000 regenerated layouts, 10,000 modal peaks | All layout codes match in order. Maximum relative peak difference 8.19 × 10⁻⁷ or less. |
| Fig. 11 | 24,012 amplitudes for three damping levels | Maximum absolute difference 2.15 × 10⁻⁸ or less |
| Tables 1 and 2 | Printed Fourier frequencies | 5/5 and 13/13 agree at three decimals. Maximum error 0.000489 Hz or less. |
| Table 3 | Peaks by array size | 25/25 agree at six decimals |
| Table 4 | Successive peak reductions | 20/20 at two decimals with six-decimal input peaks. 19/20 with raw peaks. |
| Table 5 | Five peaks for each of four layouts | 20/20 at four decimals. Maximum absolute difference from the unrounded historical peaks 2.45 × 10⁻⁹ or less. |

For the response comparison, relative difference is the absolute difference divided by the absolute nonzero reference value. Some highly resonant points have large amplitude. The maximum absolute discrepancy for Fig. 7 was about 0.001095. The original SM comparisons and the equivalent 6 × 6 MIM baseline of the count sweep provided the Fig. 3 references. Separate original MIM comparison spreadsheets were unavailable. The reference files were used for external checks only and are excluded from this distribution.

## Differences that matter

- **Figure 2.** The approximate tunings in Eqs. (A3) and (A4) give sampled SM and MIM peaks of 4.589132 and 3.626672 on a grid with step 0.001. The printed text reports 4.5892 and 3.6251. The inputs behind the latter text values have not been identified. At unit frequency the undamped primary system has a pole. The CSV contains infinity in the raw column and a gap in the plotting column. The former spreadsheet sentinel 65535 is excluded.
- **Tables 1 and 2.** The MATLAB FEM uses independent MITC4 elements with reciprocal spring reactions. An optional reconstruction in COMSOL 6.3 yields 75.6293 Hz for bare mode 5 versus 76.949 Hz in the paper. Its coupled results with the original plate-load sign agree within 0.0011 Hz of the printed FEM values. The reciprocal sign changes the spectrum. See [the matched test](fem.md) before drawing physical conclusions.
- **Table 4.** For mode 5 and a change from 6% to 8% total mass, the full-precision reduction is 22.57610890%. Rounding the two peaks to six decimals first yields 22.57233452%, matching the printed 22.57% after rounding. The original rounding order is unknown. Both conventions are exported.
- **Optimization.** A fresh particle swarm can return different tunings and assignments. The power-mean criterion in Appendix D differs from the maximum reported in Fig. 10. The code uses fixed seeds and a finer ranking step, with no warm start. New and published results must be identified separately.

## Fig. 10 and the effect of re-optimizing

| Grid | Published design, recalculated J | Its permutation median | Reduction vs. median | New design J | Its permutation median |
|---|---:|---:|---:|---:|---:|
| 3 × 3 | 0.281411 | 2.724534 | 89.67% | 0.326745 | 1.560855 |
| 4 × 4 | 0.242375 | 0.744233 | 67.43% | 0.231333 | 0.546430 |
| 5 × 5 | 0.219684 | 0.790355 | 72.20% | 0.225406 | 0.488662 |
| 6 × 6 | 0.218959 | 0.412893 | 46.97% | 0.212571 | 0.438506 |

The comparisons in each column use that design's own type counts. In particular, the new 3 × 3 solution exceeds 0.3 even though the published design is below it. This is one sample of an optimization run. It cannot establish that a reported optimum is globally unique.
