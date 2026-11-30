<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/dispersion-app/.github/main/assets/banner-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/dispersion-app/.github/main/assets/banner-light.svg" />
    <img alt="Dispersion Math" src="https://raw.githubusercontent.com/dispersion-app/.github/main/assets/banner-dark.svg" width="100%" />
  </picture>
</p>

# `dispersion-math`

Zero-dependency **Swift** and **TypeScript** library for bivariate Gaussian golf shot dispersion, sample standard deviation estimation ($\sigma$), and probability-first club ranking.

Backed by shared cross-language numerical parity vectors (`vectors/parity-vectors.json`) so iOS, macOS, and web calculators agree to $< 10^{-5}$.

## What's Included

* **`normalCdf(x)` & `gaussianBand(mean, sd, lo, hi)`** — Standard normal CDF and bounded band integration.
* **`probabilityInZone(club, scenario, shortSideBias)`** — 2D Gaussian integration over target width/depth with optional short-side exponential decay penalty.
* **`rankClubs(clubs, scenario, shortSideBias)`** — Orders a golf bag by probability-in-zone.
* **`dispersionFromShots(shots)`** — Unbiased sample mean and sample standard deviation ($n - 1$ denominator) for carry & lateral shot logs.

## Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/dispersion-app/dispersion-math.git", from: "0.1.0")
]
```

```swift
import DispersionMath

let club = ClubProfile(id: "7i", name: "7 Iron", carryYards: 162, carrySd: 8.5, lateralSd: 10.0)
let scenario = TargetScenario(distanceToTargetYards: 160, safeZoneWidthYards: 28, safeZoneDepthYards: 26)
let p = DispersionProbability.probabilityInZone(club: club, scenario: scenario)
```

## TypeScript / JavaScript

```ts
import { probabilityInZone, rankClubs, dispersionFromShots } from "./ts/src/index.mjs";
```

## Run Tests

```bash
swift test
node --test ts/test/dispersion.test.mjs
```

## License

MIT — built by [Dispersion](https://dispersion.app).
