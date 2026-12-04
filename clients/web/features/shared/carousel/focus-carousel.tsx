import {
  useCallback,
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  type KeyboardEvent,
  type ReactNode,
} from 'react';
import { windowRange, type CarouselMetrics } from './carousel-geometry';
import { paintSlide } from './paint-slide';
import { useCarouselMotion } from './use-carousel-motion';

const RADIUS = 7;
/** Full card content is only mounted near focus; farther slides only need their pill. */
const CARD_RADIUS = 2;

/**
 * Horizontal focus carousel: the item at the focal point is an expanded card,
 * the others collapse into vertical pills that shrink and fade with distance.
 * Only slides within RADIUS of the active index are mounted.
 */
export default function FocusCarousel<T>({
  items,
  itemKey,
  label,
  renderCard,
  renderPill,
}: {
  items: T[];
  itemKey: (item: T) => string;
  label: string;
  renderCard: (item: T) => ReactNode;
  renderPill: (item: T, focus: () => void) => ReactNode;
}) {
  const viewport = useRef<HTMLDivElement>(null);
  const stage = useRef<HTMLDivElement>(null);
  const slides = useRef(new Set<HTMLDivElement>());
  const pendingFocus = useRef(false);
  const keys = useMemo(() => items.map(itemKey), [items, itemKey]);
  const paint = useCallback((position: number, metrics: CarouselMetrics) => {
    for (const slide of slides.current) paintSlide(slide, Number(slide.dataset.index) - position, metrics);
  }, []);
  const layout = useCallback((metrics: CarouselMetrics) => {
    const style = stage.current?.style;
    if (!style) return;
    style.setProperty('--card-w', metrics.cardWidth + 'px');
    style.setProperty('--card-h', metrics.cardHeight + 'px');
    style.setProperty('--image-h', metrics.imageHeight + 'px');
    style.setProperty('--pill-w', metrics.pillWidth + 'px');
    style.setProperty('--pill-h', metrics.pillHeight + 'px');
  }, []);
  const { active, engine } = useCarouselMotion(keys, viewport, paint, layout);
  // Newly mounted slides get their frame before the browser paints.
  useLayoutEffect(() => engine.repaint());
  useEffect(() => {
    if (!pendingFocus.current) return;
    pendingFocus.current = false;
    const card = stage.current?.querySelector<HTMLElement>(`[data-index="${active}"] > .carousel-card`);
    const primary =
      card?.querySelector<HTMLElement>('[data-carousel-primary]') || card?.querySelector('button');
    primary?.focus({ preventScroll: true });
  }, [active]);

  const onKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    const target = event.target as HTMLElement;
    if (target.matches('input:not([type=checkbox]),textarea,select,[contenteditable=true]')) return;
    const moves: Record<string, number> = {
      ArrowLeft: active - 1,
      ArrowRight: active + 1,
      Home: 0,
      End: items.length - 1,
    };
    if (!(event.key in moves) || event.altKey || event.metaKey || event.ctrlKey) return;
    event.preventDefault();
    const next = Math.min(items.length - 1, Math.max(0, moves[event.key]));
    if (next === active) return;
    pendingFocus.current = true;
    engine.go(next);
  };

  const [start, end] = windowRange(active, items.length, RADIUS);
  const visible: number[] = [];
  for (let index = start; index <= end; index++) visible.push(index);
  return (
    <div ref={viewport} className="carousel" role="region" aria-label={label} onKeyDown={onKeyDown}>
      <div ref={stage} className="carousel-stage">
        {visible.map((index) => {
          const item = items[index];
          const current = index === active;
          return (
            <div
              key={keys[index]}
              className="carousel-slide"
              data-index={index}
              data-active={current || undefined}
              ref={(element) => {
                if (!element) return;
                slides.current.add(element);
                return () => {
                  slides.current.delete(element);
                };
              }}
            >
              <div className="carousel-card" inert={!current} aria-hidden={!current || undefined}>
                {Math.abs(index - active) <= CARD_RADIUS && renderCard(item)}
              </div>
              <div className="carousel-pill" inert={current} aria-hidden={current || undefined}>
                {renderPill(item, () => engine.go(index))}
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}
