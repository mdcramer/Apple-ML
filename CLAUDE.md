# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a K-Means clustering machine learning implementation written in Apple BASIC for the Apple II+ (1983). The entire program is a single file (`ml.bas`) that generates synthetic 2D data, clusters it and visualizes the result using Apple II+ high-resolution graphics.

## Development Workflow

- **Editor**: Visual Studio Code with the [Applesoft BASIC extension](https://marketplace.visualstudio.com/items?itemName=Applesoft) on Windows 11
- **Emulator**: [AppleWin](https://github.com/AppleWin/AppleWin) — primary development loop; run `ml.bas` here before any hardware transfer
- **Hardware transfer**: [ADTPro](https://adtpro.com/) transfers floppy disk images from the Windows laptop to the physical Apple ]\[+
- **Version control**: Commits and pushes are handled by the user via GitHub Desktop — do not `git commit` or `git push`

The physical Apple ]\[+ (a refurbished machine from the user's high school days) is the ultimate target, but AppleWin is used for all iterative testing since ADTPro transfers are slow.

## Running the Code

There is no build step. To run `ml.bas` in AppleWin: load the file and type `RUN`.

The program is self-contained — it generates synthetic 2D data, then runs K-Means clustering multiple times (default 5 runs) to analyze algorithm behavior. Each run displays the clustering result with decision boundaries.

## Architecture

The program is entirely procedural Apple BASIC, organized into GOSUB subroutines by line number range:

| Line Range | Purpose |
|:----------:|---------|
| 50–270 | Hyperparameter configuration (class count, sample counts, μ, σ, ρ per class) |
| 280–830 | Data generation — bivariate Gaussian sampling with adaptive quota |
| 900–1080 | Graphics: draw Cartesian axes with tick marks |
| 1090–1230 | Graphics: plot data points (class 0 = "+", class 1 = box) |
| 1240–1310 | Random normal sampling — Box-Muller transform |
| 1320–2020 | K-Means: centroid init, distance matrix, assignment, recompute, convergence |
| 2040–2100 | Graphics: draw sample points |
| 2110–2410 | Graphics: draw decision boundaries (perpendicular bisectors between centroids) |
| 2420–2600 | Multiple K-Means runs (configurable iteration count, results aggregation) |

## Key Data Structures

- `GE(class, param)` — generator config: μ_x0, μ_x1, σ_x0, σ_x1, ρ, √(1-ρ²) per class
- `DS%(sample, col)` — dataset: x0, x1, true class label, predicted class label
- `KM(centroid, val)` — centroid state: μx0, μx1, point count
- `DI(sample, centroid)` — Euclidean distance matrix (squared distances)
- `KO(centroid, val)` — previous centroid positions for convergence detection

## Algorithm Notes

- **Normal sampling**: Box-Muller transform (mathematically exact standard normal variables). Performance is equivalent to Irwin-Hall on 6502 hardware, with superior mathematical properties.
- **Memory constraints**: Irwin-Hall subroutine removed and comments trimmed to maximize available RAM. LOMEM set to `0x4000` to reserve HGR graphics page.
- **Convergence criterion**: sum of squared centroid displacement < 0.01
- **Graphics resolution**: 280×160 pixels (Apple II+ HGR mode); coordinates are integer-cast (`X0%`, `X1%`) but internal calculations use floating point
- **Multiple runs**: K-Means executes multiple times per session (configurable via `NI` at line 2430) to analyze convergence behavior across random initializations
- **Class count**: Hardcoded to 2 (`KN% = 2`). Extending to more classes requires updating centroid init and boundary-drawing subroutines
