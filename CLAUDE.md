# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a K-Means clustering machine learning implementation written in Applesoft BASIC for the Apple II+ (1983). The program generates synthetic 2D data from bivariate Gaussian distributions, clusters it using K-Means, and visualizes the results with decision boundaries in Apple II+ high-resolution graphics.

## Development Workflow

- **Editor**: Visual Studio Code with the [Applesoft BASIC extension](https://marketplace.visualstudio.com/items?itemName=Applesoft) on Windows 11
- **Emulator**: [AppleWin](https://github.com/AppleWin/AppleWin) — primary development loop; test programs here before hardware transfer; to get the code into the emulator, copy all the code from Visual Studio and then `Shift + Insert` to paste into the emulator.
- **Hardware transfer**: [ADTPro](https://adtpro.com/) transfers floppy disk images from Windows laptop to the physical Apple ]\[+
- **Version control**: Commits and pushes handled by user via GitHub Desktop — do not `git commit` or `git push`

The physical Apple ]\[+ (a refurbished machine from the user's high school days) is the ultimate target, but AppleWin is used for all iterative testing since ADTPro transfers are slow.

## Architecture & Program Structure

The project uses **program chaining** to work around a 6KB BASIC program space constraint. This constraint exists because the Apple II's hi-res graphics (HGR) occupies addresses $2000–$3FFF to maintain compatibility with 16K machines from 1977; this leaves only $0800–$1FFF for BASIC program text. The solution: split the work across two independent programs that communicate via a disk-resident data file.

**Memory Configuration**
- **LOMEM**: 16384 ($4000) — protects HGR page 1 ($2000–$3FFF)
- **HIMEM**: 49152 ($C000) — prevents variables from spilling into DOS/I/O space
- **Graphics**: HGR (mixed mode) — 280×160 visible pixels + 4-line text window at bottom
- Available for program + variables: ~$0800–$3FFF (~14KB)

### Three-File Structure

1. **`k-means.bas`** — Main clustering engine
   - Checks for DATA file on disk; runs GENERATE if missing (via ONERR at line 1770)
   - Loads dataset from DATA
   - Executes multiple K-Means iterations (default NI% = 5)
   - Displays results: clustering visualization + iteration summary
   - Flow: DATA check → (optionally RUN GENERATE) → load DATA → cluster → visualize

2. **`generate.bas`** — Data generation and preprocessing
   - Hardcoded hyperparameters (class count, sample counts, μ/σ/ρ per class) at lines 140–350
   - Adaptive-quota sampling from bivariate Gaussians (lines 500–730)
   - Saves dataset to DATA file (lines 1240–1380)
   - RUNs k-means.bas to begin clustering (line 110)
   - Can also be run standalone to regenerate data

3. **`Box-Muller vs Irwin-Hall.bas`** — Benchmarking utility (not part of main flow)
   - Compares execution speed of two normal RNG methods
   - Benchmarked on both AppleWin and hardware: Box-Muller ≈ Irwin-Hall performance
   - Used during algorithm selection; not invoked by main workflow

### K-Means Implementation (k-means.bas)

**Organization** (by line number range):
- **90–1080**: K-Means algorithm (init, assign, recompute, convergence detection, boundary drawing)
- **1310–1490**: Graphics: draw axes with tick marks
- **1500–1670**: Graphics: draw sample points (+ for class 0, box for class 1)
- **770–1110**: Graphics: draw decision boundaries (perpendicular bisectors, clipped to window)
- **1120–1300**: Multiple K-Means runs loop (configurable via NI%, results aggregation)
- **1680–1930**: Load data from disk (with ONERR handler for regeneration)

**Key Data Structures**
- `NS%` — total sample count (discovered from data file)
- `KN%` — number of clusters (inferred from data)
- `DS%(sample, 0–3)` — dataset: x0, x1, true class, predicted class
- `KM(centroid, 0–2)` — centroid state: μx0, μx1, point count
- `KO(centroid, 0–1)` — previous centroid positions (for convergence detection)
- `DI(sample, centroid)` — distance matrix (squared Euclidean distances)
- `P(2, 0–1)` — scratch float array for line-clipping geometry
- `IT(run, 0–2)` — results per run: accuracy, iterations, max accuracy across runs

### Data Generation (generate.bas)

**Organization**:
- **130–360**: Hyperparameter configuration (mean, std dev, correlation per class)
- **500–730**: Main sampling loop (adaptive quota to ensure balanced classes)
- **1160–1230**: Box-Muller transform for standard normal sampling
- **1240–1380**: Save dataset to DATA file

**Key Data Structures**
- `GE(class, 0–5)` — generator config: μx0, μx1, σx0, σx1, ρ, √(1–ρ²) per class
- `DS%(sample, 0–2)` — dataset being built: x0, x1, true class label
- `KN%(class)` — sample count per class
- `RK%(class)` — remaining quota per class (for adaptive sampling)

**Dataset File Format** (DATA)
Text file with structure:
```
NS          (total sample count)
x0 x1 y     (sample 0: x0, x1, true class label)
x0 x1 y     (sample 1)
...
```

## Runtime Behavior & Error Handling

**Program Flow**
1. User types `RUN K-MEANS` in AppleWin
2. k-means.bas executes: ONERR catches missing DATA file (line 1770)
   - If DATA missing → RUN GENERATE
   - generate.bas creates DATA and RUNs K-MEANS back
   - If DATA exists → continue to line 1700 (load)
3. Load DATA from disk; disable error handler (POKE 216,0 at line 1955)
4. Run K-Means NI% times, visualizing each iteration
5. Print summary table of results

**Known Vulnerabilities & Fixes** (as of June 17)
- **Empty cluster crash** (line 665): If random init seeds a centroid with zero assignments, division at 670/680 throws ?DIVISION BY ZERO. Guard: skip update if count is zero, hold previous centroid position
- **Boundary window clipping** (lines 950, 970, 1000, 1030): Single-inequality guards allowed coordinates just outside the window (-10 to 0 range) to slip through. Fix: use symmetric product of FN calls (e.g., `FN V(P-10) * FN V(P+10)`) to test the 2D clip rectangle corners
- **Box-Muller LOG(0)** (generate.bas line 1170): RND(1) can return exactly 0, causing LOG(0) crash. Fix: use `U1 = 1 - RND(1)` to force (0, 1] range
- **ONERR handler persistence**: ONERR global until explicitly disarmed; any runtime error during K-Means would vector back to GENERATE. Fixed by POKE 216,0 after successful data load

**Graphics Bounds**
- Legal HPLOT range: X ∈ [0, 279], Y ∈ [0, 191] (full HGR1 bitmap)
- Visible in mixed mode: X ∈ [0, 279], Y ∈ [0, 159] (top 160 rows)
- Decision boundary clip window: X ∈ [10, 269], Y ∈ [10, 149] (inset from edges to avoid axes)
- Sample markers (± 3×3 pixels): safe if center in X ∈ [1, 278], Y ∈ [1, 158]

## Algorithm Notes

- **Normal sampling**: Box-Muller transform produces mathematically exact standard normal variates. Benchmarked as equivalent to Irwin-Hall on 6502 hardware, with superior mathematical properties
- **Convergence criterion**: sum of squared centroid displacements < 0.01
- **Coordinate system**: Data generated and stored as (x0, y) with y ∈ ℝ; rendered on-screen as (x0_pixel, 159 – y_pixel) to flip y-axis to bottom-left origin
- **Class count**: Hardcoded to 2 (KN% = 2). Extending requires updating centroid init (lines 180–250) and boundary drawing (lines 250–270)
- **Multiple runs**: K-Means executes NI% times per session (default 5) from random initializations, allowing observation of convergence variation and accuracy instability across runs
