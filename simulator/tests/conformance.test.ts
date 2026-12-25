import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { runConformanceScenario, type ConformanceFile } from '../src/engine';

const file = JSON.parse(
  readFileSync(resolve(import.meta.dirname, '../../protocol/test-vectors/conformance-scenarios.json'), 'utf8'),
) as ConformanceFile;

describe('shared conformance scenarios', () => {
  it('file has the expected shape', () => {
    expect(file.version).toBe(1);
    expect(file.scenarios.length).toBeGreaterThanOrEqual(12);
    const names = file.scenarios.map((s) => s.name);
    expect(new Set(names).size).toBe(names.length);
    const ops = new Set(file.scenarios.flatMap((s) => s.steps.map((st) => st.op)));
    for (const op of [
      'link',
      'unlink',
      'send_dm',
      'send_sos',
      'cancel_sos',
      'forge_cancel_sos',
      'advance',
      'fail',
      'recover',
      'expect_received',
      'expect_state',
      'expect_holds',
      'expect_sos_status',
    ]) {
      expect(ops.has(op as never), op).toBe(true);
    }
  });

  it.each(file.scenarios.map((s) => [s.name, s] as const))('%s', (_name, scenario) => {
    const result = runConformanceScenario(scenario);
    expect(result.failures).toEqual([]);
    expect(result.expectations).toBeGreaterThan(0);
    // No node ever processes the same message twice.
    for (const node of result.sim.nodes) {
      for (const count of node.processed.values()) expect(count).toBe(1);
    }
  });
});
