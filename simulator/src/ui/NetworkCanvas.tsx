import { useEffect, useRef } from 'react';
import { MessageType } from '../protocol';
import type { Controller } from './controller';
import { COLORS, roleColor, roleOf } from './colors';

interface View {
  scale: number;
  ox: number;
  oy: number;
}

type Drag =
  | { kind: 'pan'; sx: number; sy: number; ox: number; oy: number; moved: boolean }
  | { kind: 'node'; index: number; moved: boolean; sx: number; sy: number }
  | { kind: 'partition'; x1: number; y1: number; x2: number; y2: number };

const NODE_RADIUS_PX = 7;

/**
 * Canvas renderer for the network: pan (drag background), zoom (wheel), drag
 * nodes, draw partitions, pick nodes. It reads the engine directly on every
 * animation frame, so it stays smooth at 500 nodes without React re-renders.
 */
export function NetworkCanvas({ controller }: { controller: Controller }) {
  const canvasRef = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const canvas = canvasRef.current!;
    const ctx = canvas.getContext('2d')!;
    const view: View = { scale: 1, ox: 0, oy: 0 };
    let drag: Drag | null = null;
    let hover: number | null = null;
    let fitSeen = -1;
    let raf = 0;
    let width = 0;
    let height = 0;

    const toWorld = (sx: number, sy: number): [number, number] => [
      (sx - view.ox) / view.scale,
      (sy - view.oy) / view.scale,
    ];

    const fit = (): void => {
      const nodes = controller.sim.nodes;
      let minX = 0;
      let minY = 0;
      let maxX = controller.sim.config.areaWidth;
      let maxY = controller.sim.config.areaHeight;
      for (const n of nodes) {
        minX = Math.min(minX, n.x);
        minY = Math.min(minY, n.y);
        maxX = Math.max(maxX, n.x);
        maxY = Math.max(maxY, n.y);
      }
      // Leave room for the legend at the bottom-left of the canvas.
      const padX = 40;
      const padTop = 30;
      const padBottom = 150;
      const availW = Math.max(50, width - 2 * padX);
      const availH = Math.max(50, height - padTop - padBottom);
      view.scale = Math.max(0.05, Math.min(availW / Math.max(1, maxX - minX), availH / Math.max(1, maxY - minY)));
      view.ox = padX + (availW - (maxX - minX) * view.scale) / 2 - minX * view.scale;
      view.oy = padTop + (availH - (maxY - minY) * view.scale) / 2 - minY * view.scale;
    };

    const resize = (): void => {
      const rect = canvas.getBoundingClientRect();
      const dpr = window.devicePixelRatio || 1;
      width = rect.width;
      height = rect.height;
      canvas.width = Math.max(1, Math.round(width * dpr));
      canvas.height = Math.max(1, Math.round(height * dpr));
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      if (fitSeen !== controller.fitRequest || fitSeen === -1) {
        fitSeen = controller.fitRequest;
        fit();
      }
    };
    const observer = new ResizeObserver(resize);
    observer.observe(canvas);
    resize();

    const nodeAt = (sx: number, sy: number): number | null => {
      const nodes = controller.sim.nodes;
      let best: number | null = null;
      let bestD = (NODE_RADIUS_PX + 6) ** 2;
      for (const n of nodes) {
        const dx = n.x * view.scale + view.ox - sx;
        const dy = n.y * view.scale + view.oy - sy;
        const d = dx * dx + dy * dy;
        if (d < bestD) {
          bestD = d;
          best = n.index;
        }
      }
      return best;
    };

    const pos = (e: PointerEvent | WheelEvent): [number, number] => {
      const rect = canvas.getBoundingClientRect();
      return [e.clientX - rect.left, e.clientY - rect.top];
    };

    const onDown = (e: PointerEvent): void => {
      const [sx, sy] = pos(e);
      try {
        canvas.setPointerCapture(e.pointerId);
      } catch {
        // Synthetic pointer events have no active pointer to capture; dragging still works inside the canvas.
      }
      const hit = nodeAt(sx, sy);
      const tool = controller.tool;
      if (tool === 'partition') {
        const [x, y] = toWorld(sx, sy);
        drag = { kind: 'partition', x1: x, y1: y, x2: x, y2: y };
      } else if (hit !== null) {
        drag = { kind: 'node', index: hit, moved: false, sx, sy };
      } else {
        drag = { kind: 'pan', sx, sy, ox: view.ox, oy: view.oy, moved: false };
      }
    };

    const onMove = (e: PointerEvent): void => {
      const [sx, sy] = pos(e);
      if (!drag) {
        hover = nodeAt(sx, sy);
        canvas.style.cursor = hover !== null ? 'pointer' : controller.tool === 'select' ? 'grab' : 'crosshair';
        return;
      }
      if (drag.kind === 'pan') {
        if (Math.abs(sx - drag.sx) + Math.abs(sy - drag.sy) > 3) drag.moved = true;
        view.ox = drag.ox + (sx - drag.sx);
        view.oy = drag.oy + (sy - drag.sy);
      } else if (drag.kind === 'node') {
        if (Math.abs(sx - drag.sx) + Math.abs(sy - drag.sy) > 3) drag.moved = true;
        if (drag.moved && controller.tool === 'select') {
          const [x, y] = toWorld(sx, sy);
          controller.sim.moveNode(drag.index, x, y);
        }
      } else {
        [drag.x2, drag.y2] = toWorld(sx, sy);
      }
    };

    const onUp = (e: PointerEvent): void => {
      const [sx, sy] = pos(e);
      const d = drag;
      drag = null;
      if (!d) return;
      if (d.kind === 'node') {
        if (!d.moved || controller.tool !== 'select') controller.nodeClicked(d.index);
        else controller.notify();
      } else if (d.kind === 'pan') {
        if (!d.moved) {
          if (controller.tool === 'add') {
            const [x, y] = toWorld(sx, sy);
            if (controller.sim.nodes.length < 500) {
              const index = controller.act((sim) => sim.addNode(x, y));
              controller.selectNode(index);
            }
          } else if (controller.tool === 'select') {
            controller.selectNode(null);
          }
        }
      } else if (Math.hypot(d.x2 - d.x1, d.y2 - d.y1) * view.scale > 12) {
        controller.act((sim) => sim.addPartition(d.x1, d.y1, d.x2, d.y2));
      }
    };

    const onWheel = (e: WheelEvent): void => {
      e.preventDefault();
      const [sx, sy] = pos(e);
      const factor = Math.exp(-e.deltaY * 0.0015);
      const next = Math.min(8, Math.max(0.05, view.scale * factor));
      const [wx, wy] = toWorld(sx, sy);
      view.scale = next;
      view.ox = sx - wx * next;
      view.oy = sy - wy * next;
    };

    canvas.addEventListener('pointerdown', onDown);
    canvas.addEventListener('pointermove', onMove);
    canvas.addEventListener('pointerup', onUp);
    canvas.addEventListener('wheel', onWheel, { passive: false });

    const draw = (): void => {
      raf = requestAnimationFrame(draw);
      if (fitSeen !== controller.fitRequest) {
        fitSeen = controller.fitRequest;
        fit();
      }
      const sim = controller.sim;
      const nodes = sim.nodes;
      const s = view.scale;
      const X = (x: number): number => x * s + view.ox;
      const Y = (y: number): number => y * s + view.oy;
      ctx.clearRect(0, 0, width, height);
      ctx.fillStyle = COLORS.bg;
      ctx.fillRect(0, 0, width, height);

      // area outline
      ctx.strokeStyle = '#17241f';
      ctx.lineWidth = 1;
      ctx.strokeRect(X(0), Y(0), sim.config.areaWidth * s, sim.config.areaHeight * s);

      const selected = controller.selectedMessage ? (sim.messages.get(controller.selectedMessage) ?? null) : null;
      const selNode = controller.selectedNode;

      // range of the selected node
      if (selNode !== null && nodes[selNode] && sim.config.autoLinks) {
        const n = nodes[selNode];
        ctx.beginPath();
        ctx.arc(X(n.x), Y(n.y), sim.config.range * s, 0, Math.PI * 2);
        ctx.fillStyle = 'rgba(34,197,94,0.05)';
        ctx.fill();
        ctx.strokeStyle = 'rgba(34,197,94,0.35)';
        ctx.setLineDash([4, 4]);
        ctx.stroke();
        ctx.setLineDash([]);
      }

      // links: authenticated solid, handshake pending dashed
      const linked = new Uint8Array(nodes.length);
      ctx.lineWidth = 1;
      ctx.strokeStyle = '#2f4a42';
      ctx.beginPath();
      const pending: number[] = [];
      for (const link of sim.links.values()) {
        linked[link.a] = 1;
        linked[link.b] = 1;
        if (!sim.isAuthenticated(link.a, link.b)) {
          pending.push(link.a, link.b);
          continue;
        }
        const a = nodes[link.a]!;
        const b = nodes[link.b]!;
        ctx.moveTo(X(a.x), Y(a.y));
        ctx.lineTo(X(b.x), Y(b.y));
      }
      ctx.stroke();
      if (pending.length > 0) {
        ctx.strokeStyle = '#3b4a57';
        ctx.setLineDash([3, 4]);
        ctx.beginPath();
        for (let i = 0; i < pending.length; i += 2) {
          const a = nodes[pending[i]!]!;
          const b = nodes[pending[i + 1]!]!;
          ctx.moveTo(X(a.x), Y(a.y));
          ctx.lineTo(X(b.x), Y(b.y));
        }
        ctx.stroke();
        ctx.setLineDash([]);
      }
      // links forced down by hand: faint amber dashes so the override stays visible
      ctx.strokeStyle = 'rgba(245,158,11,0.35)';
      ctx.setLineDash([2, 5]);
      ctx.beginPath();
      for (const [key, state] of sim.manualLinks) {
        if (state !== 'down') continue;
        const a = nodes[key >> 10];
        const b = nodes[key & 1023];
        if (!a || !b) continue;
        ctx.moveTo(X(a.x), Y(a.y));
        ctx.lineTo(X(b.x), Y(b.y));
      }
      ctx.stroke();
      ctx.setLineDash([]);

      // partitions (infinite lines)
      ctx.strokeStyle = COLORS.warning;
      ctx.lineWidth = 1.5;
      ctx.setLineDash([8, 6]);
      const far = 1e5;
      for (const p of sim.partitions) {
        const dx = p.x2 - p.x1;
        const dy = p.y2 - p.y1;
        const len = Math.hypot(dx, dy) || 1;
        ctx.beginPath();
        ctx.moveTo(X(p.x1 - (dx / len) * far), Y(p.y1 - (dy / len) * far));
        ctx.lineTo(X(p.x1 + (dx / len) * far), Y(p.y1 + (dy / len) * far));
        ctx.stroke();
      }
      if (drag && drag.kind === 'partition') {
        ctx.beginPath();
        ctx.moveTo(X(drag.x1), Y(drag.y1));
        ctx.lineTo(X(drag.x2), Y(drag.y2));
        ctx.stroke();
      }
      ctx.setLineDash([]);

      // frames in flight
      const now = sim.now;
      for (const tx of sim.transmissions) {
        if (tx.control && !controller.showControlFrames) continue;
        const a = nodes[tx.from]!;
        const b = nodes[tx.to]!;
        const span = tx.t1 - tx.t0;
        let f = span > 0 ? (now - tx.t0) / span : 1;
        if (f < 0) f = 0;
        if (f > 1) f = 1;
        if (tx.lost && f > 0.5) f = 0.5;
        const x = X(a.x + (b.x - a.x) * f);
        const y = Y(a.y + (b.y - a.y) * f);
        if (tx.control) {
          ctx.fillStyle = 'rgba(148,163,184,0.55)';
          ctx.fillRect(x - 1.5, y - 1.5, 3, 3);
          continue;
        }
        const isSelected = selected !== null && tx.msg === selected.id;
        const emergency =
          tx.type === MessageType.SOS_ALERT || tx.type === MessageType.SOS_UPDATE || tx.type === MessageType.SOS_CANCEL;
        const r = isSelected ? 5 : 3.5;
        ctx.beginPath();
        ctx.arc(x, y, r, 0, Math.PI * 2);
        ctx.fillStyle = tx.lost
          ? COLORS.warning
          : emergency
            ? COLORS.emergency
            : isSelected
              ? COLORS.ink
              : COLORS.primary;
        ctx.fill();
        if (isSelected) {
          ctx.strokeStyle = COLORS.ink;
          ctx.lineWidth = 1;
          ctx.stroke();
        }
      }

      // nodes
      const showLabels = nodes.length <= 80 || s > 0.9;
      ctx.font = '11px ui-sans-serif, system-ui, sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'top';
      const r = Math.max(3.5, Math.min(NODE_RADIUS_PX, NODE_RADIUS_PX * Math.sqrt(s) * 1.2));
      for (const n of nodes) {
        const x = X(n.x);
        const y = Y(n.y);
        if (x < -20 || y < -20 || x > width + 20 || y > height + 20) continue;
        const role = roleOf(n, selected, linked[n.index] === 1);
        const color = roleColor(role);
        ctx.beginPath();
        ctx.arc(x, y, r, 0, Math.PI * 2);
        if (role === 'disconnected') {
          ctx.fillStyle = COLORS.bg;
          ctx.fill();
          ctx.strokeStyle = COLORS.idle;
          ctx.lineWidth = 1.5;
          ctx.stroke();
        } else if (role === 'failed') {
          ctx.fillStyle = '#1f2937';
          ctx.fill();
          ctx.strokeStyle = color;
          ctx.lineWidth = 1.5;
          ctx.stroke();
          ctx.beginPath();
          ctx.moveTo(x - r * 0.6, y - r * 0.6);
          ctx.lineTo(x + r * 0.6, y + r * 0.6);
          ctx.moveTo(x + r * 0.6, y - r * 0.6);
          ctx.lineTo(x - r * 0.6, y + r * 0.6);
          ctx.stroke();
        } else {
          ctx.fillStyle = color;
          ctx.fill();
        }
        // store-and-forward indicator: a ring while the relay store holds something
        if (n.store.size > 0 && !n.failed) {
          ctx.beginPath();
          ctx.arc(x, y, r + 3, 0, Math.PI * 2);
          ctx.strokeStyle = selected && n.store.has(selected.id) ? COLORS.ink : 'rgba(148,163,184,0.5)';
          ctx.lineWidth = 1;
          ctx.stroke();
        }
        if (n.index === selNode || n.index === controller.connectFrom || n.index === controller.dmTarget) {
          ctx.beginPath();
          ctx.arc(x, y, r + 6, 0, Math.PI * 2);
          ctx.strokeStyle = n.index === selNode ? COLORS.ink : COLORS.warning;
          ctx.lineWidth = 1.5;
          ctx.stroke();
        }
        if (showLabels || n.index === selNode || n.index === hover) {
          ctx.fillStyle = COLORS.muted;
          const count = n.store.size > 0 ? ` ·${n.store.size}` : '';
          ctx.fillText(n.label + count, x, y + r + 8);
        }
      }
    };
    raf = requestAnimationFrame(draw);

    return () => {
      cancelAnimationFrame(raf);
      observer.disconnect();
      canvas.removeEventListener('pointerdown', onDown);
      canvas.removeEventListener('pointermove', onMove);
      canvas.removeEventListener('pointerup', onUp);
      canvas.removeEventListener('wheel', onWheel);
    };
  }, [controller]);

  return (
    <canvas
      ref={canvasRef}
      className="block h-full w-full touch-none"
      role="img"
      aria-label="Network graph: nodes, links and messages in flight"
    />
  );
}
