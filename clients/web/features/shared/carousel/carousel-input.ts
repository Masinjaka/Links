import { settleIndex } from './carousel-geometry';

export interface CarouselController {
  count: () => number;
  position: () => number;
  target: () => number;
  /** Pixels between neighbouring slide centres near the focal point. */
  step: () => number;
  reduced: () => boolean;
  /** Moves the focus target; `follow` keeps the position glued to it (direct manipulation). */
  moveTo: (value: number, follow?: boolean) => void;
}

const DRAG_THRESHOLD = 6;
const SNAP_DELAY = 140;

/** Wheel, trackpad and pointer-drag handling. Returns a cleanup function. */
export function attachCarouselInput(element: HTMLElement, c: CarouselController): () => void {
  let snapTimer: ReturnType<typeof setTimeout> | undefined;
  let wheelAccumulator = 0;
  const limit = (value: number, slack = 0) => Math.min(c.count() - 1 + slack, Math.max(-slack, value));
  const snapSoon = () => {
    clearTimeout(snapTimer);
    snapTimer = setTimeout(() => c.moveTo(limit(Math.round(c.target()))), SNAP_DELAY);
  };

  const onWheel = (event: WheelEvent) => {
    if (event.ctrlKey || c.count() < 2) return; // pinch-zoom or nothing to move
    const horizontal = Math.abs(event.deltaX) > Math.abs(event.deltaY);
    let delta = horizontal ? event.deltaX : event.deltaY;
    if (!delta) return;
    if (!horizontal) {
      // Let the page scroll first until the carousel is fully in view, and past either end.
      const rect = element.getBoundingClientRect();
      const inView = rect.top >= -1 && rect.bottom <= innerHeight + 1;
      const atEdge = (delta < 0 && c.target() <= 0) || (delta > 0 && c.target() >= c.count() - 1);
      if (!inView || atEdge) return;
    }
    event.preventDefault();
    if (event.deltaMode === 1) delta *= 32;
    else if (event.deltaMode === 2) delta *= element.clientWidth;
    if (c.reduced()) {
      // No continuous motion: step one item once enough wheel distance accumulates.
      wheelAccumulator += delta;
      if (Math.abs(wheelAccumulator) < 60) return;
      c.moveTo(limit(Math.round(c.target()) + Math.sign(wheelAccumulator)));
      wheelAccumulator = 0;
      return;
    }
    c.moveTo(limit(c.target() + delta / c.step(), 0.25));
    snapSoon();
  };

  let pointer: { id: number; x: number; start: number; dragging: boolean } | null = null;
  let samples: Array<{ x: number; t: number }> = [];
  let suppressClick = false;
  const onPointerDown = (event: PointerEvent) => {
    if (event.button !== 0 || c.count() < 2) return;
    clearTimeout(snapTimer);
    suppressClick = false;
    pointer = { id: event.pointerId, x: event.clientX, start: c.position(), dragging: false };
    samples = [{ x: event.clientX, t: event.timeStamp }];
  };
  const onPointerMove = (event: PointerEvent) => {
    if (!pointer || event.pointerId !== pointer.id) return;
    const dx = event.clientX - pointer.x;
    if (!pointer.dragging) {
      if (Math.abs(dx) < DRAG_THRESHOLD) return;
      pointer.dragging = true;
      try {
        element.setPointerCapture(event.pointerId);
      } catch {
        // The pointer may already be gone (e.g. synthetic or cancelled); dragging still works.
      }
      element.dataset.dragging = 'true';
    }
    samples.push({ x: event.clientX, t: event.timeStamp });
    if (samples.length > 5) samples.shift();
    c.moveTo(limit(pointer.start - dx / c.step(), 0.35), true);
  };
  const onPointerEnd = (event: PointerEvent) => {
    if (!pointer || event.pointerId !== pointer.id) return;
    if (pointer.dragging) {
      const first = samples[0];
      const last = samples[samples.length - 1];
      const elapsed = Math.max(1, last.t - first.t);
      const velocity = event.type === 'pointercancel' ? 0 : -(last.x - first.x) / elapsed / c.step();
      c.moveTo(settleIndex(c.position(), c.reduced() ? 0 : velocity, c.count()), c.reduced());
      suppressClick = true;
      delete element.dataset.dragging;
    }
    pointer = null;
  };
  const onClick = (event: MouseEvent) => {
    if (!suppressClick) return;
    suppressClick = false;
    event.preventDefault();
    event.stopPropagation();
  };

  element.addEventListener('wheel', onWheel, { passive: false });
  element.addEventListener('pointerdown', onPointerDown);
  element.addEventListener('pointermove', onPointerMove);
  element.addEventListener('pointerup', onPointerEnd);
  element.addEventListener('pointercancel', onPointerEnd);
  element.addEventListener('click', onClick, true);
  return () => {
    clearTimeout(snapTimer);
    element.removeEventListener('wheel', onWheel);
    element.removeEventListener('pointerdown', onPointerDown);
    element.removeEventListener('pointermove', onPointerMove);
    element.removeEventListener('pointerup', onPointerEnd);
    element.removeEventListener('pointercancel', onPointerEnd);
    element.removeEventListener('click', onClick, true);
  };
}
