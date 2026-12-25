import type { Layout } from '../engine';
import { FULL_VERIFICATION_MAX_NODES, type SignatureChoice, type Tool } from './controller';
import { Button, NumberInput, Row, Section, Select, useController } from './widgets';

const TOOLS: Array<{ tool: Tool; label: string; hint: string }> = [
  {
    tool: 'select',
    label: 'Select / move',
    hint: 'Click a node to inspect it, drag it to move it, drag the background to pan, scroll to zoom.',
  },
  {
    tool: 'connect',
    label: 'Link',
    hint: 'Click two nodes to connect them, or to cut the link between them, regardless of range.',
  },
  {
    tool: 'partition',
    label: 'Partition',
    hint: 'Drag a line: every link crossing it (extended to infinity) is blocked until healed.',
  },
  { tool: 'add', label: 'Add node', hint: 'Click an empty spot to add a device.' },
];

export function SettingsPanel() {
  const c = useController();
  const s = c.settings;
  const sim = c.sim;
  const mode = c.resolvedSignatureMode();
  const activeTool = TOOLS.find((t) => t.tool === c.tool);

  return (
    <aside
      className="flex w-64 shrink-0 flex-col overflow-y-auto border-r border-line bg-surface"
      aria-label="Settings"
    >
      <Section title="Network">
        <Row label="Seed" hint="Same seed, settings and actions reproduce the same run exactly.">
          <SeedInput key={s.seed} seed={s.seed} onCommit={(seed) => c.setStructural({ seed })} />
        </Row>
        <Row label="Nodes" hint="2 to 500 devices. Changing this rebuilds the network.">
          <NumberInput value={s.nodeCount} min={2} max={500} onCommit={(nodeCount) => c.setStructural({ nodeCount })} />
        </Row>
        <Row label="Layout">
          <Select<Layout>
            label="Layout"
            value={s.layout}
            options={[
              { value: 'random', label: 'Random' },
              { value: 'grid', label: 'Jittered grid' },
              { value: 'ring', label: 'Ring' },
              { value: 'line', label: 'Line' },
            ]}
            onChange={(layout) => c.setStructural({ layout })}
          />
        </Row>
        <Row label="Area" hint="Width × height of the placement area in canvas units.">
          <NumberInput
            value={s.areaWidth}
            min={200}
            max={10000}
            step={100}
            onCommit={(areaWidth) => c.setStructural({ areaWidth })}
          />
          <span className="text-muted">×</span>
          <NumberInput
            value={s.areaHeight}
            min={200}
            max={10000}
            step={100}
            onCommit={(areaHeight) => c.setStructural({ areaHeight })}
          />
        </Row>
        <p className="mt-1 text-[11px] text-muted">
          {sim.nodes.length} nodes · {sim.links.size} links · {sim.partitions.length} partition
          {sim.partitions.length === 1 ? '' : 's'}
        </p>
      </Section>

      <Section title="Links (model parameters)">
        <Row label="Auto-link in range">
          <input type="checkbox" checked={s.autoLinks} onChange={(e) => c.setLive({ autoLinks: e.target.checked })} />
        </Row>
        <Row label="Range" hint="Communication range in canvas units. Not a radio measurement.">
          <input
            type="range"
            min={20}
            max={800}
            step={5}
            value={s.range}
            onChange={(e) => c.setLive({ range: Number(e.target.value) })}
            className="w-24"
            aria-label="Communication range"
          />
          <span className="w-8 text-right text-xs tabular">{s.range}</span>
        </Row>
        <Row label="Delay (ms)" hint="One-way delay of every frame on a link, in simulated milliseconds.">
          <NumberInput
            value={s.linkDelayMs}
            min={0}
            max={5000}
            step={10}
            onCommit={(linkDelayMs) => c.setLive({ linkDelayMs })}
          />
        </Row>
        <Row label="Jitter (ms)" hint="Additional random delay per frame, uniform in [0, jitter].">
          <NumberInput
            value={s.linkJitterMs}
            min={0}
            max={2000}
            step={10}
            onCommit={(linkJitterMs) => c.setLive({ linkJitterMs })}
          />
        </Row>
        <Row
          label="Frame loss (%)"
          hint="Probability that a frame is lost. The sender is told the transfer failed and retries."
        >
          <NumberInput
            value={Math.round(s.lossProbability * 1000) / 10}
            min={0}
            max={100}
            step={1}
            onCommit={(v) => c.setLive({ lossProbability: v / 100 })}
          />
        </Row>
      </Section>

      <Section title="Devices">
        <Row
          label="Relay store limit"
          hint="Messages a node may hold for others (spec default 2000). Per-node overrides are in the inspector."
        >
          <NumberInput
            value={s.storageLimitMessages}
            min={1}
            max={2000}
            onCommit={(storageLimitMessages) => c.setLive({ storageLimitMessages })}
          />
        </Row>
        <Row label="Moving devices" hint="Random waypoint: each device walks to a random point, then picks another.">
          <input type="checkbox" checked={s.mobility} onChange={(e) => c.setLive({ mobility: e.target.checked })} />
        </Row>
        <Row label="Speed (units/s)">
          <NumberInput
            value={s.mobilitySpeed}
            min={1}
            max={500}
            onCommit={(mobilitySpeed) => c.setLive({ mobilitySpeed })}
          />
        </Row>
      </Section>

      <Section title="Signature verification">
        <Select<SignatureChoice>
          label="Signature verification"
          value={c.signatureChoice}
          options={[
            { value: 'auto', label: `Auto (full up to ${FULL_VERIFICATION_MAX_NODES} nodes)` },
            { value: 'full', label: 'Full' },
            { value: 'fast', label: 'Fast (cached)' },
          ]}
          onChange={(v) => c.setStructural({}, v)}
        />
        <p className="mt-1.5 text-[11px] leading-snug text-muted" data-testid="signature-mode">
          In use:{' '}
          <strong className={mode === 'full' ? 'text-primary' : 'text-warning'}>
            {mode === 'full' ? 'Full' : 'Fast (cached)'}
          </strong>
          .{' '}
          {mode === 'full'
            ? 'Every envelope, card and handshake signature is created and verified with Ed25519.'
            : 'Verification results are cached (signatures made inside this simulator are recorded as valid; anything else is still verified), and SYNC_REQUEST / SYNC_RESPONSE envelopes carry an unchecked placeholder signature. Routing results are identical; only CPU cost differs.'}
        </p>
      </Section>

      <Section title="Tools">
        <div className="flex flex-wrap gap-1.5">
          {TOOLS.map((t) => (
            <Button key={t.tool} active={c.tool === t.tool} onClick={() => c.setTool(t.tool)} title={t.hint}>
              {t.label}
            </Button>
          ))}
        </div>
        <p className="mt-1.5 min-h-8 text-[11px] leading-snug text-muted">
          {c.tool === 'pick-target' ? 'Click the node that should receive the message.' : activeTool?.hint}
          {c.tool === 'connect' && c.connectFrom !== null && ` First node: ${sim.nodes[c.connectFrom]?.label}.`}
        </p>
        <div className="mt-1.5 flex flex-wrap gap-1.5">
          <Button onClick={() => c.act((x) => x.clearPartitions())} disabled={sim.partitions.length === 0}>
            Heal partitions
          </Button>
          <Button onClick={() => c.clearLinkOverrides()} disabled={sim.manualLinks.size === 0}>
            Clear manual links
          </Button>
          <Button onClick={() => c.requestFit()}>Fit view</Button>
        </div>
        <Row label="Show control frames" hint="Handshake and sync frames, drawn as small grey squares.">
          <input
            type="checkbox"
            checked={c.showControlFrames}
            onChange={(e) => c.setShowControlFrames(e.target.checked)}
          />
        </Row>
      </Section>
    </aside>
  );
}

function SeedInput({ seed, onCommit }: { seed: string; onCommit: (seed: string) => void }) {
  return (
    <input
      type="text"
      aria-label="Seed"
      defaultValue={seed}
      spellCheck={false}
      className="w-32 rounded border border-line bg-bg px-1.5 py-0.5 font-mono text-xs text-ink"
      onBlur={(e) => {
        const v = e.target.value.trim();
        if (v && v !== seed) onCommit(v);
      }}
      onKeyDown={(e) => {
        if (e.key === 'Enter') (e.target as HTMLInputElement).blur();
      }}
    />
  );
}
