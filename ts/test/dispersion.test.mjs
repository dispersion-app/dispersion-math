import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { normalCdf, probabilityInZone, rankClubs, dispersionFromShots } from "../src/index.mjs";

const vectors = JSON.parse(readFileSync(new URL("../../vectors/parity-vectors.json", import.meta.url), "utf8"));

test("normalCdf matches shared parity vectors", () => {
  for (const v of vectors.normalCdf) {
    assert.ok(Math.abs(normalCdf(v.x) - v.expected) < 1e-5, `mismatch for x=${v.x}`);
  }
});

test("probabilityInZone matches shared parity vectors", () => {
  for (const v of vectors.probabilityInZone) {
    const got = probabilityInZone(v.club, v.scenario, v.shortSideBias);
    assert.ok(Math.abs(got - v.expected) < 1e-4, `${v.name}: got ${got}, expected ${v.expected}`);
  }
});

test("rankClubs favors enough club under short-side penalty", () => {
  const ranked = rankClubs(
    [
      { id: "8i", name: "8 Iron", carryYards: 150, carrySd: 7.5, lateralSd: 9 },
      { id: "7i", name: "7 Iron", carryYards: 162, carrySd: 8.5, lateralSd: 10 },
    ],
    { distanceToTargetYards: 158, safeZoneWidthYards: 28, safeZoneDepthYards: 26 }
  );
  assert.equal(ranked[0].clubId, "7i");
});

test("dispersionFromShots computes unbiased sample stddev", () => {
  const stats = dispersionFromShots([
    { lat: -6, long: -4 },
    { lat: 6, long: 4 },
    { lat: 0, long: 0 },
  ]);
  assert.equal(stats.n, 3);
  assert.equal(stats.longBias, 0);
  assert.equal(stats.latBias, 0);
  assert.ok(Math.abs(stats.carrySd - 4) < 1e-9);
  assert.ok(Math.abs(stats.lateralSd - 6) < 1e-9);
});
