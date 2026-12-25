/** Built-in reproducible scenarios, used by the UI, the tests and `npm run scenarios`. */
import { Prng } from './prng';
import { Simulation } from './sim';
import type { SimConfig } from './types';

export interface ScenarioDef {
  id: string;
  name: string;
  description: string;
  durationMs: number;
  config: Partial<SimConfig>;
  /** Schedules the scripted actions on a freshly created simulation. */
  script: (sim: Simulation) => void;
}

/** Picks `count` ordered pairs of distinct nodes from a dedicated PRNG stream. */
function randomPairs(
  sim: Simulation,
  count: number,
  filter?: (a: number, b: number) => boolean,
): Array<[number, number]> {
  const rng = new Prng(sim.config.seed, 'script/pairs');
  const pairs: Array<[number, number]> = [];
  let guard = 0;
  while (pairs.length < count && guard++ < count * 200) {
    const a = rng.int(sim.nodes.length);
    const b = rng.int(sim.nodes.length);
    if (a === b || (filter && !filter(a, b))) continue;
    pairs.push([a, b]);
  }
  return pairs;
}

export const SCENARIOS: ScenarioDef[] = [
  {
    id: 'linear-3',
    name: '3-node linear',
    description:
      'A — B — C. A sends an encrypted message to C through B; C acknowledges; later C raises an SOS and cancels it.',
    durationMs: 12_000,
    config: {
      seed: 'linear-3',
      nodeCount: 3,
      layout: 'line',
      range: 260,
      linkDelayMs: 250,
      signatureMode: 'full',
    },
    script: (sim) => {
      sim.at(1000, (s) => s.sendDirectMessage(0, 2, 'Are you safe?', { label: 'dm-1' }));
      sim.at(4000, (s) => {
        const sos = s.sendSos(2, { category: 2, description: 'Water rising', label: 'sos-1' });
        if (sos) s.at(8000, (s2) => s2.cancelSos(2, sos, 'Rescued', { label: 'cancel-1' }));
      });
    },
  },
  {
    id: 'ring-10',
    name: '10-node ring',
    description:
      'Ten nodes in a cycle. An SOS travels both ways around the ring; every node processes it once and the copies meeting on the far side are rejected as duplicates.',
    durationMs: 15_000,
    config: {
      seed: 'ring-10',
      nodeCount: 10,
      layout: 'ring',
      range: 200,
      linkDelayMs: 250,
      signatureMode: 'full',
    },
    script: (sim) => {
      sim.at(1000, (s) => s.sendSos(0, { category: 1, description: 'Medical help needed', label: 'sos-1' }));
      sim.at(3000, (s) => s.sendDirectMessage(0, 5, 'Message across the ring', { label: 'dm-1' }));
      sim.at(3500, (s) => s.sendDirectMessage(3, 8, 'Second message', { label: 'dm-2' }));
    },
  },
  {
    id: 'random-50',
    name: '50-node random',
    description:
      'Fifty randomly placed, slowly moving devices with 5 % frame loss. Ten direct messages between random pairs and one SOS.',
    durationMs: 60_000,
    config: {
      seed: 'random-50',
      nodeCount: 50,
      layout: 'random',
      range: 200,
      linkDelayMs: 120,
      linkJitterMs: 40,
      lossProbability: 0.05,
      mobility: true,
      mobilitySpeed: 12,
      signatureMode: 'fast',
    },
    script: (sim) => {
      randomPairs(sim, 10).forEach(([a, b], i) => {
        sim.at(3000 + i * 1500, (s) => s.sendDirectMessage(a, b, `message ${i + 1}`, { label: `dm-${i + 1}` }));
      });
      sim.at(6000, (s) => s.sendSos(7, { category: 3, description: 'Trapped', label: 'sos-1' }));
    },
  },
  {
    id: 'partitioned-100',
    name: '100-node partitioned',
    description:
      'A 100-node grid cut in two by a partition. Messages addressed across the cut wait in relay stores (store-and-forward) and are delivered after the partition heals at t = 40 s.',
    durationMs: 90_000,
    config: {
      seed: 'partitioned-100',
      nodeCount: 100,
      areaWidth: 1200,
      areaHeight: 840,
      layout: 'grid',
      range: 150,
      linkDelayMs: 100,
      signatureMode: 'fast',
    },
    script: (sim) => {
      const cut = sim.config.areaWidth / 2;
      const partition = sim.addPartition(cut, 0, cut, sim.config.areaHeight);
      const left = (i: number): boolean => sim.nodes[i]!.x < cut;
      const across = randomPairs(sim, 6, (a, b) => left(a) !== left(b));
      const within = randomPairs(sim, 10, (a, b) => left(a) === left(b)).slice(6);
      across.forEach(([a, b], i) => {
        sim.at(3000 + i * 1000, (s) => s.sendDirectMessage(a, b, `across ${i + 1}`, { label: `across-${i + 1}` }));
      });
      within.forEach(([a, b], i) => {
        sim.at(4000 + i * 1000, (s) => s.sendDirectMessage(a, b, `within ${i + 1}`, { label: `within-${i + 1}` }));
      });
      sim.at(6000, (s) => s.sendSos(0, { category: 2, description: 'Flood rescue', label: 'sos-1' }));
      sim.at(40_000, (s) => s.removePartition(partition));
    },
  },
  {
    id: 'stress-500',
    name: '500-node stress',
    description:
      'Five hundred devices on a jittered grid with 2 % frame loss: forty direct messages between random pairs and three SOS alerts. The grid is about 24 hops across, so some pairs are beyond the 16-hop limit on purpose.',
    durationMs: 120_000,
    config: {
      seed: 'stress-500',
      nodeCount: 500,
      areaWidth: 2500,
      areaHeight: 2000,
      layout: 'grid',
      range: 150,
      linkDelayMs: 80,
      linkJitterMs: 20,
      lossProbability: 0.02,
      signatureMode: 'fast',
      maxLogEntries: 60_000,
    },
    script: (sim) => {
      randomPairs(sim, 40).forEach(([a, b], i) => {
        sim.at(5000 + i * 500, (s) => s.sendDirectMessage(a, b, `stress ${i + 1}`, { label: `dm-${i + 1}` }));
      });
      [12, 260, 487].forEach((n, i) => {
        sim.at(8000 + i * 6000, (s) => s.sendSos(n, { category: 2 + i, description: 'Help', label: `sos-${i + 1}` }));
      });
    },
  },
];

export function scenarioById(id: string): ScenarioDef {
  const def = SCENARIOS.find((s) => s.id === id);
  if (!def) throw new Error(`unknown scenario ${id}`);
  return def;
}

/** Creates the simulation for a scenario with its scripted actions scheduled; nothing has run yet. */
export function createScenario(id: string, overrides: Partial<SimConfig> = {}): Simulation {
  const def = scenarioById(id);
  const sim = new Simulation({ ...def.config, ...overrides });
  def.script(sim);
  return sim;
}

/** Runs a scenario headless to its nominal duration. */
export function runScenario(id: string, overrides: Partial<SimConfig> = {}): Simulation {
  const sim = createScenario(id, overrides);
  sim.runUntil(scenarioById(id).durationMs);
  return sim;
}
