import { useState } from 'react';
import type { LogEntry, LogKind } from '../engine';
import { formatTime, shortId } from './colors';
import { Select, useController } from './widgets';

type Group = 'all' | 'messages' | 'links' | 'problems' | 'sos';
const GROUPS: Record<Exclude<Group, 'all'>, LogKind[]> = {
  messages: ['create', 'send', 'accept', 'deliver', 'state', 'store', 'purge', 'confirm', 'offer', 'want'],
  links: ['link_up', 'link_down', 'handshake_ok', 'handshake_fail', 'node_fail', 'node_recover', 'info'],
  problems: ['reject', 'lost', 'retry', 'evict', 'expire', 'handshake_fail'],
  sos: ['sos'],
};
const MAX_ROWS = 250;

const KIND_COLOR: Partial<Record<LogKind, string>> = {
  deliver: 'text-primary',
  handshake_ok: 'text-primary',
  reject: 'text-warning',
  lost: 'text-warning',
  retry: 'text-warning',
  evict: 'text-warning',
  expire: 'text-warning',
  handshake_fail: 'text-warning',
  node_fail: 'text-warning',
  sos: 'text-emergency',
};

export function LogPanel() {
  const c = useController();
  const sim = c.sim;
  const [group, setGroup] = useState<Group>('all');
  const [onlyNode, setOnlyNode] = useState(false);
  const [onlyMessage, setOnlyMessage] = useState(false);
  const [query, setQuery] = useState('');

  const kinds = group === 'all' ? null : new Set(GROUPS[group]);
  const q = query.trim().toLowerCase();
  const label = (i: number | undefined): string => (i === undefined || i < 0 ? '' : (sim.nodes[i]?.label ?? '?'));
  const matches = (e: LogEntry): boolean => {
    if (kinds && !kinds.has(e.kind)) return false;
    if (onlyNode && c.selectedNode !== null && e.node !== c.selectedNode && e.peer !== c.selectedNode) return false;
    if (onlyMessage && c.selectedMessage && e.msg !== c.selectedMessage) return false;
    if (q) {
      const hay =
        `${e.kind} ${label(e.node)} ${label(e.peer)} ${e.type ?? ''} ${e.msg ?? ''} ${e.detail ?? ''}`.toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  };
  const filtered = Boolean(kinds || (onlyNode && c.selectedNode !== null) || (onlyMessage && c.selectedMessage) || q);
  // Newest first; scan backwards so large logs stay cheap.
  const rows: LogEntry[] = [];
  for (let i = sim.log.length - 1; i >= 0 && rows.length < MAX_ROWS; i--) {
    const e = sim.log[i]!;
    if (matches(e)) rows.push(e);
  }

  return (
    <section className="flex h-56 shrink-0 flex-col border-t border-line bg-surface" aria-label="Routing log">
      <div className="flex flex-wrap items-center gap-x-3 gap-y-1 border-b border-line px-3 py-1.5 text-xs">
        <h2 className="text-[11px] font-semibold tracking-wide text-muted uppercase">Routing log</h2>
        <Select<Group>
          label="Log filter"
          value={group}
          options={[
            { value: 'all', label: 'All events' },
            { value: 'messages', label: 'Message flow' },
            { value: 'links', label: 'Links and devices' },
            { value: 'problems', label: 'Rejections, loss, expiry' },
            { value: 'sos', label: 'SOS' },
          ]}
          onChange={setGroup}
        />
        <label className="flex items-center gap-1 text-muted">
          <input type="checkbox" checked={onlyNode} onChange={(e) => setOnlyNode(e.target.checked)} />
          selected node
        </label>
        <label className="flex items-center gap-1 text-muted">
          <input type="checkbox" checked={onlyMessage} onChange={(e) => setOnlyMessage(e.target.checked)} />
          selected message
        </label>
        <input
          aria-label="Search the log"
          placeholder="Search…"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          className="w-36 rounded border border-line bg-bg px-1.5 py-0.5 text-xs"
        />
        <span className="ml-auto text-muted tabular">
          {filtered ? `${rows.length}${rows.length >= MAX_ROWS ? '+' : ''} matching of ` : ''}
          {sim.log.length} entries{sim.logDropped > 0 ? ` (+${sim.logDropped} older dropped)` : ''} · newest first
        </span>
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto px-3 py-1 font-mono text-[11px] leading-[1.45]">
        {rows.length === 0 && <p className="py-2 font-sans text-xs text-muted">No matching entries.</p>}
        {rows.map((e) => (
          <div key={e.seq} className="flex gap-2 whitespace-nowrap">
            <span className="w-20 shrink-0 text-muted tabular">{formatTime(e.t)}</span>
            <span className={`w-28 shrink-0 ${KIND_COLOR[e.kind] ?? 'text-ink'}`}>{e.kind}</span>
            <span className="w-20 shrink-0">
              {e.node >= 0 && (
                <button type="button" className="hover:underline" onClick={() => c.selectNode(e.node)}>
                  {label(e.node)}
                </button>
              )}
              {e.peer !== undefined && <span className="text-muted"> ↔ {label(e.peer)}</span>}
            </span>
            <span className="w-36 shrink-0 text-muted">{e.type?.replace(/_/g, ' ').toLowerCase()}</span>
            <span className="w-20 shrink-0">
              {e.msg && (
                <button type="button" className="hover:underline" onClick={() => c.selectMessage(e.msg!)}>
                  {shortId(e.msg)}
                </button>
              )}
            </span>
            <span className="text-muted">{e.detail}</span>
          </div>
        ))}
      </div>
    </section>
  );
}
