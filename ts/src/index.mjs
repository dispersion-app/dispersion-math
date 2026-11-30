export function normalCdf(x) {
  const t = 1 / (1 + 0.2316419 * Math.abs(x));
  const d = 0.3989422804014327 * Math.exp(-(x * x) / 2);
  let p =
    d *
    t *
    (0.31938153 +
      t *
        (-0.356563782 +
          t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))));
  if (x > 0) p = 1 - p;
  return p;
}

export function gaussianBand(mean, sd, lo, hi) {
  if (sd <= 0) {
    return mean >= lo && mean <= hi ? 1 : 0;
  }
  const z1 = (lo - mean) / sd;
  const z2 = (hi - mean) / sd;
  return Math.max(0, normalCdf(z2) - normalCdf(z1));
}

export function probabilityInZone(club, scenario, shortSideBias = 0.08) {
  const longLo = -scenario.safeZoneDepthYards / 2;
  const longHi = scenario.safeZoneDepthYards / 2;
  const latLo = -scenario.safeZoneWidthYards / 2;
  const latHi = scenario.safeZoneWidthYards / 2;

  const meanLong = club.carryYards - scenario.distanceToTargetYards;
  const meanLat = scenario.aimLateralYards ?? 0;

  const pLong = gaussianBand(meanLong, club.carrySd, longLo, longHi);
  const pLat = gaussianBand(meanLat, club.lateralSd, latLo, latHi);
  let p = pLong * pLat;

  if (meanLong < 0 && shortSideBias > 0) {
    p *= Math.exp(-shortSideBias * Math.abs(meanLong));
  }
  return p;
}

export function rankClubs(clubs, scenario, shortSideBias = 0.08) {
  return clubs
    .map((club) => ({
      clubId: club.id,
      probabilityInZone: probabilityInZone(club, scenario, shortSideBias),
      expectedCarry: club.carryYards,
    }))
    .sort((a, b) => b.probabilityInZone - a.probabilityInZone);
}

export function dispersionFromShots(shots) {
  const n = shots.length;
  if (n < 1) {
    return { carrySd: 0, lateralSd: 0, longBias: 0, latBias: 0, n: 0 };
  }
  const meanLong = shots.reduce((a, s) => a + s.long, 0) / n;
  const meanLat = shots.reduce((a, s) => a + s.lat, 0) / n;
  if (n < 2) {
    return { carrySd: 0, lateralSd: 0, longBias: meanLong, latBias: meanLat, n };
  }
  let ssLong = 0;
  let ssLat = 0;
  for (const s of shots) {
    ssLong += (s.long - meanLong) ** 2;
    ssLat += (s.lat - meanLat) ** 2;
  }
  return {
    carrySd: Math.sqrt(ssLong / (n - 1)),
    lateralSd: Math.sqrt(ssLat / (n - 1)),
    longBias: meanLong,
    latBias: meanLat,
    n,
  };
}
