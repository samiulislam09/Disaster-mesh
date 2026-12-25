/**
 * Owns the Simulation instance and the interactive run loop. Deliberately not
 * a React state object: the engine mutates in place, the canvas redraws from
 * it every animation frame, and the panels re-render on a throttled tick.
 */
import {
  DEFAULT_CONFIG,
  SCENARIOS,
  Simulation,
  exportJson,
  scenarioById,
  type LiveSetting,
  type SimConfig,
} from '../engine';

export type Tool = 'select' | 'connect' | 'partition' | 'add' | 'pick-target';
export type SignatureChoice = 'auto' | 'full' | 'fast';

/** Networks up to this size default to full signing and verification. */
export const FULL_VERIFICATION_MAX_NODES = 30;
const FRAME_BUDGET_MS = 14;
const PANEL_INTERVAL_MS = 160;

export class Controller {
  sim: Simulation;
  settings: SimConfig = { ...DEFAULT_CONFIG };
  signatureChoice: SignatureChoice = 'auto';
  scenarioId: string | null = null;
  running = false;
  speed = 1;
  selectedNode: number | null = null;
  /** Counts explicit node selections, so the details panel can switch to the node tab. */
  selectionSeq = 0;
  selectedMessage: string | null = null;
  followLatest = true;
  tool: Tool = 'select';
  connectFrom: number | null = null;
  dmTarget: number | null = null;
  showControlFrames = true;
  /** True while the browser cannot keep up with the requested speed. */
  behind = false;
  /** Bumped whenever the view should be re-fitted to the network. */
  fitRequest = 0;

  private listeners = new Set<() => void>();
  private tick = 0;
  private raf = 0;
  private lastFrame = 0;
  private lastNotify = 0;
  private stopAt: number | null = null;
  private clock = 0;

  constructor() {
    this.sim = this.build();
  }

  // ---- subscription (useSyncExternalStore) ----
  subscribe = (fn: () => void): (() => void) => {
    this.listeners.add(fn);
    return () => this.listeners.delete(fn);
  };
  getSnapshot = (): number => this.tick;
  notify = (): void => {
    this.tick++;
    for (const fn of this.listeners) fn();
  };

  // ---- construction ----
  resolvedSignatureMode(): 'full' | 'fast' {
    if (this.signatureChoice !== 'auto') return this.signatureChoice;
    return this.settings.nodeCount <= FULL_VERIFICATION_MAX_NODES ? 'full' : 'fast';
  }

  private build(): Simulation {
    const config: SimConfig = { ...this.settings, signatureMode: this.resolvedSignatureMode() };
    const sim = new Simulation(config);
    if (this.scenarioId) {
      const def = scenarioById(this.scenarioId);
      def.script(sim);
      this.stopAt = def.durationMs;
    } else {
      this.stopAt = null;
    }
    return sim;
  }

  /** Rebuilds the simulation from the current settings (and scenario script). */
  reset(): void {
    this.pause();
    this.sim = this.build();
    this.clock = 0;
    this.selectedNode = null;
    this.selectedMessage = null;
    this.followLatest = true;
    this.connectFrom = null;
    this.dmTarget = null;
    this.behind = false;
    this.fitRequest++;
    this.notify();
  }

  selectScenario(id: string | null): void {
    this.scenarioId = id;
    if (id) {
      const def = scenarioById(id);
      this.settings = { ...DEFAULT_CONFIG, ...def.config };
      this.signatureChoice = def.config.signatureMode ?? 'auto';
    }
    this.reset();
  }

  /** Settings that need a rebuild: node count, layout, seed, area, signature mode. */
  setStructural(change: Partial<SimConfig>, signature?: SignatureChoice): void {
    this.settings = { ...this.settings, ...change };
    if (signature) this.signatureChoice = signature;
    this.reset();
  }

  /** Settings that apply to the running simulation immediately. */
  setLive(change: Partial<Pick<SimConfig, LiveSetting>>): void {
    this.settings = { ...this.settings, ...change };
    this.sim.updateConfig(change);
    this.notify();
  }

  // ---- run loop ----
  play(): void {
    if (this.running) return;
    this.running = true;
    this.lastFrame = performance.now();
    this.raf = requestAnimationFrame(this.frame);
    this.notify();
  }

  pause(): void {
    if (!this.running) return;
    this.running = false;
    cancelAnimationFrame(this.raf);
    this.notify();
  }

  toggle(): void {
    if (this.running) this.pause();
    else this.play();
  }

  step(): void {
    this.pause();
    this.sim.step();
    this.afterAdvance();
    this.notify();
  }

  setSpeed(speed: number): void {
    this.speed = speed;
    this.notify();
  }

  private frame = (ts: number): void => {
    if (!this.running) return;
    const dt = Math.min(100, ts - this.lastFrame);
    this.lastFrame = ts;
    // Fractional accumulator: the engine clock is integer milliseconds.
    this.clock = Math.max(this.clock, this.sim.now) + dt * this.speed;
    let target = Math.floor(this.clock);
    if (this.stopAt !== null && this.sim.now < this.stopAt && target >= this.stopAt) target = this.stopAt;
    const started = performance.now();
    const reached = this.sim.runUntil(target, () => performance.now() - started > FRAME_BUDGET_MS);
    this.behind = !reached;
    if (!reached || target === this.stopAt) this.clock = this.sim.now;
    this.afterAdvance();
    if (this.stopAt !== null && reached && this.sim.now === this.stopAt) {
      // End of the scripted scenario: pause once; the user may continue.
      this.stopAt = null;
      this.running = false;
      this.notify();
      return;
    }
    if (ts - this.lastNotify > PANEL_INTERVAL_MS) {
      this.lastNotify = ts;
      this.notify();
    }
    this.raf = requestAnimationFrame(this.frame);
  };

  private afterAdvance(): void {
    if (this.followLatest) {
      const order = this.sim.messageOrder;
      for (let i = order.length - 1; i >= 0; i--) {
        const rec = this.sim.messages.get(order[i]!)!;
        if (!rec.system) {
          this.selectedMessage = rec.id;
          break;
        }
      }
    }
  }

  // ---- selection and tools ----
  selectNode(index: number | null): void {
    this.selectedNode = index;
    if (index !== null) this.selectionSeq++;
    this.notify();
  }

  selectMessage(id: string | null): void {
    this.selectedMessage = id;
    this.followLatest = false;
    this.notify();
  }

  setFollowLatest(on: boolean): void {
    this.followLatest = on;
    if (on) this.afterAdvance();
    this.notify();
  }

  setDmTarget(index: number | null): void {
    this.dmTarget = index;
    this.notify();
  }

  setShowControlFrames(on: boolean): void {
    this.showControlFrames = on;
    this.notify();
  }

  requestFit(): void {
    this.fitRequest++;
    this.notify();
  }

  setTool(tool: Tool): void {
    this.tool = tool;
    this.connectFrom = null;
    this.notify();
  }

  /** Canvas reports a click on a node; behaviour depends on the active tool. */
  nodeClicked(index: number): void {
    if (this.tool === 'connect') {
      if (this.connectFrom === null || this.connectFrom === index) {
        this.connectFrom = this.connectFrom === index ? null : index;
      } else {
        this.toggleLink(this.connectFrom, index);
        this.connectFrom = null;
      }
    } else if (this.tool === 'pick-target') {
      if (index !== this.selectedNode) this.dmTarget = index;
      this.tool = 'select';
    } else {
      this.selectedNode = index;
      this.selectionSeq++;
    }
    this.notify();
  }

  /** Connected → force down; not connected → force up. */
  toggleLink(a: number, b: number): void {
    this.sim.setManualLink(a, b, this.sim.hasLink(a, b) ? 'down' : 'up');
    this.notify();
  }

  clearLinkOverrides(): void {
    for (const key of [...this.sim.manualLinks.keys()]) this.sim.setManualLink(key >> 10, key & 1023, null);
    this.notify();
  }

  // ---- actions ----
  act<T>(fn: (sim: Simulation) => T): T {
    const result = fn(this.sim);
    this.afterAdvance();
    this.notify();
    return result;
  }

  exportDownload(): void {
    const json = exportJson(this.sim, this.scenarioId);
    const blob = new Blob([json], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `disastermesh-sim-${this.scenarioId ?? 'custom'}-${this.sim.config.seed}.json`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }

  dispose(): void {
    cancelAnimationFrame(this.raf);
    this.running = false;
    this.listeners.clear();
  }
}

export { SCENARIOS };
