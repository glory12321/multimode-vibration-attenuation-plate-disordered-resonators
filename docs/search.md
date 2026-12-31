# Searching for a new design

Use this path to repeat the **design process** in Appendix D. To check a particular published response, keep its published input parameters and assignment fixed. A new swarm can select a different design. No archived curves, matrices, optimal parameters or layouts enter the search.

## Running the solver directly

With the current folder set to the repository root, the following example computes all eight single-type tunings and four mixed layouts using base MATLAB. It writes the search logs in a new temporary folder. The returned structure `c` contains the designs for the subsequent plate calculations.

```matlab
addpath(fullfile(pwd,'matlab','paper'))
c = paper_defaults();
P = paper_plate(c);
out = tempname;
mkdir(out)
[c,report] = paper_search(c,P,out,'full');
disp(report.tuning)
disp(report.layouts)
disp(c.layouts{1})
disp(out)
```

Use `'quick'` for a small trial with eight particles, four updates and up to four shortlisted candidates in each problem. Its purpose is to exercise every stage at low cost. Use `'full'` to run the budgets in Eq. (A11).

## What is optimized

Each candidate carries a fixed total mass of 10% of plate mass by default. The free-edge response at each frequency is the mean of the 101 displacement magnitudes divided by thickness. The score follows Eq. (A9).

$$
A(f)=\frac{1}{101h}\sum_{j=1}^{101}|w(a,y_j;2\pi f)|,\qquad
J_{100}=\left(\frac{1}{N_f}\sum_{i=1}^{N_f}A(f_i)^{100}\right)^{1/100}.
$$

The code divides the responses by their maximum before taking the 100th power, then restores the scale. The five peak windows around the bare plate modes used in Table 5 and the resulting maximum in Fig. 10 are separate reporting metrics. They do not enter the search objective.

| Problem | Design variables in file order | Bounds | Frequency interval |
|---|---|---|---|
| Uniform SM, 6 × 6 | Frequency ratio, damping ratio | [0.70, 1.30], [0, 2] | Case 1 through 4 |
| Uniform MIM, 6 × 6 | Outer mass fraction, outer and inner frequency ratios, inner damping ratio | [0.50, 0.95], [0.80, 1.20], [0.80, 1.20], [0.10, 0.50] | Case 1 through 4 |
| Mixed MIM, 3 × 3 to 6 × 6 | Type assigned to each position | Integer from 1 through 4 | 0–100 Hz |

Cases 1, 2, 3 and 4 use 0–15, 15–30, 30–60 and 60–100 Hz. The tuning references are the first four natural frequencies of the newly assembled bare plate. Case 4 includes both modes 4 and 5. The outer MIM damper is zero. Each mixed-layout search uses the four MIM tunings selected earlier in this run. The type counts are free during the search. The subsequent permutation comparison preserves the selected counts within each grid size.

## Swarm and selection

| Full search | Particles | Maximum updates | Relative tolerance | Twister seed |
|---|---:|---:|---:|---|
| SM | 40 | 120 | 10⁻⁶ | `c.seed + 100 + case` |
| MIM | 50 | 200 | 10⁻⁶ | `c.seed + 200 + case` |
| Layout | 60 | 200 | 10⁻⁴ | `c.seed + 300 + side` |

The default base seed is 20260825. The solver restores the caller's random state on exit. The search uses a global-best PSO implemented in MATLAB to avoid dependence on optional optimization toolboxes. Each coordinate starts uniformly on [0,1] before mapping to the physical box. Initial velocities are uniform on [−0.1,0.1]. Each update uses independent random factors, personal and global gains of 1.6, linearly decreasing inertia from 0.86 toward 0.40, velocity clamping at ±0.35 and a half-speed bounce at a wall. The swarm stops at the iteration budget or when the relative improvement of the best coarse score over 20 updates reaches the tolerance. Layout coordinates remain continuous within the swarm and are rounded to types 1–4 at evaluation.

The coarse grid starts at the lower end of each search interval and takes every sixth sample of the default 0.05 Hz grid. The best 30 distinct candidates across all generations are rescored on every sample of the interval. The lowest fine-grid score wins. The original MATLAB tuning scripts reevaluated one candidate, while the original layout script already used a shortlist. The new implementation extends fine-grid reranking to the tuning searches and uses separate seeds for the 12 problems. It retains full floating-point tuning precision. These decisions and the swarm update rule can change the selected designs. A finite swarm does not certify a global minimum.

## Acceleration and numerical checks

At each sampled frequency the modal plate supplies a real site flexibility matrix $G$, a site-to-edge transfer matrix $H$, the bare site motion $u_0$ and the bare free-edge response $e_0$. With $Z$ the diagonal matrix of resonator impedances, the reaction $r$ and edge motion $e$ satisfy

$$
(I+ZG)r=Zu_0,\qquad e=e_0-Hr.
$$

For uniform designs, $Z=zI$ and the symmetric eigendecomposition of $G$ is reused for the whole swarm. Each candidate needs only scalar factors $z/(1+z\lambda_j)$ and a matrix product. Mixed layouts solve the site system directly in batches. A partial maximum divided by $N_f^{1/100}$ is a lower bound on the full score. The solver can drop a coarse trial only after this bound exceeds both its personal best and the cutoff for the shortlist. Every shortlisted design receives a full fine-grid evaluation.

## Output files

| File | Interpretation |
|---|---|
| `search_tuning.csv` | Four SM and four MIM winners. For SM the outer mass fraction is 1, the inner ratio is undefined and the damping column refers to the SM damper. |
| `search_layouts.csv` | Four selected grids. The type code starts with L and proceeds from left to right, starting in the top row. |
| `search_trace.csv` | Best coarse score per generation. Iteration 0 is the initial population. |
| `search_candidates.csv` | Candidate inputs and both ranks for each shortlist. A fine rank of 1 identifies the selected design. |

The summary tables include seeds, budgets, actual updates, scores and run times. The tuning timers exclude shared plate and transfer-matrix preparation. For layouts the fine timer includes constructing the full-frequency transfer matrices. Timings can vary even when the numerical solution is unchanged.

## Independent check of a full search

One MATLAB R2024a single-thread run with the default base seed took 29.2 s for the searches and fine-grid ranking, excluding startup, plate assembly and the following response calculations. It produced 1,088 trajectory records including the 12 initial populations, and rescored 360 shortlisted designs. Independent recalculation from the exported frequency responses agreed with all 24 selected coarse and fine scores within 5.0 × 10⁻¹⁶ in absolute value. A follow-up check generated 500 distinct non-winning permutations per grid with the same type counts as the new design.

The numbers below describe that particular **new** search. The scores associated with the published input designs belong to the separate fixed-design benchmark. Processor differences in near-tied comparisons can change a stochastic trajectory.

| Grid | New design, fine-grid power mean | New design, five-window maximum | Median five-window maximum of 500 permutations |
|---|---:|---:|---:|
| 3 × 3 | 0.304949 | 0.326745 | 1.560855 |
| 4 × 4 | 0.218763 | 0.231333 | 0.546430 |
| 5 × 5 | 0.213101 | 0.225406 | 0.488662 |
| 6 × 6 | 0.201167 | 0.212571 | 0.438506 |

The new 3 × 3 result exceeds 0.3. The published 3 × 3 assignment has a five-window maximum of 0.281411 with its published tuning. The two calculations use different designs. A successful test of a new search means that the reported objectives match the recalculated physical response, without requiring the optimizer to rediscover a particular assignment.
