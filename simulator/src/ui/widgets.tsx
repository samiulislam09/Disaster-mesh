import { createContext, useContext, useState, useSyncExternalStore, type ReactNode } from 'react';
import type { Controller } from './controller';

export const ControllerContext = createContext<Controller | null>(null);

/** Subscribes the calling component to the controller's throttled tick. */
export function useController(): Controller {
  const c = useContext(ControllerContext);
  if (!c) throw new Error('ControllerContext missing');
  useSyncExternalStore(c.subscribe, c.getSnapshot);
  return c;
}

export function Section({ title, children, aside }: { title: string; children: ReactNode; aside?: ReactNode }) {
  return (
    <section className="border-b border-line px-3 py-2.5">
      <div className="mb-1.5 flex items-center justify-between">
        <h2 className="text-[11px] font-semibold tracking-wide text-muted uppercase">{title}</h2>
        {aside}
      </div>
      {children}
    </section>
  );
}

export function Button({
  children,
  onClick,
  variant = 'default',
  disabled,
  title,
  active,
}: {
  children: ReactNode;
  onClick: () => void;
  variant?: 'default' | 'primary' | 'emergency';
  disabled?: boolean;
  title?: string;
  active?: boolean;
}) {
  const style =
    variant === 'primary'
      ? 'bg-primary text-bg hover:brightness-110 font-semibold'
      : variant === 'emergency'
        ? 'bg-emergency text-ink hover:brightness-110 font-semibold'
        : active
          ? 'bg-surface-2 text-ink ring-1 ring-primary'
          : 'bg-surface-2 text-ink hover:bg-line';
  return (
    <button
      type="button"
      title={title}
      disabled={disabled}
      onClick={onClick}
      aria-pressed={active}
      className={`rounded px-2 py-1 text-xs whitespace-nowrap transition disabled:cursor-not-allowed disabled:opacity-40 ${style}`}
    >
      {children}
    </button>
  );
}

export function Row({ label, children, hint }: { label: string; children: ReactNode; hint?: string }) {
  return (
    <label className="flex items-center justify-between gap-2 py-0.5" title={hint}>
      <span className="shrink-0 text-xs text-muted">{label}</span>
      <span className="flex min-w-0 items-center gap-1.5">{children}</span>
    </label>
  );
}

/** Numeric text input that commits on blur or Enter and clamps to [min, max]. */
export function NumberInput({
  value,
  min,
  max,
  step = 1,
  onCommit,
  width = 'w-16',
}: {
  value: number;
  min: number;
  max: number;
  step?: number;
  onCommit: (v: number) => void;
  width?: string;
}) {
  return <NumberDraft key={value} value={value} min={min} max={max} step={step} onCommit={onCommit} width={width} />;
}

function NumberDraft({
  value,
  min,
  max,
  step,
  onCommit,
  width,
}: {
  value: number;
  min: number;
  max: number;
  step: number;
  onCommit: (v: number) => void;
  width: string;
}) {
  const [draft, setDraft] = useState(String(value));
  const commit = (): void => {
    const v = Number(draft);
    if (!Number.isFinite(v)) return setDraft(String(value));
    const clamped = Math.min(max, Math.max(min, v));
    setDraft(String(clamped));
    if (clamped !== value) onCommit(clamped);
  };
  return (
    <input
      type="number"
      className={`${width} rounded border border-line bg-bg px-1.5 py-0.5 text-right text-xs text-ink tabular`}
      value={draft}
      min={min}
      max={max}
      step={step}
      onChange={(e) => setDraft(e.target.value)}
      onBlur={commit}
      onKeyDown={(e) => {
        if (e.key === 'Enter') commit();
      }}
    />
  );
}

export function Select<T extends string>({
  value,
  options,
  onChange,
  label,
}: {
  value: T;
  options: Array<{ value: T; label: string }>;
  onChange: (v: T) => void;
  label?: string;
}) {
  return (
    <select
      aria-label={label}
      className="max-w-full rounded border border-line bg-bg px-1.5 py-0.5 text-xs text-ink"
      value={value}
      onChange={(e) => onChange(e.target.value as T)}
    >
      {options.map((o) => (
        <option key={o.value} value={o.value}>
          {o.label}
        </option>
      ))}
    </select>
  );
}

export function KeyValue({ k, v, mono }: { k: string; v: ReactNode; mono?: boolean }) {
  return (
    <div className="flex justify-between gap-3 py-px">
      <span className="shrink-0 text-muted">{k}</span>
      <span className={`min-w-0 text-right break-all tabular ${mono ? 'font-mono text-[11px]' : ''}`}>{v}</span>
    </div>
  );
}
