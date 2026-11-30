export interface ClubProfile {
  id: string;
  name: string;
  carryYards: number;
  carrySd: number;
  lateralSd: number;
}

export interface TargetScenario {
  distanceToTargetYards: number;
  safeZoneWidthYards: number;
  safeZoneDepthYards: number;
  aimLateralYards?: number;
}

export interface ClubRanking {
  clubId: string;
  probabilityInZone: number;
  expectedCarry: number;
}

export interface ShotXY {
  lat: number;
  long: number;
}

export interface DispersionStats {
  carrySd: number;
  lateralSd: number;
  longBias: number;
  latBias: number;
  n: number;
}

export function normalCdf(x: number): number;
export function gaussianBand(mean: number, sd: number, lo: number, hi: number): number;
export function probabilityInZone(club: ClubProfile, scenario: TargetScenario, shortSideBias?: number): number;
export function rankClubs(clubs: ClubProfile[], scenario: TargetScenario, shortSideBias?: number): ClubRanking[];
export function dispersionFromShots(shots: ShotXY[]): DispersionStats;
