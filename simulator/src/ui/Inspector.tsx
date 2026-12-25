import { useState } from 'react';
import { sosStatusName } from '../engine';
import { PRIORITY_NAMES, SosStatus, formatFingerprint, typeName } from '../protocol';
import { formatBytes, formatTime, hasActiveSos, shortId } from './colors';
import { Button, KeyValue, NumberInput, Row, Section, Select, useController } from './widgets';

const SOS_CATEGORIES = [
  'Medical',
  'Flood rescue',
  'Trapped person',
  'Fire',
  'Food shortage',
  'Drinking water shortage',
  'Shelter needed',
  'Missing person',
  'Other',
];

export function Inspector() {
  const c = useController();
  const sim = c.sim;
  const [text, setText] = useState('Are you safe?');
  const [category, setCategory] = useState('2');
  const node = c.selectedNode !== null ? sim.nodes[c.selectedNode] : undefined;

  if (!node) {
    return (
      <div className="p-3 text-xs text-muted">
        <p>Select a node on the canvas to inspect it and to send messages from it.</p>
        <p className="mt-2">
          The ring around a node means its relay store is holding messages for others (store-and-forward); the number
          after its label is how many.
        </p>
      </div>
    );
  }

  const target = c.dmTarget !== null ? sim.nodes[c.dmTarget] : undefined;
  const ownActive = [...node.emergencies.values()].filter(
    (e) => e.authorIdHex === node.identity.deviceIdHex && e.status < SosStatus.RESOLVED_BY_SENDER,
  );
  const peers = sim.neighbours(node.index);
  const labelOf = (deviceIdHex: string): string => sim.nodeByDeviceId(deviceIdHex)?.label ?? shortId(deviceIdHex);
  const wall = sim.wall(node);

  return (
    <div className="text-xs">
      <Section
        title={`Node ${node.label}`}
        aside={
          <Button
            onClick={() => c.act((s) => (node.failed ? s.recoverNode(node.index) : s.failNode(node.index)))}
            title="A failed device drops all links; its relay store survives and is used again after recovery."
          >
            {node.failed ? 'Recover device' : 'Fail device'}
          </Button>
        }
      >
        <KeyValue
          k="Status"
          v={
            node.failed
              ? 'failed'
              : peers.length === 0
                ? 'disconnected'
                : hasActiveSos(node)
                  ? 'emergency sender'
                  : 'connected'
          }
        />
        <KeyValue k="Device ID" v={node.identity.deviceIdHex} mono />
        <KeyValue k="Fingerprint" v={formatFingerprint(node.identity.fingerprint)} mono />
        <KeyValue k="Position" v={`${node.x.toFixed(0)}, ${node.y.toFixed(0)}`} />
        <Row label="Relay store limit">
          <NumberInput
            value={node.storageLimit}
            min={1}
            max={2000}
            onCommit={(v) => c.act((s) => s.setStorageLimit(node.index, v))}
          />
        </Row>
        <Row
          label="Clock offset (h)"
          hint="Shifts this device's clock. Beyond ±12 h its messages are rejected by others (spec §8.2)."
        >
          <NumberInput
            value={node.clockOffsetMs / 3_600_000}
            min={-48}
            max={48}
            step={1}
            onCommit={(v) => c.act((s) => s.setClockOffset(node.index, v * 3_600_000))}
          />
        </Row>
      </Section>

      <Section title="Send from this node">
        <div className="flex items-center gap-1.5">
          <input
            aria-label="Message text"
            className="min-w-0 flex-1 rounded border border-line bg-bg px-1.5 py-1 text-xs"
            value={text}
            maxLength={500}
            onChange={(e) => setText(e.target.value)}
          />
        </div>
        <div className="mt-1.5 flex flex-wrap items-center gap-1.5">
          <Select
            label="Recipient"
            value={target ? String(target.index) : ''}
            options={[
              { value: '', label: 'Recipient…' },
              ...sim.nodes
                .filter((n) => n.index !== node.index)
                .map((n) => ({ value: String(n.index), label: n.label })),
            ]}
            onChange={(v) => c.setDmTarget(v === '' ? null : Number(v))}
          />
          <Button
            onClick={() => c.setTool('pick-target')}
            active={c.tool === 'pick-target'}
            title="Pick the recipient on the canvas"
          >
            Pick
          </Button>
          <Button
            variant="primary"
            disabled={node.failed || !target || text.trim() === ''}
            onClick={() => {
              const id = c.act((s) => s.sendDirectMessage(node.index, target!.index, text.trim()));
              if (id) c.selectMessage(id);
            }}
            title="Encrypted DIRECT_MESSAGE, sealed to the recipient's key"
          >
            Send private message
          </Button>
        </div>
        <div className="mt-2 flex flex-wrap items-center gap-1.5">
          <Select
            label="SOS category"
            value={category}
            options={SOS_CATEGORIES.map((label, i) => ({ value: String(i + 1), label }))}
            onChange={setCategory}
          />
          <Button
            variant="emergency"
            disabled={node.failed}
            onClick={() => {
              const id = c.act((s) => s.sendSos(node.index, { category: Number(category), description: text.trim() }));
              if (id) c.selectMessage(id);
            }}
            title="Broadcast an SOS_ALERT with EMERGENCY priority (limit: 3 per 10 minutes)"
          >
            Broadcast SOS
          </Button>
          <Button
            disabled={node.failed || text.trim() === ''}
            onClick={() => {
              const id = c.act((s) => s.sendPublicBroadcast(node.index, text.trim()));
              if (id) c.selectMessage(id);
            }}
          >
            Public broadcast
          </Button>
        </div>
        {ownActive.map((e) => (
          <div
            key={e.id}
            className="mt-1.5 flex items-center justify-between gap-2 rounded border border-emergency/60 px-2 py-1"
          >
            <span>
              Own SOS <span className="font-mono">{shortId(e.id)}</span> · {sosStatusName(e.status)}
            </span>
            <span className="flex gap-1">
              <Button onClick={() => c.act((s) => s.updateSos(node.index, e.id, 4, 'resolved'))} disabled={node.failed}>
                Resolve
              </Button>
              <Button
                onClick={() => c.act((s) => s.cancelSos(node.index, e.id, 'cancelled by sender'))}
                disabled={node.failed}
              >
                Cancel SOS
              </Button>
            </span>
          </div>
        ))}
      </Section>

      <Section title={`Peers (${peers.length})`}>
        {peers.length === 0 && <p className="text-muted">No links.</p>}
        <div className="flex flex-wrap gap-1">
          {peers.map((p) => (
            <button
              key={p}
              type="button"
              onClick={() => c.selectNode(p)}
              className="rounded bg-surface-2 px-1.5 py-0.5 hover:bg-line"
              title={sim.isAuthenticated(node.index, p) ? 'authenticated' : 'handshake in progress'}
            >
              {sim.nodes[p]!.label}
              <span className={sim.isAuthenticated(node.index, p) ? 'text-primary' : 'text-muted'}> ●</span>
            </button>
          ))}
        </div>
      </Section>

      <Section title={`Relay store (${node.store.size}/${node.storageLimit} · ${formatBytes(node.storeBytes)})`}>
        <KeyValue k="Inventory (ids incl. tombstones)" v={node.inventory.size} />
        {node.store.size === 0 ? (
          <p className="text-muted">Empty.</p>
        ) : (
          <table className="mt-1 w-full text-left text-[11px]">
            <thead className="text-muted">
              <tr>
                <th className="font-normal">Message</th>
                <th className="font-normal">Type</th>
                <th className="font-normal">Prio</th>
                <th className="font-normal">Hop</th>
                <th className="text-right font-normal">Age</th>
              </tr>
            </thead>
            <tbody>
              {[...node.store.values()].slice(0, 60).map((s) => (
                <tr
                  key={s.idHex}
                  className={`cursor-pointer hover:bg-surface-2 ${c.selectedMessage === s.idHex ? 'bg-surface-2' : ''}`}
                  onClick={() => c.selectMessage(s.idHex)}
                >
                  <td className="font-mono">{shortId(s.idHex)}</td>
                  <td>{typeName(s.type).replace('_', ' ').toLowerCase()}</td>
                  <td>{PRIORITY_NAMES[s.priority]?.toLowerCase()}</td>
                  <td>{s.authored ? 'own' : s.hop}</td>
                  <td className="text-right tabular">
                    {Math.max(0, s.receivedAge + Math.floor((wall - s.receivedAt) / 1000))}s
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
        {node.store.size > 60 && <p className="mt-1 text-muted">… {node.store.size - 60} more</p>}
      </Section>

      <Section title="Sent private messages">
        {node.outbox.size === 0 && <p className="text-muted">None.</p>}
        {[...node.outbox.values()].slice(-30).map((o) => (
          <div
            key={o.id}
            className="flex cursor-pointer justify-between gap-2 py-px hover:bg-surface-2"
            onClick={() => c.selectMessage(o.id)}
          >
            <span className="truncate">
              → {o.toNode >= 0 ? sim.nodes[o.toNode]?.label : '?'}: {o.text}
            </span>
            <StateBadge state={o.state} />
          </div>
        ))}
      </Section>

      <Section title={`Inbox (${node.inbox.length})`}>
        {node.inbox.length === 0 && <p className="text-muted">Nothing received.</p>}
        {node.inbox.slice(-30).map((m) => (
          <div key={m.id} className="flex items-center justify-between gap-2 py-px">
            <span className="truncate">
              {labelOf(m.fromIdHex)}: {m.text}
              <span className="text-muted">
                {' '}
                · {m.hop} hop{m.hop === 1 ? '' : 's'} · {formatTime(m.at)}
              </span>
            </span>
            {m.read ? (
              <span className="text-muted">read</span>
            ) : (
              <Button
                onClick={() => c.act((s) => s.markRead(node.index, m.id))}
                disabled={node.failed}
                title="Sends a READ_ACK"
              >
                Mark read
              </Button>
            )}
          </div>
        ))}
      </Section>

      <Section title={`Known emergencies (${node.emergencies.size})`}>
        {node.emergencies.size === 0 && <p className="text-muted">None.</p>}
        {[...node.emergencies.values()].map((e) => (
          <div key={e.id} className="cursor-pointer py-px hover:bg-surface-2" onClick={() => c.selectMessage(e.id)}>
            <div className="flex justify-between gap-2">
              <span>
                {SOS_CATEGORIES[e.category - 1]} from {labelOf(e.authorIdHex)}
              </span>
              <span className={e.status < SosStatus.RESOLVED_BY_SENDER ? 'font-semibold text-emergency' : 'text-muted'}>
                {sosStatusName(e.status)}
              </span>
            </div>
            {e.responses.length > 0 && (
              <div className="text-muted">
                {e.responses.length} response(s), unconfirmed: {e.responses.map((r) => labelOf(r.fromIdHex)).join(', ')}
              </div>
            )}
          </div>
        ))}
      </Section>

      <Section title="Counters">
        <KeyValue k="Messages created" v={node.counters.created} />
        <KeyValue k="Accepted from peers" v={node.counters.received} />
        <KeyValue k="Delivered to this node" v={node.counters.delivered} />
        <KeyValue k="Confirmed transfers to peers" v={node.counters.forwarded} />
        <KeyValue k="Duplicates rejected" v={node.counters.duplicates} />
        <KeyValue k="Other rejections" v={node.counters.rejected - node.counters.duplicates} />
        <KeyValue
          k="Evicted / expired / purged by ack"
          v={`${node.counters.evicted} / ${node.counters.expired} / ${node.counters.ackPurged}`}
        />
        <KeyValue k="Frames sent" v={`${node.counters.framesSent} (${formatBytes(node.counters.bytesSent)})`} />
      </Section>
    </div>
  );
}

export function StateBadge({ state }: { state: string | null }) {
  if (!state) return null;
  const color =
    state === 'DELIVERED' || state === 'READ'
      ? 'text-primary'
      : state === 'EXPIRED' || state === 'FAILED'
        ? 'text-warning'
        : 'text-muted';
  return <span className={`shrink-0 font-mono text-[10px] ${color}`}>{state}</span>;
}
