import { DISCLAIMER } from '../engine';
import { formatTime } from './colors';
import { SCENARIOS } from './controller';
import { Button, Select, useController } from './widgets';

const SPEEDS = [0.1, 0.25, 0.5, 1, 2, 5, 10, 50, 200];

export function TopBar() {
  const c = useController();
  const scenario = c.scenarioId ? SCENARIOS.find((s) => s.id === c.scenarioId) : null;
  return (
    <header className="border-b border-line bg-surface">
      <div className="flex flex-wrap items-center gap-x-4 gap-y-2 px-3 py-2">
        <div className="flex items-baseline gap-2">
          <h1 className="text-sm font-semibold">DisasterMesh</h1>
          <span className="text-xs text-muted">network simulator · DMP v1</span>
        </div>

        <div className="flex items-center gap-1.5">
          <Button variant="primary" onClick={() => c.toggle()} title="Pause / resume (Space)">
            {c.running ? 'Pause' : 'Run'}
          </Button>
          <Button
            onClick={() => c.step()}
            title="Process exactly one event. Simulated time jumps to that event, which can be far ahead when the network is idle."
          >
            Step
          </Button>
          <Button onClick={() => c.reset()} title="Rebuild the network from the seed and settings">
            Reset
          </Button>
          <label className="ml-1 flex items-center gap-1 text-xs text-muted">
            Speed
            <Select
              label="Simulation speed"
              value={String(c.speed)}
              options={SPEEDS.map((s) => ({ value: String(s), label: `${s}×` }))}
              onChange={(v) => c.setSpeed(Number(v))}
            />
          </label>
        </div>

        <div className="flex items-center gap-2 text-xs">
          <span className="text-muted">Simulated time</span>
          <span className="font-mono tabular" aria-live="off">
            {formatTime(c.sim.now)}
          </span>
          <span className="text-muted">
            {c.sim.pendingEvents} pending event{c.sim.pendingEvents === 1 ? '' : 's'}
          </span>
          {c.behind && c.running && (
            <span className="text-warning" title="The browser cannot keep up with this speed; results are unaffected.">
              catching up
            </span>
          )}
        </div>

        <div className="ml-auto flex items-center gap-2">
          <label className="flex items-center gap-1 text-xs text-muted">
            Scenario
            <Select
              label="Scenario"
              value={c.scenarioId ?? 'custom'}
              options={[
                { value: 'custom', label: 'Custom network' },
                ...SCENARIOS.map((s) => ({ value: s.id, label: s.name })),
              ]}
              onChange={(v) => c.selectScenario(v === 'custom' ? null : v)}
            />
          </label>
          <Button
            onClick={() => c.exportDownload()}
            title="Download config, seed, metrics, per-message outcomes and log"
          >
            Export JSON
          </Button>
        </div>
      </div>

      <p
        role="note"
        className="border-t border-line bg-bg px-3 py-1 text-xs text-warning"
        data-testid="model-disclaimer"
      >
        <strong className="font-semibold">Model, not measurement.</strong> {DISCLAIMER}
        {scenario && <span className="text-muted"> · Scenario: {scenario.description}</span>}
      </p>
    </header>
  );
}
