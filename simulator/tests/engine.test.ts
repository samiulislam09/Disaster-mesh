import { describe, expect, it } from 'vitest';
import {
  SCENARIOS,
  Simulation,
  createScenario,
  exportJson,
  exportRun,
  runConformanceScenario,
  runScenario,
  scenarioById,
  type SimConfig,
} from '../src/engine';
import {
  BROADCAST_RECIPIENT,
  MessageType,
  encodeFrame,
  encodePublicBroadcast,
  signEnvelope,
  type EnvelopeFields,
} from '../src/protocol';

/** A network with explicit links only (no range-based links), ideal unless configured otherwise. */
function net(labels: string[], links: Array<[string, string]>, cfg: Partial<SimConfig> = {}): Simulation {
  const sim = new Simulation({
    seed: 'engine-test',
    nodeCount: 0,
    autoLinks: false,
    layout: 'none',
    linkDelayMs: 10,
    frameIntervalMs: 1,
    batchDelayMs: 50,
    ...cfg,
  });
  labels.forEach((l, i) => sim.addNode(100 * i, 0, l));
  for (const [a, b] of links) sim.setManualLink(sim.nodeByLabel(a).index, sim.nodeByLabel(b).index, 'up');
  return sim;
}
const idx = (sim: Simulation, label: string): number => sim.nodeByLabel(label).index;
const acceptedOrder = (sim: Simulation, label: string): string[] =>
  sim.log.filter((e) => e.kind === 'accept' && e.node === idx(sim, label)).map((e) => e.msg!);

function broadcastFrame(sim: Simulation, author: string, over: Partial<EnvelopeFields> = {}, hop = 0): Uint8Array {
  const node = sim.nodeByLabel(author);
  const createdAt = sim.wall(node);
  const env = signEnvelope(
    {
      version: 1,
      messageType: MessageType.PUBLIC_BROADCAST,
      priority: 1,
      maxHops: 8,
      createdAt,
      expiresAt: createdAt + 3_600_000,
      senderKey: node.identity.edPub,
      recipientId: BROADCAST_RECIPIENT,
      nonce: Uint8Array.of(1, 2, 3, 4, 5, 6, 7, 8),
      payload: encodePublicBroadcast({ senderName: author, text: 'injected' }),
      ...over,
    },
    node.identity.edSeed,
  );
  return encodeFrame({ type: 'ENVELOPE', hopCount: hop, ageSeconds: 0, envelope: env.encoded });
}

describe('determinism', () => {
  it('same seed, config and actions give a byte-identical export', () => {
    const a = exportJson(runScenario('random-50'), 'random-50');
    const b = exportJson(runScenario('random-50'), 'random-50');
    expect(a).toBe(b);
    expect(a.length).toBeGreaterThan(10_000);
  });

  it('a different seed gives a different run', () => {
    const a = exportRun(runScenario('ring-10'));
    const b = exportRun(runScenario('ring-10', { seed: 'another-seed' }));
    expect(a.nodes.map((n) => n.deviceId)).not.toEqual(b.nodes.map((n) => n.deviceId));
    expect(a.messages.map((m) => m.id)).not.toEqual(b.messages.map((m) => m.id));
  });

  it('interactive pacing (yielding and stepping) does not change the result', () => {
    const whole = runScenario('ring-10');
    const paced = createScenario('ring-10');
    let calls = 0;
    while (!paced.runUntil(scenarioById('ring-10').durationMs, () => ++calls % 2 === 0)) paced.step();
    expect(exportJson(paced)).toBe(exportJson(whole));
  });

  it('fractional time targets (as produced by an animation loop) keep the clock in whole milliseconds', () => {
    const sim = createScenario('linear-3');
    for (let t = 0; t < 6000; t += 16.667) sim.runUntil(t);
    expect(Number.isInteger(sim.now)).toBe(true);
    expect(sim.sendDirectMessage(2, 0, 'sent at a fractional frame time')).not.toBeNull();
    sim.runUntil(12000.5);
    expect(
      exportRun(sim)
        .messages.filter((m) => m.type === 'DIRECT_MESSAGE')
        .every((m) => m.state === 'DELIVERED'),
    ).toBe(true);
  });

  it('fast signature mode changes cost, not outcomes', () => {
    const full = exportRun(runScenario('ring-10', { signatureMode: 'full' }));
    const fast = exportRun(runScenario('ring-10', { signatureMode: 'fast' }));
    const strip = (r: typeof full) => r.messages.map((m) => ({ ...m, id: '' }));
    expect(strip(fast)).toEqual(strip(full));
    expect(fast.metrics.bytesSent).toBe(full.metrics.bytesSent);
    expect(fast.metrics.forwardingOperations).toBe(full.metrics.forwardingOperations);
    expect(full.metrics.placeholderSignatures).toBe(0);
    expect(full.metrics.verificationCacheHits).toBe(0);
    expect(fast.metrics.placeholderSignatures).toBeGreaterThan(0);
    expect(fast.metrics.signaturesVerified).toBeLessThan(full.metrics.signaturesVerified);
  });
});

describe('named scenarios (headless)', () => {
  it('3-node linear: delivery through the relay, ack, SOS and cancel', () => {
    const sim = runScenario('linear-3');
    const out = exportRun(sim);
    const dm = out.messages.find((m) => m.label === 'dm-1')!;
    expect(dm.state).toBe('DELIVERED');
    expect(dm.deliveryHops).toBe(1);
    expect(dm.latencyMs).toBeGreaterThan(0);
    const sos = out.messages.find((m) => m.label === 'sos-1')!;
    expect(sos.nodesReached).toBe(2);
    for (const n of [0, 1, 2]) expect(sim.sosStatus(n, sos.id)).toBe('CANCELLED');
    expect(sim.holds(1, dm.id)).toBe(false);
    expect(out.metrics.deliveryRatio).toBe(1);
    expect(out.metrics.duplicatesRejected).toBe(0);
  });

  it('10-node ring: every node processes the SOS once; meeting copies are duplicates', () => {
    const sim = runScenario('ring-10');
    const out = exportRun(sim);
    const sos = out.messages.find((m) => m.label === 'sos-1')!;
    expect(sos.nodesReached).toBe(9);
    for (const n of sim.nodes) {
      expect(sim.sosStatus(n.index, sos.id)).toBe('ACTIVE');
      for (const c of n.processed.values()) expect(c).toBe(1);
    }
    expect(out.metrics.duplicatesRejected).toBeGreaterThan(0);
    expect(out.messages.filter((m) => m.type === 'DIRECT_MESSAGE').every((m) => m.state === 'DELIVERED')).toBe(true);
    expect(out.metrics.hopCountDistribution[4]).toBe(2);
  });

  it('50-node random with loss and movement: messages still arrive, with retries', () => {
    const out = exportRun(runScenario('random-50'));
    expect(out.metrics.directMessagesCreated).toBe(10);
    expect(out.metrics.directMessagesDelivered).toBeGreaterThanOrEqual(8);
    expect(out.metrics.framesLost).toBeGreaterThan(0);
    expect(out.metrics.retries).toBeGreaterThan(0);
    expect(out.metrics.handshakesFailed).toBe(0);
    expect(out.metrics.rejectedByReason.INVALID_SIGNATURE).toBeUndefined();
  });

  it('100-node partitioned: cross-partition messages wait and are delivered after healing', () => {
    const sim = createScenario('partitioned-100');
    sim.runUntil(39_000);
    const before = exportRun(sim).messages;
    const across = before.filter((m) => m.label.startsWith('across'));
    const within = before.filter((m) => m.label.startsWith('within'));
    expect(across).toHaveLength(6);
    expect(across.every((m) => !m.delivered && m.state === 'FORWARDED')).toBe(true);
    expect(within.length).toBeGreaterThan(0);
    expect(within.every((m) => m.state === 'DELIVERED')).toBe(true);
    // store-and-forward: the bodies are waiting in relay stores on the sender's side
    for (const m of across) expect(sim.nodes.filter((n) => n.store.has(m.id)).length).toBeGreaterThan(1);
    const sosBefore = before.find((m) => m.label === 'sos-1')!;
    expect(sosBefore.nodesReached).toBeLessThan(60);

    sim.runUntil(scenarioById('partitioned-100').durationMs);
    const after = exportRun(sim);
    expect(after.messages.filter((m) => m.label.startsWith('across')).every((m) => m.state === 'DELIVERED')).toBe(true);
    expect(after.messages.find((m) => m.label === 'sos-1')!.nodesReached).toBe(99);
    expect(after.messages.filter((m) => m.label.startsWith('across')).every((m) => m.deliveredAtMs! > 40_000)).toBe(
      true,
    );
    expect(after.metrics.deliveryRatio).toBe(1);
  });

  it('500-node stress: completes, delivers most messages, never processes a message twice', () => {
    const sim = runScenario('stress-500');
    const out = exportRun(sim);
    expect(out.nodes).toHaveLength(500);
    expect(out.metrics.directMessagesCreated).toBe(40);
    expect(out.metrics.deliveryRatio!).toBeGreaterThan(0.8);
    expect(out.metrics.handshakesFailed).toBe(0);
    for (const n of sim.nodes) for (const c of n.processed.values()) expect(c).toBe(1);
    // undelivered messages were stopped by the hop limit, not lost: they reached many nodes
    for (const m of out.messages.filter((x) => x.type === 'DIRECT_MESSAGE' && !x.delivered)) {
      expect(m.nodesReached).toBeGreaterThan(100);
    }
    for (const m of out.messages.filter((x) => x.delivered)) expect(m.deliveryHops!).toBeLessThanOrEqual(16);
    expect(out.messages.filter((m) => m.type === 'SOS_ALERT')).toHaveLength(3);
  });

  it('every scenario definition builds', () => {
    expect(SCENARIOS.map((s) => s.id)).toEqual(['linear-3', 'ring-10', 'random-50', 'partitioned-100', 'stress-500']);
  });
});

describe('emergency prioritisation', () => {
  it('an SOS created last is transferred first when a link comes up', () => {
    const sim = net(['A', 'B', 'C'], [], { frameIntervalMs: 20 });
    const dms = Array.from({ length: 12 }, (_, i) => sim.sendDirectMessage(0, 2, `queued ${i}`)!);
    sim.advance(1000);
    const sos = sim.sendSos(0)!;
    sim.setManualLink(0, 1, 'up');
    sim.advance(5000);
    const order = acceptedOrder(sim, 'B');
    expect(order[0]).toBe(sos);
    expect(new Set(order)).toEqual(new Set([sos, ...dms]));
    // among equal priority: oldest first
    expect(order.slice(1)).toEqual(dms);
  });

  it('an SOS raised during a long transfer overtakes the normal messages still queued on the link', () => {
    const sim = net(['A', 'B', 'C'], [['A', 'B']], { frameIntervalMs: 40 });
    sim.advance(500);
    const dms = Array.from({ length: 30 }, (_, i) => sim.sendDirectMessage(0, 2, `bulk ${i}`)!);
    sim.advance(400); // offer answered, transfer under way (30 × 40 ms)
    const before = acceptedOrder(sim, 'B').length;
    expect(before).toBeGreaterThan(0);
    expect(before).toBeLessThan(15);
    const sos = sim.sendSos(0)!;
    sim.advance(5000);
    const order = acceptedOrder(sim, 'B');
    const sosAt = order.indexOf(sos);
    expect(order).toHaveLength(31);
    expect(sosAt).toBeLessThan(before + 12);
    expect(order.slice(sosAt + 1).filter((id) => dms.includes(id)).length).toBeGreaterThan(10);
  });
});

describe('bounded relay store', () => {
  it('evicts lowest priority, oldest first, and never exceeds the limit', () => {
    const sim = net(['A', 'B'], [['A', 'B']]);
    sim.setStorageLimit(1, 5);
    sim.advance(500);
    const ids: string[] = [];
    for (let i = 0; i < 8; i++) {
      ids.push(sim.sendPublicBroadcast(0, `broadcast ${i}`)!);
      sim.advance(1000);
    }
    const b = sim.nodes[1]!;
    expect(b.store.size).toBe(5);
    expect([...b.store.keys()].sort()).toEqual(ids.slice(3).sort());
    expect(b.counters.evicted).toBe(3);
    // evicted bodies are gone but their ids are remembered (no re-download)
    for (const id of ids.slice(0, 3)) expect(b.inventory.has(id)).toBe(true);
    const duplicatesBefore = sim.metrics().duplicatesRejected;
    sim.setManualLink(0, 1, null);
    sim.advance(100);
    sim.setManualLink(0, 1, 'up');
    sim.advance(3000);
    expect(b.store.size).toBe(5);
    expect(sim.metrics().duplicatesRejected).toBe(duplicatesBefore);
    for (const c of b.processed.values()) expect(c).toBe(1);
  });

  it('an SOS displaces normal traffic, and low-priority traffic cannot displace emergencies', () => {
    const sim = net(['A', 'B'], [['A', 'B']]);
    sim.setStorageLimit(1, 3);
    sim.advance(500);
    const normal = [0, 1, 2].map((i) => sim.sendPublicBroadcast(0, `n${i}`)!);
    sim.advance(1000);
    const sos = [sim.sendSos(0)!, sim.sendSos(0)!, sim.sendSos(0)!];
    sim.advance(2000);
    const b = sim.nodes[1]!;
    expect([...b.store.keys()].sort()).toEqual([...sos].sort());
    for (const id of normal) expect(b.store.has(id)).toBe(false);
    // a LOW priority announcement arrives while the store holds only active emergencies
    const announcement = sim.sendPeerAnnouncement(0)!;
    sim.advance(2000);
    expect(b.store.has(announcement)).toBe(false);
    expect(b.inventory.has(announcement)).toBe(true);
    expect(sim.metrics().notStored).toBe(1);
    expect([...b.store.keys()].sort()).toEqual([...sos].sort());
  });

  it('a cancelled SOS loses its protection against eviction', () => {
    const sim = net(['A', 'B'], [['A', 'B']]);
    sim.setStorageLimit(1, 2);
    sim.advance(500);
    const sos = sim.sendSos(0)!;
    sim.advance(1000);
    const cancel = sim.cancelSos(0, sos)!;
    sim.advance(1000);
    const b = sim.nodes[1]!;
    expect([...b.store.keys()].sort()).toEqual([sos, cancel].sort());
    const text = sim.sendPublicBroadcast(0, 'normal')!;
    sim.advance(1000);
    expect(b.store.has(sos)).toBe(false); // the inactive alert went first
    expect(b.store.has(text)).toBe(true);
    expect(b.store.has(cancel)).toBe(true);
  });

  it('a node never evicts its own undelivered messages; when full of them, new ones fail', () => {
    const sim = net(['A', 'B', 'C'], []);
    sim.setStorageLimit(0, 2);
    const m1 = sim.sendDirectMessage(0, 2, 'one')!;
    const m2 = sim.sendDirectMessage(0, 2, 'two')!;
    const m3 = sim.sendDirectMessage(0, 2, 'three')!;
    expect(sim.messages.get(m1)!.state).toBe('QUEUED');
    expect(sim.messages.get(m2)!.state).toBe('QUEUED');
    expect(sim.messages.get(m3)!.state).toBe('FAILED');
    expect(sim.nodes[0]!.store.size).toBe(2);
    expect(sim.metrics().directMessagesFailed).toBe(1);
  });
});

describe('interrupted synchronisation', () => {
  it('a link dropped mid-transfer is resumed later without duplicates or gaps', () => {
    const sim = net(['A', 'B'], [], { frameIntervalMs: 20 });
    const ids = Array.from({ length: 40 }, (_, i) => sim.sendPublicBroadcast(0, `item ${i}`)!);
    sim.setManualLink(0, 1, 'up');
    sim.advance(500);
    const b = sim.nodes[1]!;
    const partial = b.processed.size;
    expect(partial).toBeGreaterThan(0);
    expect(partial).toBeLessThan(40);
    sim.setManualLink(0, 1, null); // drops with frames queued and in flight
    sim.advance(2000);
    expect(b.processed.size).toBeLessThan(40);
    sim.setManualLink(0, 1, 'up');
    sim.advance(5000);
    expect(new Set(b.processed.keys())).toEqual(new Set(ids));
    for (const c of b.processed.values()) expect(c).toBe(1);
    // frames that arrived but were not confirmed before the drop are offered again and declined by id
    expect(sim.metrics().duplicatesRejected).toBe(0);
    expect(b.store.size).toBe(40);
  });
});

describe('frame loss', () => {
  it('lost frames are retried until the message and its ack get through', () => {
    const sim = net(
      ['A', 'B', 'C'],
      [
        ['A', 'B'],
        ['B', 'C'],
      ],
      { lossProbability: 0.35, seed: 'lossy' },
    );
    sim.advance(3000);
    const ids = Array.from({ length: 5 }, (_, i) => sim.sendDirectMessage(0, 2, `lossy ${i}`)!);
    sim.advance(60_000);
    const m = sim.metrics();
    expect(m.framesLost).toBeGreaterThan(5);
    expect(m.retries).toBeGreaterThan(5);
    for (const id of ids) expect(sim.messages.get(id)!.state).toBe('DELIVERED');
    expect(sim.nodes[2]!.inbox.map((i) => i.text).sort()).toEqual(ids.map((_, i) => `lossy ${i}`));
    for (const n of sim.nodes) for (const c of n.processed.values()) expect(c).toBe(1);
  });

  it('with total loss nothing is delivered and nothing is recorded as held by the peer', () => {
    const sim = net(['A', 'B'], [['A', 'B']], { lossProbability: 1 });
    const id = sim.sendDirectMessage(0, 1, 'void')!;
    sim.advance(30_000);
    expect(sim.messages.get(id)!.state).toBe('QUEUED');
    expect(sim.isAuthenticated(0, 1)).toBe(false);
    expect(sim.nodes[0]!.peerKnown.get(1)?.has(id) ?? false).toBe(false);
  });
});

describe('validation inside the engine', () => {
  it('rejects a tampered envelope, a replay, and a frame before authentication', () => {
    const sim = net(
      ['A', 'B', 'M'],
      [
        ['A', 'B'],
        ['M', 'B'],
      ],
    );
    sim.advance(1000);
    const b = sim.nodes[1]!;
    // M forges a broadcast in A's name (signed with M's key).
    const forged = broadcastFrame(sim, 'A');
    const tampered = forged.slice();
    tampered[tampered.length - 1]! ^= 1;
    sim.injectFrame(2, 1, tampered);
    sim.advance(100);
    expect(sim.metrics().rejectedByReason.INVALID_SIGNATURE).toBe(1);
    expect(b.processed.size).toBe(0);
    expect(b.inventory.size).toBe(0); // failed signature: id not recorded
    // The genuine one is accepted once; a replay of the same bytes is a duplicate.
    sim.injectFrame(2, 1, forged);
    sim.advance(100);
    expect(b.processed.size).toBe(1);
    sim.injectFrame(2, 1, forged);
    sim.injectFrame(0, 1, forged);
    sim.advance(100);
    expect(sim.metrics().duplicatesRejected).toBe(2);
    expect(b.processed.size).toBe(1);
    // hop count above maxHops
    sim.injectFrame(2, 1, broadcastFrame(sim, 'M', { maxHops: 2, nonce: Uint8Array.of(9, 9, 9, 9, 9, 9, 9, 9) }, 3));
    sim.advance(100);
    expect(sim.metrics().rejectedByReason.HOP_LIMIT).toBe(1);
  });

  it('disconnects a peer after five malformed frames and reconnects with a new handshake', () => {
    const sim = net(['A', 'B'], [['A', 'B']]);
    sim.advance(1000);
    expect(sim.isAuthenticated(0, 1)).toBe(true);
    for (let i = 0; i < 5; i++) sim.injectFrame(0, 1, Uint8Array.of(0x09, i));
    sim.advance(200);
    expect(sim.isAuthenticated(0, 1)).toBe(false);
    expect(sim.metrics().rejectedByReason.MALFORMED).toBe(5);
    sim.advance(3000);
    expect(sim.isAuthenticated(0, 1)).toBe(true);
    expect(sim.metrics().handshakesCompleted).toBe(2);
  });

  it('drops messages from a blocked author and refuses a link to a blocked peer', () => {
    const sim = net(
      ['A', 'B', 'C'],
      [
        ['A', 'B'],
        ['B', 'C'],
      ],
    );
    sim.advance(1000);
    sim.blockAuthor(2, sim.nodes[0]!.identity.deviceIdHex); // C blocks A
    const id = sim.sendPublicBroadcast(0, 'from a blocked author')!;
    sim.advance(3000);
    expect(sim.processedCount(1, id)).toBe(1);
    expect(sim.processedCount(2, id)).toBe(0);
    expect(sim.metrics().rejectedByReason.BLOCKED).toBe(1);
    sim.blockAuthor(1, sim.nodes[2]!.identity.deviceIdHex); // B blocks its neighbour C
    sim.advance(5000);
    expect(sim.isAuthenticated(1, 2)).toBe(false);
  });

  it('enforces the per-author SOS rate limit at the author and at relays', () => {
    const sim = net(['A', 'B'], [['A', 'B']]);
    sim.advance(1000);
    const results = [0, 1, 2, 3].map(() => sim.sendSos(0));
    expect(results.slice(0, 3).every((r) => r !== null)).toBe(true);
    expect(results[3]).toBeNull();
    sim.advance(3000);
    expect(sim.nodes[1]!.emergencies.size).toBe(3);
    // after the 10-minute window the author may send again
    sim.advance(600_000);
    expect(sim.sendSos(0)).not.toBeNull();
  });
});

describe('time and age', () => {
  it('age accumulates while a message waits in a relay store', () => {
    const sim = net(['A', 'B', 'C'], [['A', 'B']]);
    sim.advance(1000);
    const id = sim.sendPublicBroadcast(0, 'old news')!;
    sim.advance(30_000);
    sim.setManualLink(1, 2, 'up');
    sim.advance(2000);
    const atC = sim.nodes[2]!.store.get(id)!;
    expect(atC.hop).toBe(1);
    // ageSeconds is truncated to whole seconds at each hop, so up to 1 s per hop is lost
    expect(atC.receivedAge).toBeGreaterThanOrEqual(29);
    expect(atC.receivedAge).toBeLessThanOrEqual(31);
  });

  it('clocks that disagree by 6 h interoperate; 13 h does not', () => {
    const sim = net(
      ['A', 'B', 'C'],
      [
        ['A', 'B'],
        ['A', 'C'],
      ],
    );
    sim.setClockOffset(1, 6 * 3_600_000);
    sim.setClockOffset(2, -13 * 3_600_000);
    sim.advance(1000);
    const id = sim.sendPublicBroadcast(0, 'clock test')!;
    sim.advance(3000);
    expect(sim.processedCount(1, id)).toBe(1);
    expect(sim.processedCount(2, id)).toBe(0);
    expect(sim.metrics().rejectedByReason.FROM_FUTURE).toBeGreaterThan(0);
    expect(sim.log.some((e) => e.detail?.startsWith('clock mismatch'))).toBe(true);
  });

  it('a relay that cannot meet the recipient before expiry never delivers late', () => {
    const sim = net(['A', 'B', 'C'], [['A', 'B']]);
    sim.advance(1000);
    const id = sim.sendDirectMessage(0, 2, 'short', { ttlMs: 10_000 })!;
    sim.advance(9_000);
    expect(sim.holds(1, id)).toBe(true);
    sim.advance(2_000);
    expect(sim.holds(1, id)).toBe(false);
    sim.setManualLink(1, 2, 'up');
    sim.advance(5000);
    expect(sim.nodes[2]!.inbox).toHaveLength(0);
    expect(sim.messages.get(id)!.state).toBe('EXPIRED');
    expect(sim.metrics().directMessagesExpired).toBe(1);
  });
});

describe('SOS handling', () => {
  it('only the author changes the status; others can only record a response', () => {
    const sim = net(
      ['A', 'B', 'C'],
      [
        ['A', 'B'],
        ['B', 'C'],
      ],
    );
    sim.advance(1000);
    const sos = sim.sendSos(0, { peopleCount: 3 })!;
    sim.advance(2000);
    sim.updateSos(2, sos, 2, 'boat on the way'); // C offers assistance
    sim.updateSos(2, sos, 4, 'pretend resolved'); // C tries to resolve: ignored
    sim.advance(3000);
    for (const n of [0, 1, 2]) {
      const e = sim.nodes[n]!.emergencies.get(sos)!;
      expect(sim.sosStatus(n, sos)).toBe('ACTIVE');
      expect(e.responses).toHaveLength(1);
      expect(e.responses[0]!.fromIdHex).toBe(sim.nodes[2]!.identity.deviceIdHex);
    }
    sim.updateSos(0, sos, 4, 'all safe');
    sim.advance(3000);
    for (const n of [0, 1, 2]) expect(sim.sosStatus(n, sos)).toBe('RESOLVED_BY_SENDER');
    sim.cancelSos(0, sos); // terminal: a later cancel changes nothing
    sim.advance(3000);
    for (const n of [0, 1, 2]) expect(sim.sosStatus(n, sos)).toBe('RESOLVED_BY_SENDER');
  });

  it('a cancel that arrives before its alert is applied when the alert arrives', () => {
    const sim = net(
      ['A', 'B', 'D'],
      [
        ['A', 'B'],
        ['B', 'D'],
      ],
    );
    sim.advance(1000);
    const sos = sim.sendSos(0, { maxHops: 0 })!; // reaches B only
    sim.advance(2000);
    sim.cancelSos(0, sos);
    sim.advance(3000);
    expect(sim.sosStatus(1, sos)).toBe('CANCELLED');
    expect(sim.sosStatus(2, sos)).toBeNull(); // D holds the cancel as a plain relay item
    expect(sim.nodes[2]!.store.size).toBe(1);
    sim.setManualLink(0, 2, 'up'); // now D gets the alert straight from the author
    sim.advance(3000);
    expect(sim.sosStatus(2, sos)).toBe('CANCELLED');
  });
});

describe('acknowledgements', () => {
  it('batches delivery acks and reports READ after a read ack', () => {
    const sim = net(
      ['A', 'B', 'C'],
      [
        ['A', 'B'],
        ['B', 'C'],
      ],
    );
    sim.advance(1000);
    const ids = Array.from({ length: 20 }, (_, i) => sim.sendDirectMessage(0, 2, `m${i}`)!);
    sim.advance(10_000);
    for (const id of ids) expect(sim.messages.get(id)!.state).toBe('DELIVERED');
    expect(sim.metrics().createdByType.DELIVERY_ACK).toBeLessThan(20);
    for (const id of ids) expect(sim.holds(1, id)).toBe(false);
    expect(sim.markRead(2, ids[0]!)).toBe(true);
    sim.advance(5000);
    expect(sim.messages.get(ids[0]!)!.state).toBe('READ');
    expect(sim.messages.get(ids[1]!)!.state).toBe('DELIVERED');
  });

  it('an ack from someone other than the recipient neither purges nor marks delivered', () => {
    const sim = net(
      ['A', 'B', 'C', 'M'],
      [
        ['A', 'B'],
        ['M', 'B'],
      ],
    );
    sim.advance(1000);
    const id = sim.sendDirectMessage(0, 2, 'for C')!;
    sim.advance(2000);
    expect(sim.holds(1, id)).toBe(true);
    // M fabricates a DELIVERY_ACK for a message addressed to C.
    const m = sim.nodeByLabel('M');
    const createdAt = sim.wall(m);
    const ack = signEnvelope(
      {
        version: 1,
        messageType: MessageType.DELIVERY_ACK,
        priority: 2,
        maxHops: 8,
        createdAt,
        expiresAt: createdAt + 3_600_000,
        senderKey: m.identity.edPub,
        recipientId: sim.nodes[0]!.identity.deviceId,
        nonce: Uint8Array.of(7, 7, 7, 7, 7, 7, 7, 7),
        payload: Uint8Array.of(
          1,
          ...sim.messages
            .get(id)!
            .id.match(/../g)!
            .map((h) => parseInt(h, 16)),
        ),
      },
      m.identity.edSeed,
    );
    sim.injectFrame(3, 1, encodeFrame({ type: 'ENVELOPE', hopCount: 0, ageSeconds: 0, envelope: ack.encoded }));
    sim.advance(3000);
    expect(sim.holds(1, id)).toBe(true);
    expect(sim.messages.get(id)!.state).toBe('FORWARDED');
  });
});

describe('topology tools', () => {
  it('range decides links; a partition line blocks them; healing restores them', () => {
    const sim = new Simulation({ seed: 't', nodeCount: 4, layout: 'line', range: 260, linkDelayMs: 10 });
    expect(sim.linkList().map((l) => `${sim.nodes[l.a]!.label}${sim.nodes[l.b]!.label}`)).toEqual(['AB', 'BC', 'CD']);
    const cut = (sim.nodes[1]!.x + sim.nodes[2]!.x) / 2;
    const p = sim.addPartition(cut, 0, cut, 700);
    expect(sim.hasLink(1, 2)).toBe(false);
    expect(sim.hasLink(0, 1)).toBe(true);
    sim.removePartition(p);
    expect(sim.hasLink(1, 2)).toBe(true);
    sim.setManualLink(0, 3, 'up'); // out of range, forced
    sim.setManualLink(0, 1, 'down'); // in range, forced down
    expect(sim.hasLink(0, 3)).toBe(true);
    expect(sim.hasLink(0, 1)).toBe(false);
    sim.moveNode(3, sim.nodes[0]!.x + 50, sim.nodes[0]!.y + 50);
    expect(sim.hasLink(1, 3)).toBe(true);
    sim.failNode(3);
    expect(sim.neighbours(3)).toEqual([]);
    sim.recoverNode(3);
    expect(sim.neighbours(3)).toContain(0);
  });

  it('random-waypoint movement is deterministic and changes the topology', () => {
    const run = (): Simulation => {
      const sim = new Simulation({
        seed: 'move',
        nodeCount: 20,
        mobility: true,
        mobilitySpeed: 40,
        signatureMode: 'fast',
      });
      sim.advance(60_000);
      return sim;
    };
    const a = run();
    const b = run();
    expect(a.nodes.map((n) => [n.x, n.y])).toEqual(b.nodes.map((n) => [n.x, n.y]));
    expect(a.log.filter((e) => e.kind === 'link_down').length).toBeGreaterThan(0);
    const still = new Simulation({ seed: 'move', nodeCount: 20 });
    expect(a.nodes.map((n) => n.x)).not.toEqual(still.nodes.map((n) => n.x));
  });
});

describe('conformance runner', () => {
  it('reports a wrong expectation as a failure', () => {
    const result = runConformanceScenario({
      name: 'self-check',
      description: '',
      nodes: ['A', 'B'],
      steps: [
        { op: 'link', a: 'A', b: 'B' },
        { op: 'advance', ms: 2000 },
        { op: 'send_dm', from: 'A', to: 'B', text: 'x', id: 'm1' },
        { op: 'advance', ms: 3000 },
        { op: 'expect_received', node: 'B', id: 'm1', value: false },
        { op: 'expect_state', id: 'm1', state: 'QUEUED' },
        { op: 'expect_holds', node: 'B', id: 'm1', value: true },
      ],
    });
    expect(result.passed).toBe(false);
    expect(result.failures).toHaveLength(3);
  });
});
