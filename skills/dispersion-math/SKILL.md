---
name: dispersion-math
description: Use, verify, or extend dispersion-math — the zero-dependency Swift and TypeScript bivariate Gaussian golf shot dispersion, sample standard deviation, and probability-first club ranking library backed by cross-language parity vectors (dispersion-app/dispersion-math).
---

# `dispersion-math` (`dispersion-app/dispersion-math`)

Zero-dependency **Swift** and **TypeScript** library (`MIT`) for bivariate Gaussian golf shot dispersion, unbiased sample standard deviation estimation, and probability-first club ranking — guaranteed to agree across iOS, macOS, and web to `< 1e-5` via shared parity vectors.

## Core API Surface

- `normalCdf(x)` / `gaussianBand(mean, sd, lo, hi)` — Standard normal CDF and bounded 1D Gaussian band integration
- `probabilityInZone(club, scenario, shortSideBias)` — 2D Gaussian integration over target width/depth with optional short-side exponential decay penalty
- `rankClubs(clubs, scenario, shortSideBias)` — Ranks a bag of `ClubProfile` entries by probability-in-zone
- `dispersionFromShots(shots)` — Unbiased sample mean and sample standard deviation (`n - 1` denominator) for carry & lateral shot logs

## Source & Parity Layout

- Swift Package Manager implementation under `Sources/` & `Tests/`
- TypeScript/ESM implementation under `ts/src/index.mjs` & `ts/test/dispersion.test.mjs`
- Canonical cross-language test vectors in `vectors/parity-vectors.json`

## Verified Test Commands

```bash
swift test
node --test ts/test/dispersion.test.mjs
```

## Change Invariants

1. **Cross-language parity is mandatory:** Any formula change or new mathematical helper MUST be implemented identically in both Swift and TypeScript and backed by new test cases in `vectors/parity-vectors.json` with tolerance `< 1e-5`.
2. **Zero external runtime dependencies:** Keep both the Swift package and TypeScript module strictly dependency-free.
3. **Numerical stability:** Guard edge cases (`sd <= 0`, `shots.length < 2`, extreme z-scores, NaN/Inf inputs) deterministically in both languages.
