import { useEffect, useState, useSyncExternalStore } from 'react';
import { ROLE_LEGEND, roleColor, COLORS } from './colors';
import { Controller } from './controller';
import { Inspector } from './Inspector';
import { LogPanel } from './LogPanel';
import { MessagesPanel } from './MessagesPanel';
import { MetricsPanel } from './MetricsPanel';
import { NetworkCanvas } from './NetworkCanvas';
import { SettingsPanel } from './SettingsPanel';
import { TopBar } from './TopBar';
import { ControllerContext } from './widgets';

type Tab = 'node' | 'messages' | 'metrics';

export function App() {
  const [controller] = useState(() => new Controller());
  const [tab, setTab] = useState<Tab>('node');
  // Picking a node on the canvas (or a peer in the inspector) shows that node,
  // whichever tab was open.
  const selectionSeq = useSyncExternalStore(controller.subscribe, () => controller.selectionSeq);
  const [seenSelection, setSeenSelection] = useState(selectionSeq);
  if (selectionSeq !== seenSelection) {
    setSeenSelection(selectionSeq);
    setTab('node');
  }

  useEffect(() => {
    const onKey = (e: KeyboardEvent): void => {
      const el = e.target as HTMLElement | null;
      if (el && ['INPUT', 'SELECT', 'TEXTAREA', 'BUTTON'].includes(el.tagName)) return;
      if (e.code === 'Space') {
        e.preventDefault();
        controller.toggle();
      } else if (e.key === 'Escape') {
        controller.setTool('select');
      }
    };
    window.addEventListener('keydown', onKey);
    return () => {
      window.removeEventListener('keydown', onKey);
      controller.pause();
    };
  }, [controller]);

  return (
    <ControllerContext.Provider value={controller}>
      <div className="flex h-full flex-col">
        <TopBar />
        <div className="flex min-h-0 flex-1">
          <SettingsPanel />
          <main className="flex min-w-0 flex-1 flex-col">
            <div className="relative min-h-0 flex-1">
              <NetworkCanvas controller={controller} />
              <Legend />
            </div>
            <LogPanel />
          </main>
          <aside className="flex w-[22rem] shrink-0 flex-col border-l border-line bg-surface" aria-label="Details">
            <div role="tablist" className="flex border-b border-line">
              {(
                [
                  ['node', 'Node'],
                  ['messages', 'Messages'],
                  ['metrics', 'Metrics'],
                ] as const
              ).map(([id, label]) => (
                <button
                  key={id}
                  role="tab"
                  type="button"
                  aria-selected={tab === id}
                  onClick={() => setTab(id)}
                  className={`flex-1 px-2 py-1.5 text-xs ${
                    tab === id
                      ? 'border-b-2 border-primary text-ink'
                      : 'border-b-2 border-transparent text-muted hover:text-ink'
                  }`}
                >
                  {label}
                </button>
              ))}
            </div>
            <div className="min-h-0 flex-1 overflow-y-auto" role="tabpanel">
              {tab === 'node' && <Inspector />}
              {tab === 'messages' && <MessagesPanel />}
              {tab === 'metrics' && <MetricsPanel />}
            </div>
          </aside>
        </div>
      </div>
    </ControllerContext.Provider>
  );
}

function Legend() {
  return (
    <div className="pointer-events-none absolute bottom-2 left-2 rounded border border-line bg-surface/90 px-2.5 py-2 text-[11px]">
      <ul className="grid grid-cols-2 gap-x-4 gap-y-0.5">
        {ROLE_LEGEND.map((r) => (
          <li key={r.role} className="flex items-center gap-1.5" title={r.hint}>
            <svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true">
              {r.role === 'disconnected' ? (
                <circle cx="6" cy="6" r="4.2" fill="none" stroke={COLORS.idle} strokeWidth="1.5" />
              ) : r.role === 'failed' ? (
                <>
                  <circle cx="6" cy="6" r="4.2" fill="#1f2937" stroke={COLORS.warning} strokeWidth="1.5" />
                  <path d="M3.8 3.8 8.2 8.2M8.2 3.8 3.8 8.2" stroke={COLORS.warning} strokeWidth="1.2" />
                </>
              ) : (
                <circle cx="6" cy="6" r="5" fill={roleColor(r.role)} />
              )}
            </svg>
            {r.label}
          </li>
        ))}
      </ul>
      <ul className="mt-1.5 flex flex-wrap gap-x-3 gap-y-0.5 border-t border-line pt-1.5 text-muted">
        <li className="flex items-center gap-1">
          <span className="inline-block h-2 w-2 rounded-full bg-primary" /> message in flight
        </li>
        <li className="flex items-center gap-1">
          <span className="inline-block h-2 w-2 rounded-full bg-emergency" /> SOS in flight
        </li>
        <li className="flex items-center gap-1">
          <span className="inline-block h-2 w-2 rounded-full bg-warning" /> frame lost
        </li>
        <li className="flex items-center gap-1">
          <span className="inline-block h-2.5 w-2.5 rounded-full border border-muted" /> holding messages
        </li>
        <li className="flex items-center gap-1">
          <span className="inline-block w-4 border-t border-dashed border-warning" /> partition
        </li>
      </ul>
    </div>
  );
}
