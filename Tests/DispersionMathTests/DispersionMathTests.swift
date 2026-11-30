import Foundation
import XCTest
@testable import DispersionMath

final class DispersionMathTests: XCTestCase {
    func testNormalCdfAndBands() {
        XCTAssertEqual(DispersionProbability.normalCdf(0.0), 0.5, accuracy: 1e-6)
        XCTAssertEqual(DispersionProbability.normalCdf(1.0), 0.84134475, accuracy: 1e-5)
        XCTAssertEqual(DispersionProbability.normalCdf(-1.96), 0.02499790, accuracy: 1e-5)
        XCTAssertEqual(DispersionProbability.gaussianBand(mean: 0, sd: 1, lo: -1, hi: 1), 0.682689, accuracy: 1e-5)
    }

    func testTakeMoreClubWinsShortSidePenalty() {
        let seven = ClubProfile(id: "7i", name: "7 Iron", carryYards: 162, carrySd: 8.5, lateralSd: 10.0)
        let eight = ClubProfile(id: "8i", name: "8 Iron", carryYards: 150, carrySd: 7.5, lateralSd: 9.0)
        let scenario = TargetScenario(distanceToTargetYards: 158, safeZoneWidthYards: 28, safeZoneDepthYards: 26)
        let ranked = DispersionProbability.rankClubs([eight, seven], scenario: scenario)
        XCTAssertEqual(ranked.first?.clubId, "7i")
        XCTAssertGreaterThan(ranked[0].probabilityInZone, ranked[1].probabilityInZone)

        // Exact cross-language parity with vectors/parity-vectors.json
        let s160 = TargetScenario(distanceToTargetYards: 160, safeZoneWidthYards: 28, safeZoneDepthYards: 26)
        let p7 = DispersionProbability.probabilityInZone(
            club: ClubProfile(id: "7i", name: "7 Iron", carryYards: 160, carrySd: 8, lateralSd: 10),
            scenario: s160,
            shortSideBias: 0.08
        )
        let p8 = DispersionProbability.probabilityInZone(
            club: ClubProfile(id: "8i", name: "8 Iron", carryYards: 150, carrySd: 7.5, lateralSd: 9),
            scenario: s160,
            shortSideBias: 0.08
        )
        XCTAssertEqual(p7, 0.751148, accuracy: 1e-5)
        XCTAssertEqual(p8, 0.258787, accuracy: 1e-5)
    }

    func testDispersionFromShots() {
        let shots = [
            ShotXY(lat: -6, long: -4),
            ShotXY(lat: 6, long: 4),
            ShotXY(lat: 0, long: 0),
            ShotXY(lat: 4, long: -2),
            ShotXY(lat: -4, long: 2)
        ]
        let stats = DispersionSigma.dispersionFromShots(shots)
        XCTAssertEqual(stats.n, 5)
        XCTAssertEqual(stats.longBias, 0, accuracy: 1e-9)
        XCTAssertEqual(stats.latBias, 0, accuracy: 1e-9)
        XCTAssertGreaterThan(stats.lateralSd, stats.carrySd)
    }
}
