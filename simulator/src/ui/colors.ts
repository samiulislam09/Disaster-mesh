import { SosStatus } from '../protocol';
import type { MessageRecord, SimNode } from '../engine';

export const COLORS = {
  bg: '#0B1412',
  surface: '#16231F',
  line: '#2A3F39',
  primary: '#22C55E',
  emergency: '#DC2626',
  warning: '#F59E0B',
  ink: '#F8FAFC',
  muted: '#94A3B8',
  sender: '#38BDF8',
  receiver: '#C084FC',
  idle: '#64748B',
  disconnected: '#334155',
} as const;

export type NodeRole = 'failed' | 'emergency' | 'sender' | 'receiver' | 'relay' | 'disconnected' | 'idle';

export const ROLE_LEGEND: Array<{ role: NodeRole; label: string; hint: string }> = [
  { role: 'sender', label: 'Sender', hint: 'author of the selected message' },
  { role: 'receiver', label: 'Receiver', hint: 'recipient of the selected message' },
  { role: 'relay', label: 'Relay', hint: 'holds or has forwarded the selected message' },
  { role: 'emergency', label: 'Emergency sender', hint: 'has an active SOS of its own' },
  { role: 'disconnected', label: 'Disconnected', hint: 'no links' },
  { role: 'failed', label: 'Failed', hint: 'device is down' },
  { role: 'idle', label: 'Connected, idle', hint: '' },
];

export function hasActiveSos(node: SimNode): boolean {
  for (const e of node.emergencies.values()) {
    if (e.authorIdHex === node.identity.deviceIdHex && e.status < SosStatus.RESOLVED_BY_SENDER) return true;
  }
  return false;
}

export function roleOf(node: SimNode, selected: MessageRecord | null, linked: boolean): NodeRole {
  if (node.failed) return 'failed';
  if (hasActiveSos(node)) return 'emergency';
  if (selected) {
    if (selected.from === node.index) return 'sender';
    if (selected.to === node.index) return 'receiver';
    if (node.store.has(selected.id) || selected.forwarders.has(node.index)) return 'relay';
  }
  return linked ? 'idle' : 'disconnected';
}

export function roleColor(role: NodeRole): string {
  switch (role) {
    case 'failed':
      return COLORS.warning;
    case 'emergency':
      return COLORS.emergency;
    case 'sender':
      return COLORS.sender;
    case 'receiver':
      return COLORS.receiver;
    case 'relay':
      return COLORS.primary;
    case 'disconnected':
      return COLORS.disconnected;
    default:
      return COLORS.idle;
  }
}

export function formatTime(ms: number): string {
  const total = Math.floor(ms);
  const h = Math.floor(total / 3_600_000);
  const m = Math.floor((total % 3_600_000) / 60_000);
  const s = Math.floor((total % 60_000) / 1000);
  const milli = total % 1000;
  const base = `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}.${String(milli).padStart(3, '0')}`;
  return h > 0 ? `${h}:${base}` : base;
}

export function formatBytes(n: number): string {
  if (n < 1024) return `${n} B`;
  if (n < 1024 * 1024) return `${(n / 1024).toFixed(1)} KiB`;
  return `${(n / 1024 / 1024).toFixed(2)} MiB`;
}

export const shortId = (id: string): string => id.substring(0, 8);
