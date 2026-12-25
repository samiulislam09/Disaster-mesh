import { formatBytes } from './colors';
import { KeyValue, Section, useController } from './widgets';

function Histogram({ values, label }: { values: number[]; label: string }) {
  const max = Math.max(1, ...values);
  const total = values.reduce((a, b) => a + b, 0);
  if (total === 0) return <p className="text-muted">No data yet.</p>;
  let last = values.length - 1;
  while (last > 0 && values[last] === 0) last--;
  return (
    <div
      role="img"
      aria-label={`${label}: ${values
        .slice(0, last + 1)
        .map((v, i) => `${i} hops ${v}`)
        .join(', ')}`}
    >
      <div className="flex h-16 items-end gap-px">
        {values.slice(0, last + 1).map((v, i) => (
          <div key={i} className="flex h-full min-w-0 flex-1 flex-col justify-end" title={`${i} relay hop(s): ${v}`}>
            {v > 0 && <span className="text-center text-[9px] text-muted tabular">{v}</span>}
            <div
              className="rounded-t-sm bg-primary"
              style={{ height: `${(v / max) * 100}%`, minHeight: v > 0 ? 2 : 0 }}
            />
          </div>
        ))}
      </div>
      <div className="mt-0.5 flex gap-px border-t border-line">
        {values.slice(0, last + 1).map((_, i) => (
          <span key={i} className="min-w-0 flex-1 text-center text-[9px] text-muted tabular">
            {i}
          </span>
        ))}
      </div>
      <p className="mt-0.5 text-center text-[10px] text-muted">relay hops (hopCount at receipt)</p>
    </div>
  );
}

export function MetricsPanel() {
  const c = useController();
  const m = c.sim.metrics();
  const pct = (v: number | null): string => (v === null ? '–' : `${(v * 100).toFixed(1)} %`);
  const ms = (v: number | null): string => (v === null ? '–' : `${Math.round(v)} ms`);
  const reasons = Object.entries(m.rejectedByReason).filter(([k]) => k !== 'DUPLICATE');

  return (
    <div className="text-xs">
      <Section title="Delivery">
        <KeyValue k="Messages created (all types)" v={m.messagesCreated} />
        <KeyValue k="Private messages created" v={m.directMessagesCreated} />
        <KeyValue k="Private messages delivered" v={m.directMessagesDelivered} />
        <KeyValue k="Delivery ratio" v={pct(m.deliveryRatio)} />
        <KeyValue k="Average delivery latency (simulated)" v={ms(m.averageLatencyMs)} />
        <KeyValue k="Longest delivery latency (simulated)" v={ms(m.maxLatencyMs)} />
        <KeyValue k="Expired undelivered" v={m.directMessagesExpired} />
        <KeyValue k="Failed to create/store" v={m.directMessagesFailed} />
        <KeyValue k="Broadcast receptions" v={m.broadcastReceptions} />
        <p className="mt-1 text-[11px] text-muted">
          Created by type:{' '}
          {Object.entries(m.createdByType)
            .map(([k, v]) => `${k.replace(/_/g, ' ').toLowerCase()} ${v}`)
            .join(' · ') || '–'}
        </p>
      </Section>
      <Section title="Hop count distribution — delivered private messages">
        <Histogram values={m.hopCountDistribution} label="Hop count distribution of delivered private messages" />
      </Section>
      <Section title="Hop count distribution — broadcast receptions">
        <Histogram values={m.broadcastHopDistribution} label="Hop count distribution of broadcast receptions" />
      </Section>
      <Section title="Routing">
        <KeyValue k="Forwarding operations (confirmed transfers)" v={m.forwardingOperations} />
        <KeyValue k="Duplicates rejected" v={m.duplicatesRejected} />
        <KeyValue k="Expired (dropped from stores or rejected)" v={m.expiredDrops} />
        <KeyValue k="Evicted from full stores" v={m.evictions} />
        <KeyValue k="Not stored (store full)" v={m.notStored} />
        <KeyValue k="Bodies purged after delivery ack" v={m.ackPurges} />
        <KeyValue k="Retries after loss or timeout" v={m.retries} />
        {reasons.length > 0 && <KeyValue k="Other rejections" v={reasons.map(([k, v]) => `${k} ${v}`).join(', ')} />}
      </Section>
      <Section title="Simulated traffic (estimate)">
        <KeyValue k="Frames sent" v={m.framesSent} />
        <KeyValue k="Frames lost" v={m.framesLost} />
        <KeyValue k="Bytes sent (frame payloads)" v={formatBytes(m.bytesSent)} />
        <KeyValue k="· handshake" v={formatBytes(m.bytesHandshake)} />
        <KeyValue k="· sync offers/requests" v={formatBytes(m.bytesSync)} />
        <KeyValue k="· message envelopes" v={formatBytes(m.bytesEnvelopes)} />
        <KeyValue k="Handshakes completed / failed" v={`${m.handshakesCompleted} / ${m.handshakesFailed}`} />
        <p className="mt-1 text-[11px] text-muted">
          Byte counts are the sizes of DMP frames only. Transport overhead of Bluetooth or Wi-Fi is not modelled.
        </p>
      </Section>
      <Section title="Cryptography cost">
        <KeyValue k="Signatures created" v={m.signaturesCreated} />
        <KeyValue k="Signatures verified" v={m.signaturesVerified} />
        <KeyValue k="Verifications answered from cache" v={m.verificationCacheHits} />
        <KeyValue k="Placeholder sync signatures" v={m.placeholderSignatures} />
      </Section>
    </div>
  );
}
