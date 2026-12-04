import { useEffect, useLayoutEffect, useRef, useState, type RefObject } from 'react';
import { CarouselEngine } from './carousel-engine';
import { carouselMetrics, type CarouselMetrics } from './carousel-geometry';
import { attachCarouselInput } from './carousel-input';

/**
 * Connects a CarouselEngine to a viewport element: size, reduced-motion preference
 * and input. Returns the active index (the only value that re-renders React).
 */
export function useCarouselMotion(
  keys: string[],
  viewport: RefObject<HTMLDivElement | null>,
  paint: (position: number, metrics: CarouselMetrics) => void,
  layout: (metrics: CarouselMetrics) => void,
) {
  const [active, setActive] = useState(0);
  const paintRef = useRef(paint);
  const layoutRef = useRef(layout);
  useLayoutEffect(() => {
    paintRef.current = paint;
    layoutRef.current = layout;
  });
  const [engine] = useState(
    () => new CarouselEngine((position, metrics) => paintRef.current(position, metrics), setActive),
  );
  const activeKey = useRef<string | undefined>(undefined);
  useLayoutEffect(() => {
    // Keep the same item in focus when the list changes (filtering, pinning, sorting).
    const index = activeKey.current === undefined ? -1 : keys.indexOf(activeKey.current);
    engine.setCount(keys.length, index >= 0 ? index : undefined);
    engine.repaint();
  }, [keys, engine]);
  useLayoutEffect(() => {
    activeKey.current = keys[active];
  }, [keys, active]);

  useLayoutEffect(() => {
    const element = viewport.current;
    if (!element) return;
    let width = -1;
    const measure = () => {
      if (element.clientWidth === width) return;
      width = element.clientWidth;
      const metrics = carouselMetrics(width);
      layoutRef.current(metrics);
      engine.setMetrics(metrics);
    };
    measure();
    const observer = new ResizeObserver(measure);
    observer.observe(element);
    return () => observer.disconnect();
  }, [viewport, engine]);

  useEffect(() => {
    const query = matchMedia('(prefers-reduced-motion: reduce)');
    const update = () => engine.setReduced(query.matches);
    update();
    query.addEventListener('change', update);
    return () => query.removeEventListener('change', update);
  }, [engine]);

  useEffect(() => {
    const element = viewport.current;
    if (!element) return;
    const detach = attachCarouselInput(element, engine);
    return () => {
      detach();
      engine.destroy();
    };
  }, [viewport, engine]);

  return { active, engine };
}
