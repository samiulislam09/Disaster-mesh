# DisasterMesh network simulator

A browser-based simulator for the DisasterMesh Protocol (DMP v1, see
[`../protocol/specification.md`](../protocol/specification.md)). It runs the same envelope format, validation rules,
handshake, synchronisation and store-and-forward logic as the mobile app, on 2–500 simulated devices, and shows
how messages move through the mesh.

> **This is a model of protocol and routing behaviour, not a measurement of real Bluetooth/Wi-Fi performance.**
> Range, delay and loss are parameters you set. Nothing here predicts how far, how fast or how reliably real
> radios will carry a message. The same label is permanently visible in the application.

DisasterMesh is experimental software. It is not a guaranteed rescue system and does not replace official
emergency services.

## Setup

Requires Node.js 20 or newer (developed on Node 24) and npm.

```bash
cd simulator
npm ci
npm run dev        # http://localhost:5173
```

| Script                            | What it does                                                                                            |
| --------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `npm run dev`                     | Vite dev server with hot reload                                                                         |
| `npm run build`                   | Type-check, then production build into `dist/`                                                          |
| `npm run preview`                 | Serve the production build locally                                                                      |
| `npm test`                        | Vitest: protocol vectors, conformance scenarios, engine and routing tests                               |
| `npm run lint`                    | ESLint (also enforces "no DOM, no `Math.random`, no `Date.now`" in `src/protocol` and `src/engine`)     |
| `npm run format` / `format:check` | Prettier                                                                                                |
| `npm run typecheck`               | `tsc --noEmit`                                                                                          |
| `npm run vectors`                 | Regenerate `../protocol/test-vectors/dmp-v1-vectors.json` and its JSON Schema                           |
| `npm run scenarios`               | Run the five built-in scenarios headless; write `results/scenario-results.json` and `results/README.md` |

Docker (static build served by nginx):

```bash
docker build -t disastermesh-simulator simulator
docker run --rm -p 8080:80 disastermesh-simulator    # http://localhost:8080
```

## Using it

- **Canvas** — drag the background to pan, scroll to zoom, drag a node to move it. Links appear between nodes
  within the communication range. Tools (left panel): _Link_ connects or cuts a pair regardless of range,
  _Partition_ draws a line that blocks every link crossing it, _Add node_ places a device.
- **Node tab** — select a node to see its identity, peers, relay store, inventory size, inbox, sent messages with
  their delivery state, known emergencies and counters; fail/recover it, limit its storage, shift its clock, and
  send from it: an encrypted private message, an SOS (and its cancel), or a public broadcast.
- **Messages tab** — every message with its state; the selected one is highlighted on the canvas (sender,
  receiver, relays holding or having forwarded it, its copies in flight).
- **Metrics tab** — messages created, delivered, delivery ratio, average latency in simulated time, hop count
  distribution, duplicates rejected, expired, forwarding operations, estimated traffic in bytes.
- **Routing log** — filterable by event group, selected node, selected message and free text.
- **Run controls** — run/pause (Space), step one event, reset, speed, seed, scenario, export JSON (configuration,
  seed, metrics, per-message outcomes, log).

A ring around a node means its relay store currently holds messages for others; the number after its label is
how many. That is store-and-forward made visible: cut a link or draw a partition, send a message across it,
watch it wait, then heal the partition.

### Built-in scenarios

`3-node linear`, `10-node ring`, `50-node random` (moving devices, 5 % loss), `100-node partitioned` (healed at
t = 40 s) and `500-node stress`. They are defined in `src/engine/scenarios.ts`, selectable in the UI, executed in
the test suite, and run headless by `npm run scenarios`. Recorded results of that command are in
[`results/README.md`](results/README.md).

## Architecture

```
src/protocol/   DMP v1 in pure TypeScript (no DOM)
  bytes.ts        reader/writer, hex, base64url
  crypto.ts       the only file touching primitives (@noble/curves, @noble/hashes, @noble/ciphers)
  identity.ts     deviceId, fingerprint, identity card, QR form
  envelope.ts     encode / parse / sign / verify / messageId
  payloads.ts     codecs for all 12 message types
  sealed.ts       X25519 + HKDF-SHA256 + XChaCha20-Poly1305 sealed payloads
  frames.ts       HELLO / AUTH / ENVELOPE / ERROR / BYE
  handshake.ts    AUTH transcript, sessionTag, version negotiation
  validate.ts     the 12 ordered checks of spec §8 with their rejection reasons
src/engine/     deterministic discrete-event simulation (no DOM, no React)
  prng.ts         seeded generator; every random choice comes from it
  eventQueue.ts   (time, sequence) min-heap
  sim.ts          nodes, links, handshake, sync, relay store, eviction, rate limits, acks, SOS, metrics, log
  scenarios.ts    the five named scenarios
  conformance.ts  runner for ../protocol/test-vectors/conformance-scenarios.json
  export.ts       stable JSON export
src/ui/         React application (custom Canvas renderer for the graph)
scripts/        vector + schema generator, headless scenario runner
tests/          Vitest suites
```

Real envelopes with real Ed25519 signatures and real sealed payloads flow through the engine; nodes run the
spec's validation pipeline on every received frame.

### Determinism

The engine never reads the wall clock or `Math.random`. Key seeds, nonces, loss, jitter, movement and layout come
from independent streams of one seeded generator, and time is a virtual integer-millisecond clock. The same seed,
configuration and actions produce a byte-identical export (tested). Interactive pacing (speed, pausing, stepping,
a slow browser) changes only when events are processed in real time, never their order.

The keys are derived from the seed, so they are **simulation keys, not secret keys**.

### Signature verification: full / fast

- **Full** (default up to 30 nodes): every card, handshake and envelope signature is created and verified with
  Ed25519.
- **Fast (cached)** (default above 30 nodes, always shown in the UI): verification results are memoised;
  signatures produced inside the simulator are recorded as valid when created, anything else (for example an
  injected forgery) is still verified. In addition the link-scoped `SYNC_REQUEST`/`SYNC_RESPONSE` envelopes carry
  an all-zero placeholder signature that is not checked. These are by far the most numerous envelopes and are
  never forwarded. Frame sizes, timing and routing outcomes are identical in both modes (tested); only CPU cost
  differs. The Metrics tab shows how many signatures were created, verified, answered from cache or replaced by
  placeholders.

## Model assumptions and simplifications

What is modelled as the specification says: envelope and frame formats, all validation checks and their order,
hop and age handling, duplicate rejection through the inventory (tombstones included), the handshake with card
validation, reflection checks and the 20 s timeout, offer/response/transfer synchronisation with priority
ordering, store-and-forward, delivery and read acknowledgements, ack-based purge, SOS alert/update/cancel
authorisation, per-link and per-author rate limits, bounded relay store with the eviction order of §9, and the
delivery states of §10.

What is simplified or assumed (also reported to the protocol authors where it is a reading of an ambiguous
passage):

| Area                   | In the simulator                                                                                                                                                                                                                                                                     |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Radio                  | There is none. A link exists when two devices are within a configurable distance (a disc), or when forced by hand. Delay, jitter and loss are per-frame parameters. No contention, bandwidth, pairing time or battery model.                                                         |
| Loss                   | A lost frame is a transport payload that failed: the sender is told (no confirmation) and retries. Handshake frames are re-sent in order; a lost offer or transfer is offered again; a lost `SYNC_RESPONSE` is re-sent. There is also a time-out for offers that are never answered. |
| Transport confirmation | "The transport confirmed a payload" is modelled as an event one link delay after arrival.                                                                                                                                                                                            |
| Contacts               | Every node knows every other node's identity card, as if all had exchanged QR codes. The `FAILED: recipient key unknown` state therefore never occurs.                                                                                                                               |
| Clocks                 | All devices share the virtual clock; a per-node offset can be set in the inspector to exercise the ±12 h rules. No drift.                                                                                                                                                            |
| Persistence            | A failed device keeps its relay store, inventory and knowledge of what its peers hold, and uses them after recovery.                                                                                                                                                                 |
| Sync control traffic   | `SYNC_REQUEST`/`SYNC_RESPONSE` are not recorded in the inventory and do not count toward per-author rate limits (only the per-link bucket applies). A node keeps at most one unanswered `SYNC_REQUEST` per link, because a response does not say which request it answers.           |
| Rate limits            | Per-author budget is consumed only by messages that pass every check (a forged envelope cannot use up someone else's budget). Authors apply the same limits to themselves. A sender paces its envelope frames at 90 % of the peer's per-link bucket.                                 |
| Eviction               | A node never evicts messages it authored. An `SOS_ALERT` whose emergency is resolved or cancelled counts as lowest priority for eviction.                                                                                                                                            |
| Acknowledgements       | Delivery acks are batched (up to 16 ids per envelope, per recipient). A relay that has already seen the recipient's ack for a message does not store that message if it arrives later. Read acks are sent when "Mark read" is pressed.                                               |
| Location               | Location blocks, `LOCATION_SHARE` and `SAFETY_STATUS` are implemented in the codec, validated and relayed, but the UI does not create located messages.                                                                                                                              |
| Blocking               | Available in the engine (`blockAuthor`) and tested; not exposed in the UI.                                                                                                                                                                                                           |
| Age                    | `ageSeconds` is whole seconds, truncated at each hop, so up to one second per hop is not counted (the signed `expiresAt` still bounds the lifetime).                                                                                                                                 |
| Timestamps             | Values above 2^53 − 1 ms cannot be represented in JavaScript numbers and are rejected as malformed.                                                                                                                                                                                  |

## Shared protocol files produced here

- `../protocol/test-vectors/dmp-v1-vectors.json` and `../protocol/schemas/test-vectors.schema.json` — generated by
  `npm run vectors` from fixed labels (reproducible byte for byte; the test suite regenerates and compares).
- `../protocol/test-vectors/conformance-scenarios.json` — routing scenarios run by both implementations
  (`tests/conformance.test.ts` here).
