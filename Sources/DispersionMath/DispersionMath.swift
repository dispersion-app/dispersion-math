import Foundation

public struct ClubProfile: Hashable, Sendable, Codable {
    public var id: String
    public var name: String
    public var carryYards: Double
    public var carrySd: Double
    public var lateralSd: Double

    public init(id: String, name: String, carryYards: Double, carrySd: Double, lateralSd: Double) {
        self.id = id
        self.name = name
        self.carryYards = carryYards
        self.carrySd = carrySd
        self.lateralSd = lateralSd
    }
}

public struct TargetScenario: Hashable, Sendable, Codable {
    public var distanceToTargetYards: Double
    public var safeZoneWidthYards: Double
    public var safeZoneDepthYards: Double
    public var aimLateralYards: Double

    public init(
        distanceToTargetYards: Double,
        safeZoneWidthYards: Double,
        safeZoneDepthYards: Double,
        aimLateralYards: Double = 0
    ) {
        self.distanceToTargetYards = distanceToTargetYards
        self.safeZoneWidthYards = safeZoneWidthYards
        self.safeZoneDepthYards = safeZoneDepthYards
        self.aimLateralYards = aimLateralYards
    }
}

public struct ClubRanking: Hashable, Sendable, Codable {
    public var clubId: String
    public var probabilityInZone: Double
    public var expectedCarry: Double
}

public struct ShotXY: Hashable, Sendable, Codable {
    public var lat: Double
    public var long: Double

    public init(lat: Double, long: Double) {
        self.lat = lat
        self.long = long
    }
}

public struct DispersionStats: Hashable, Sendable, Codable {
    public var carrySd: Double
    public var lateralSd: Double
    public var longBias: Double
    public var latBias: Double
    public var n: Int

    public static let empty = DispersionStats(carrySd: 0, lateralSd: 0, longBias: 0, latBias: 0, n: 0)
}

public enum DispersionProbability {
    /// Standard normal CDF approximation (Abramowitz & Stegun 7.1.26 via erf).
    public static func normalCdf(_ x: Double) -> Double {
        let a1 = 0.254829592
        let a2 = -0.284496736
        let a3 = 1.421413741
        let a4 = -1.453152027
        let a5 = 1.061405429
        let p = 0.3275911

        let sign: Double = x < 0 ? -1 : 1
        let absX = abs(x) / sqrt(2.0)
        let t = 1.0 / (1.0 + p * absX)
        let y = 1.0 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * exp(-absX * absX)
        return 0.5 * (1.0 + sign * y)
    }

    /// Probability that a 1D Gaussian with mean `mean` and stddev `sd` falls within `[lo, hi]`.
    public static func gaussianBand(mean: Double, sd: Double, lo: Double, hi: Double) -> Double {
        guard sd > 0 else { return mean >= lo && mean <= hi ? 1 : 0 }
        return max(0, normalCdf((hi - mean) / sd) - normalCdf((lo - mean) / sd))
    }

    /// Probability the shot lands inside the target safe zone, applying an optional short-side decay penalty.
    public static func probabilityInZone(
        club: ClubProfile,
        scenario: TargetScenario,
        shortSideBias: Double = 0.08
    ) -> Double {
        let longLo = -scenario.safeZoneDepthYards / 2.0
        let longHi = scenario.safeZoneDepthYards / 2.0
        let latLo = -scenario.safeZoneWidthYards / 2.0
        let latHi = scenario.safeZoneWidthYards / 2.0

        let meanLong = club.carryYards - scenario.distanceToTargetYards
        let meanLat = scenario.aimLateralYards

        let pLong = gaussianBand(mean: meanLong, sd: club.carrySd, lo: longLo, hi: longHi)
        let pLat = gaussianBand(mean: meanLat, sd: club.lateralSd, lo: latLo, hi: latHi)
        var p = pLong * pLat

        if meanLong < 0 && shortSideBias > 0 {
            p *= exp(-shortSideBias * abs(meanLong))
        }
        return p
    }

    /// Ranks clubs in descending order of probability-in-zone.
    public static func rankClubs(
        _ clubs: [ClubProfile],
        scenario: TargetScenario,
        shortSideBias: Double = 0.08
    ) -> [ClubRanking] {
        clubs.map { club in
            ClubRanking(
                clubId: club.id,
                probabilityInZone: probabilityInZone(club: club, scenario: scenario, shortSideBias: shortSideBias),
                expectedCarry: club.carryYards
            )
        }
        .sorted { $0.probabilityInZone > $1.probabilityInZone }
    }
}

public enum DispersionSigma {
    /// Sample mean and unbiased sample standard deviation (`n - 1` denominator).
    public static func dispersionFromShots(_ shots: [ShotXY]) -> DispersionStats {
        let n = shots.count
        guard n >= 1 else { return .empty }
        let meanLong = shots.reduce(0.0) { $0 + $1.long } / Double(n)
        let meanLat = shots.reduce(0.0) { $0 + $1.lat } / Double(n)
        guard n >= 2 else {
            return DispersionStats(carrySd: 0, lateralSd: 0, longBias: meanLong, latBias: meanLat, n: n)
        }
        var ssLong = 0.0
        var ssLat = 0.0
        for s in shots {
            let dl = s.long - meanLong
            let dx = s.lat - meanLat
            ssLong += dl * dl
            ssLat += dx * dx
        }
        return DispersionStats(
            carrySd: sqrt(ssLong / Double(n - 1)),
            lateralSd: sqrt(ssLat / Double(n - 1)),
            longBias: meanLong,
            latBias: meanLat,
            n: n
        )
    }
}
