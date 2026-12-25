/**
 * Runner for protocol/test-vectors/conformance-scenarios.json. Links are
 * ideal (no loss, 10 ms delay), topology is given only by link/unlink steps,
 * and every signature is created and verified for real.
 */
import { Simulation } from './sim';

export type ConformanceStep =
  | { op: 'link' | 'unlink'; a: string; b: string }
  | { op: 'send_dm'; from: string; to: string; text: string; id: string; maxHops?: number; ttlMs?: number }
  | { op: 'send_sos'; from: string; id: string; maxHops?: number; ttlMs?: number }
  | { op: 'cancel_sos' | 'forge_cancel_sos'; from: string; sos: string; id: string }
  | { op: 'advance'; ms: number }
  | { op: 'fail' | 'recover'; node: string }
  | { op: 'expect_received' | 'expect_holds'; node: string; id: string; value: boolean }
  | { op: 'expect_state'; id: string; state: string }
  | { op: 'expect_sos_status'; node: string; sos: string; status: string };

export interface ConformanceScenario {
  name: string;
  description: string;
  nodes: string[];
  steps: ConformanceStep[];
}

export interface ConformanceFile {
  version: number;
  description?: string;
  scenarios: ConformanceScenario[];
}

export interface ConformanceResult {
  name: string;
  passed: boolean;
  expectations: number;
  failures: string[];
  sim: Simulation;
}

export function runConformanceScenario(scenario: ConformanceScenario): ConformanceResult {
  const sim = new Simulation({
    seed: `conformance/${scenario.name}`,
    nodeCount: 0,
    autoLinks: false,
    layout: 'none',
    linkDelayMs: 10,
    linkJitterMs: 0,
    lossProbability: 0,
    frameIntervalMs: 1,
    batchDelayMs: 50,
    signatureMode: 'full',
    logLevel: 'verbose',
  });
  const n = scenario.nodes.length;
  scenario.nodes.forEach((label, i) => {
    const a = (2 * Math.PI * i) / n;
    sim.addNode(500 + 300 * Math.cos(a), 350 + 300 * Math.sin(a), label);
  });
  const node = (label: string): number => sim.nodeByLabel(label).index;
  const ids = new Map<string, string>();
  const idOf = (label: string): string => {
    const id = ids.get(label);
    if (!id) throw new Error(`${scenario.name}: unknown message label ${label}`);
    return id;
  };
  const failures: string[] = [];
  let expectations = 0;
  const expectEqual = (index: number, step: ConformanceStep, actual: unknown, expected: unknown): void => {
    expectations++;
    if (actual !== expected) {
      failures.push(`step ${index} ${JSON.stringify(step)}: expected ${String(expected)}, got ${String(actual)}`);
    }
  };

  scenario.steps.forEach((step, index) => {
    switch (step.op) {
      case 'link':
        sim.setManualLink(node(step.a), node(step.b), 'up');
        break;
      case 'unlink':
        sim.setManualLink(node(step.a), node(step.b), null);
        break;
      case 'send_dm': {
        const id = sim.sendDirectMessage(node(step.from), node(step.to), step.text, {
          maxHops: step.maxHops,
          ttlMs: step.ttlMs,
          label: step.id,
        });
        if (!id) throw new Error(`${scenario.name}: send_dm ${step.id} could not be created`);
        ids.set(step.id, id);
        break;
      }
      case 'send_sos': {
        const id = sim.sendSos(node(step.from), { maxHops: step.maxHops, ttlMs: step.ttlMs, label: step.id });
        if (!id) throw new Error(`${scenario.name}: send_sos ${step.id} could not be created`);
        ids.set(step.id, id);
        break;
      }
      case 'cancel_sos':
      case 'forge_cancel_sos': {
        // Both are SOS_CANCEL envelopes correctly signed by `from`; a forged one is
        // simply signed by an identity that is not the author of the SOS.
        const id = sim.cancelSos(node(step.from), idOf(step.sos), step.op === 'cancel_sos' ? 'cancelled' : 'forged', {
          label: step.id,
        });
        if (!id) throw new Error(`${scenario.name}: ${step.op} ${step.id} could not be created`);
        ids.set(step.id, id);
        break;
      }
      case 'advance':
        sim.advance(step.ms);
        break;
      case 'fail':
        sim.failNode(node(step.node));
        break;
      case 'recover':
        sim.recoverNode(node(step.node));
        break;
      case 'expect_received': {
        const index2 = node(step.node);
        const rec = sim.messages.get(idOf(step.id))!;
        if (rec.to !== null) {
          // Direct message: decrypted and shown by the addressed node exactly once (or never).
          const shown = sim.nodes[index2]!.inbox.filter((m) => m.id === rec.id).length;
          expectEqual(index, step, shown, step.value ? 1 : 0);
        } else {
          // Broadcast: accepted and processed exactly once (or never).
          expectEqual(index, step, sim.processedCount(index2, rec.id), step.value ? 1 : 0);
        }
        break;
      }
      case 'expect_holds':
        expectEqual(index, step, sim.holds(node(step.node), idOf(step.id)), step.value);
        break;
      case 'expect_state':
        expectEqual(index, step, sim.messages.get(idOf(step.id))!.state, step.state);
        break;
      case 'expect_sos_status':
        expectEqual(index, step, sim.sosStatus(node(step.node), idOf(step.sos)) ?? 'UNKNOWN', step.status);
        break;
    }
  });
  return { name: scenario.name, passed: failures.length === 0, expectations, failures, sim };
}
