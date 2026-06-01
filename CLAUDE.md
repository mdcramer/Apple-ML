# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a K-Means clustering machine learning implementation written in Apple BASIC for the Apple II+ (1983). The entire program is a single file (`ml.bas`) that generates synthetic 2D data, clusters it and visualizes the result using Apple II+ high-resolution graphics.

## Development Workflow

- **Editor**: Visual Studio Code with the [Applesoft BASIC extension](https://marketplace.visualstudio.com/items?itemName=Applesoft) on Windows 11
- **Emulator**: [AppleWin](https://github.com/AppleWin/AppleWin) — primary development loop; run `ml.bas` here before any hardware transfer
- **Hardware transfer**: [ADTPro](https://adtpro.com/) transfers floppy disk images from the Windows laptop to the physical Apple ][+
- **Version control**: Commits and pushes are handled by the user via GitHub Desktop — do not `git commit` or `git push`

The physical Apple ][+ (a refurbished machine from the user's high school days) is the ultimate target, but AppleWin is used for all iterative testing since ADTPro transfers are slow.

## Running the Code

There is no build step. To run `ml.bas` in AppleWin: load the file and type `RUN`.

The program is self-contained and interactive — it generates data, pauses for a keypress, then runs K-Means and displays a visualization with decision boundaries.

## Architecture

The program is entirely procedural Apple BASIC, organized into GOSUB subroutines by line number range:

| Line Range | Purpose |
|------------|---------|
| 100–300 | Hyperparameter configuration (class count, sample counts, μ, σ, ρ per class) |
| 310–870 | Data generation — bivariate Gaussian sampling with adaptive quota |
| 940–1120 | Graphics: draw Cartesian axes with tick marks |
| 1130–1270 | Graphics: plot data points (class 0 = "+", class 1 = box) |
| 1280–1420 | Random normal sampling — Irwin-Hall approximation (sum of 12 uniforms) |
| 1470–2090 | K-Means: centroid init, distance matrix, assignment, recompute, convergence |
| 2190–2490 | Graphics: draw decision boundaries (perpendicular bisectors between centroids) |

## Key Data Structures

- `GE(class, param)` — generator config: μx0, μx1, σx0, σx1, ρ, √(1-ρ²) per class
- `DS%(sample, col)` — dataset: x0, x1, true class label, predicted class label
- `KM(centroid, val)` — centroid state: μx0, μx1, point count
- `DI(sample, centroid)` — Euclidean distance matrix (squared distances)
- `KO(centroid, val)` — previous centroid positions for convergence detection

## Algorithm Notes

- **Normal sampling**: Irwin-Hall (sum 12 uniforms, shift by −6) rather than Box-Muller — faster on 6502 hardware
- **Convergence criterion**: sum of squared centroid displacement < 0.01
- **Graphics resolution**: 280×160 pixels (Apple II+ HGR mode); coordinates are integer-cast (`X0%`, `X1%`) but internal calculations use floating point
- **Class count**: Hardcoded to 2 (`KN% = 2`). Extending to more classes requires updating centroid init and boundary-drawing subroutines
- **LOMEM**: Set to `0x4000` to reserve space for the HGR page
