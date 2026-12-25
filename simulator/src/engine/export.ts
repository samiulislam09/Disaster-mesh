/** Stable, JSON-serialisable export of a run. Contains no wall-clock data, so equal runs export equal bytes. */
import { PRIORITY_NAMES } from '../protocol';
import type { Simulation } from './sim';
import type { LogEntry, Metrics, SimConfig } from './types';

export const DISCLAIMER =
  'This is a model of DMP v1 protocol and routing behaviour, not a measurement of real Bluetooth/Wi-Fi performance. Delay, range and loss are parameters chosen by the user.';

export interface ExportedMessage {
  id: string;
  label: string;
  type: string;
  from: string;
  to: string | null;
  createdAtMs: number;
  expiresAtMs: number;
  priority: string;
  maxHops: number;
  sizeBytes: number;
  state: string | null;
  delivered: boolean;
  deliveredAtMs: number | null;
  latencyMs: number | null;
  deliveryHops: number | null;
  ackedAtMs: number | null;
  readAtMs: number | null;
  nodesReached: number;
  forwarders: number;
  confirmedTransfers: number;
  duplicatesRejected: number;
  framesLost: number;
  generatedByProtocol: boolean;
  refs: string[];
}

export interface ExportedRun {
  format: 'disastermesh-simulator-export/1';
  disclaimer: string;
  seed: string;
  scenario: string | null;
  config: SimConfig;
  simulatedTimeMs: number;
  metrics: Metrics;
  nodes: Array<{
    index: number;
    label: string;
    deviceId: string;
    x: number;
    y: number;
    failed: boolean;
    storageLimit: number;
    storeSize: number;
    inventorySize: number;
    counters: Record<string, number>;
  }>;
  links: Array<{ a: string; b: string; authenticated: boolean }>;
  messages: ExportedMessage[];
  log: LogEntry[];
  logEntriesDropped: number;
}

const round2 = (v: number): number => Math.round(v * 100) / 100;

export function exportRun(sim: Simulation, scenario: string | null = null): ExportedRun {
  return {
    format: 'disastermesh-simulator-export/1',
    disclaimer: DISCLAIMER,
    seed: sim.config.seed,
    scenario,
    config: { ...sim.config },
    simulatedTimeMs: sim.now,
    metrics: sim.metrics(),
    nodes: sim.nodes.map((n) => ({
      index: n.index,
      label: n.label,
      deviceId: n.identity.deviceIdHex,
      x: round2(n.x),
      y: round2(n.y),
      failed: n.failed,
      storageLimit: n.storageLimit,
      storeSize: n.store.size,
      inventorySize: n.inventory.size,
      counters: { ...n.counters },
    })),
    links: sim.linkList().map((l) => ({
      a: sim.nodes[l.a]!.label,
      b: sim.nodes[l.b]!.label,
      authenticated: l.authenticated,
    })),
    messages: sim.messageOrder.map((id) => {
      const r = sim.messages.get(id)!;
      return {
        id: r.id,
        label: r.label,
        type: r.typeName,
        from: sim.nodes[r.from]!.label,
        to: r.to === null ? null : sim.nodes[r.to]!.label,
        createdAtMs: r.createdAt,
        expiresAtMs: r.expiresAt,
        priority: PRIORITY_NAMES[r.priority] ?? String(r.priority),
        maxHops: r.maxHops,
        sizeBytes: r.size,
        state: r.state,
        delivered: r.deliveredAt !== null,
        deliveredAtMs: r.deliveredAt,
        latencyMs: r.deliveredAt === null ? null : r.deliveredAt - r.createdAt,
        deliveryHops: r.deliveryHops,
        ackedAtMs: r.ackedAt,
        readAtMs: r.readAt,
        nodesReached: r.received.size,
        forwarders: r.forwarders.size,
        confirmedTransfers: r.transfers,
        duplicatesRejected: r.duplicates,
        framesLost: r.framesLost,
        generatedByProtocol: r.system,
        refs: r.refs,
      };
    }),
    log: sim.log,
    logEntriesDropped: sim.logDropped,
  };
}

export function exportJson(sim: Simulation, scenario: string | null = null): string {
  return JSON.stringify(exportRun(sim, scenario), null, 2);
}
