# Independent finite element check for Tables 1 and 2

The function paper_fem in matlab/paper solves the bare plate and the plate with four undamped, type-1 mass-in-mass resonators. It takes the physical parameters and the first analytical bare-plate frequency in Hz. It needs only MATLAB. It never reads a mesh, a frequency table or a saved solution.

## Discretization

The mesh has n × n rectangular MITC4 elements. Each node has the transverse displacement and the two bending rotations. For this homogeneous, symmetric plate with transverse point forces, the in-plane fields decouple. Each element uses bilinear interpolation, a consistent mass matrix with rotary inertia and 2 × 2 Gauss quadrature. The transverse shear components are tied at the edge midpoints to control shear locking. The x = 0 edge uses the same line-spring penalty as the analytical model.

Choose n divisible by three. This puts the attachment sites at all combinations of x/a and y/b equal to 1/3 and 2/3. At each site the outer mass moves by u, the inner mass by v and the plate by w. The attachment contributes the potential energy

    0.5 k_outer (w − u)² + 0.5 k_inner (u − v)².

This formulation gives equal and opposite forces on the plate and outer mass. The eigensolver targets the lowest positive frequencies using shift-invert at zero and a deterministic initial vector. The default n is 36. The two solvers use the same reference frequency to avoid changing the resonators when refining the mesh.

## Refinement study

The following values were recomputed from physical inputs in MATLAB R2024a. The last column compares all five bare and all thirteen coupled frequencies at matching sorted indices to n = 72. It reports the maximum absolute relative change. The refined mesh still has a finite discretization error.

| n | Bare first (Hz) | Bare fifth (Hz) | Coupled first (Hz) | Coupled sixth (Hz) | Maximum change |
|---:|---:|---:|---:|---:|---:|
| 12 | 8.582815 | 76.760068 | 6.480858 | 10.376834 | 1.6022% |
| 18 | 8.576105 | 76.139155 | 6.479987 | 10.376679 | 0.7358% |
| 24 | 8.573423 | 75.912030 | 6.479646 | 10.376617 | 0.4354% |
| 36 | 8.571154 | 75.733056 | 6.479364 | 10.376562 | 0.1986% |
| 48 | 8.570138 | 75.656628 | 6.479241 | 10.376535 | 0.0974% |
| 72 | 8.569161 | 75.582978 | 6.479126 | 10.376504 | Reference |

The paper used COMSOL Multiphysics for its FEM column. This MATLAB cross-check solves a separate plate discretization. At n = 36 the largest discrepancies from the published Fourier-series column are 0.266% for Table 1 and 0.208% for Table 2. Relative to the printed COMSOL column they are 1.580% and 4.592%. The latter differences exceed the observed mesh-refinement changes. Do not label the new MITC4 frequencies as the paper's original COMSOL results.

## Optional reconstruction in COMSOL

[PaperModes.java](../optional/comsol/PaperModes.java) creates a new three-dimensional solid, generates a tetrahedral mesh and runs three eigenfrequency studies. It contains model inputs only. No MPH file, previous solution, LiveLink or server session is required. The optional launcher targets Windows with a local COMSOL 6.3 installation, its bundled JDK, the Solid Mechanics interface and access to the CAD kernel. It uses two CPU cores and a separate working directory. The base MATLAB workflow is independent of these components.

From the root of the repository, run the following in MATLAB. Pass the installation folder containing the bin, java and apiplugins directories. Leave out the argument if the COMSOL_ROOT environment variable points to that folder.

    out = reproduce_solid(comsolRoot,'both');
    open(fullfile(out,'table02_comparison.png'))

For just one comparison, select 'table01' or 'table02' in place of 'both'. The optional study rebuilds the same bare mesh and the two load variants in either case. To retrieve only the solid-model numbers as vectors, call the lower-level function.

    addpath(fullfile(pwd,'optional','comsol'))
    [fb,fc,out,fr] = run_comsol_tables(comsolRoot);

The vectors fb, fc and fr are the bare, archived-sign and reciprocal frequencies in Hz. The output directory contains table01_comsol.csv, table02_comsol.csv and local batch logs. Keep those logs private because the solver may record machine-specific details.

### Coupling convention

The first coupled solution follows the archived COMSOL 6.1 model, including its original load convention. The second one changes only the sign of the force on the plate and repeats the study using the same mesh. Four attachment points lie on the top surface at the one-third and two-thirds stations. The solid is fixed on the x = 0 face. The resonator reference is 8.5935 Hz. The COMSOL comparison uses the original constants even when the primary MATLAB configuration changes.

In the Java file the variable Fplate at each point is applied as the z component of the total point load. The global outer-mass equation uses the residual −m₁ω²u + k₁(u − w) + k₂(u − v). The archived plate load is −k₁(u − w). For displacement coordinates with a common positive direction, the plate load from the spring energy above is +k₁(u − w). These signs imply distinct models. The Java path is for tracing the archived numerical comparison. Use the reciprocal formulation in the main MATLAB solver for physical interpretation. Agreement with a printed value alone cannot validate the force convention.

### Observed comparison

A clean run with COMSOL 6.3.0.290 used 320,439 bare-plate and 320,447 coupled degrees of freedom. The archived coupled model used 319,208 degrees of freedom in 6.1. Mesh generation may vary by version. The rebuilt model used quadratic displacement interpolation, automatic mesh size level 2 and a request for 30 eigenfrequencies near 5 Hz.

- For the four lowest bare frequencies, the maximum discrepancy from the printed FEM values was 0.00159 Hz. The fifth frequency was 75.629275 Hz versus the printed 76.949 Hz. The 1.319725 Hz difference remains unresolved. The bare calculation removes the attachments while retaining the four surface points of the rebuilt coupled geometry. The original bare mesh could not be confirmed.
- For the 13 coupled frequencies, the maximum discrepancy from the printed FEM values was 0.00108 Hz. Eleven values agreed to three decimal places.

### Paired sign test

The first coupled frequency was 6.676768 Hz with the archived sign and 6.480453 Hz with the reciprocal sign. The corresponding Fourier result was 6.481700 Hz. Across 13 sorted entries the maximum relative differences from the Fourier solution were 4.3952% and 0.2609%, respectively. The RMS frequency differences were 0.20982 Hz and 0.05553 Hz. These are comparisons by sorted index, without mode-shape tracking. The comparison calls for review of the archived point-load direction and the solver's weak form. The paired calculation does not establish the origin of the bare fifth-mode discrepancy.

The launcher checks the exit code and requires complete, positive and ordered spectra. The local batch console also emitted Java timeout messages during startup and execution. The studies finished, returned code zero and supplied all 31 requested frequencies. The same build and study settings should be checked on the target installation.
