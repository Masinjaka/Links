import { carouselMetrics, clampIndex, type CarouselMetrics } from './carousel-geometry';
import type { CarouselController } from './carousel-input';

const EASE_MS = 85;

/**
 * Owns the single scroll position of a carousel. Positions ease towards the target
 * in one requestAnimationFrame loop that stops as soon as the motion settles, so an
 * idle carousel costs nothing. React only hears about changes of the active index.
 */
export class CarouselEngine implements CarouselController {
  metrics: CarouselMetrics = carouselMetrics(1024);
  private current = 0;
  private goal = 0;
  private total = 0;
  private active = 0;
  private frame = 0;
  private last = 0;
  private prefersReduced = false;

  constructor(
    private readonly paint: (position: number, metrics: CarouselMetrics) => void,
    private readonly activeChanged: (index: number) => void,
  ) {}

  count = () => this.total;
  position = () => this.current;
  target = () => this.goal;
  step = () => this.metrics.firstStep;
  reduced = () => this.prefersReduced;

  setReduced(value: boolean) {
    this.prefersReduced = value;
    if (value) this.moveTo(Math.round(this.goal), true);
  }

  setCount(count: number, keepIndex?: number) {
    this.total = count;
    const index = keepIndex ?? this.goal;
    this.moveTo(clampIndex(index, count), keepIndex !== undefined);
  }

  setMetrics(metrics: CarouselMetrics) {
    this.metrics = metrics;
    this.repaint();
  }

  moveTo = (value: number, follow = false) => {
    this.goal = value;
    if (follow || this.prefersReduced) this.current = value;
    const next = clampIndex(value, this.total);
    if (next !== this.active) {
      this.active = next;
      this.activeChanged(next);
    }
    this.schedule();
  };

  /** Animates to an item (or jumps there when reduced motion is preferred). */
  go(index: number) {
    this.moveTo(clampIndex(index, this.total));
  }

  repaint() {
    this.paint(this.current, this.metrics);
  }

  destroy() {
    cancelAnimationFrame(this.frame);
    this.frame = 0;
  }

  private schedule() {
    if (this.frame) return;
    this.last = performance.now();
    this.frame = requestAnimationFrame(this.tick);
  }

  private tick = (time: number) => {
    const elapsed = Math.min(64, Math.max(0, time - this.last));
    this.last = time;
    const distance = this.goal - this.current;
    if (this.prefersReduced || Math.abs(distance) < 0.0015) this.current = this.goal;
    else this.current += distance * (1 - Math.exp(-elapsed / EASE_MS));
    this.paint(this.current, this.metrics);
    this.frame = this.current === this.goal ? 0 : requestAnimationFrame(this.tick);
  };
}
