// Pure layout math for the focus carousel. A single floating-point `position`
// (index of the item at the focal point) drives every slide's transform.
export interface CarouselMetrics {
  cardWidth: number;
  cardHeight: number;
  imageHeight: number;
  pillWidth: number;
  pillHeight: number;
  gap: number;
  /** Distance between the focused card centre and its first neighbour centre. */
  firstStep: number;
}

export interface SlideFrame {
  x: number;
  scale: number;
  opacity: number;
  /** 1 when the slide is the focused card, 0 when fully collapsed into a pill. */
  expansion: number;
  zIndex: number;
}

const MIN_SCALE = 0.62;
const SCALE_STEP = 0.09;
const FADE_STEP = 0.15;
const clamp = (value: number, min: number, max: number) => Math.min(max, Math.max(min, value));

export function carouselMetrics(containerWidth: number): CarouselMetrics {
  const compact = containerWidth < 600;
  const pillWidth = compact ? 44 : 68;
  const gap = compact ? 10 : 16;
  const room = containerWidth - 2 * (pillWidth + gap) - (compact ? 0 : 160);
  const cardWidth = Math.round(clamp(room, 200, 440));
  const imageHeight = Math.round(cardWidth * 0.5);
  const cardHeight = imageHeight + (compact ? 206 : 214);
  return {
    cardWidth,
    cardHeight,
    imageHeight,
    pillWidth,
    pillHeight: Math.round(cardHeight * 0.68),
    gap,
    firstStep: cardWidth / 2 + gap + pillWidth / 2,
  };
}

/** Scale of a collapsed slide `distance` items away from focus (distance >= 1). */
export function collapsedScale(distance: number): number {
  return Math.max(MIN_SCALE, 1 - SCALE_STEP * Math.max(0, distance - 1));
}

/** Horizontal centre offset of a slide `distance` (>= 0) items away from focus. */
export function centreOffset(distance: number, m: CarouselMetrics): number {
  if (distance <= 1) return distance * m.firstStep;
  let offset = m.firstStep;
  let remaining = distance - 1;
  let step = 1;
  while (remaining > 0) {
    // Each further pill is a little smaller, so slides pack tighter (stacked perspective).
    const width = (m.pillWidth + m.gap) * collapsedScale(step + 0.5);
    const part = Math.min(1, remaining);
    offset += width * part;
    remaining -= part;
    step++;
  }
  return offset;
}

export function slideFrame(offset: number, m: CarouselMetrics): SlideFrame {
  const distance = Math.abs(offset);
  const direction = Math.sign(offset);
  return {
    x: direction * centreOffset(distance, m),
    scale: distance <= 1 ? 1 : collapsedScale(distance),
    opacity: distance <= 1 ? 1 : clamp(1 - FADE_STEP * (distance - 1), 0, 1),
    expansion: clamp(1 - distance, 0, 1),
    zIndex: 1000 - Math.round(distance * 10),
  };
}

/** Clip inset that reveals the full card from the pill footprint as `expansion` grows. */
export function cardClip(expansion: number, m: CarouselMetrics) {
  const width = m.pillWidth + (m.cardWidth - m.pillWidth) * expansion;
  const height = m.pillHeight + (m.cardHeight - m.pillHeight) * expansion;
  const radius = m.pillWidth / 2 + (24 - m.pillWidth / 2) * expansion;
  return {
    x: (m.cardWidth - width) / 2,
    y: (m.cardHeight - height) / 2,
    radius,
  };
}

export const clampIndex = (value: number, count: number) =>
  clamp(Math.round(value), 0, Math.max(0, count - 1));

/** Index to settle on after a drag, projecting the release velocity (items/ms). */
export function settleIndex(position: number, velocity: number, count: number): number {
  const projected = position + clamp(velocity * 160, -3, 3);
  return clampIndex(projected, count);
}

/** Inclusive range of indexes worth rendering around the active index. */
export function windowRange(active: number, count: number, radius: number): [number, number] {
  return [Math.max(0, active - radius), Math.min(count - 1, active + radius)];
}
