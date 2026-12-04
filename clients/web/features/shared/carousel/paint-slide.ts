import { cardClip, slideFrame, type CarouselMetrics } from './carousel-geometry';

/**
 * Writes one slide's frame using compositor-friendly properties only
 * (transform, opacity, clip-path, visibility). No layout is read here.
 */
export function paintSlide(slide: HTMLElement, offset: number, metrics: CarouselMetrics) {
  const frame = slideFrame(offset, metrics);
  const card = slide.firstElementChild as HTMLElement | null;
  const pill = slide.lastElementChild as HTMLElement | null;
  const style = slide.style;
  style.transform = `translate3d(${frame.x.toFixed(2)}px,0,0) scale(${frame.scale.toFixed(4)})`;
  style.opacity = frame.opacity.toFixed(3);
  style.zIndex = String(frame.zIndex);
  style.visibility = frame.opacity <= 0 && !slide.dataset.active ? 'hidden' : '';
  if (card) {
    // The active card stays focusable (visible, maybe transparent) while it animates in.
    if (frame.expansion > 0 || slide.dataset.active) {
      const clip = cardClip(frame.expansion, metrics);
      card.style.clipPath = `inset(${clip.y.toFixed(1)}px ${clip.x.toFixed(1)}px round ${clip.radius.toFixed(1)}px)`;
      card.style.opacity = Math.min(1, frame.expansion * 2).toFixed(3);
      card.style.visibility = 'visible';
    } else card.style.visibility = 'hidden';
  }
  if (pill) {
    pill.style.opacity = Math.max(0, 1 - frame.expansion * 2).toFixed(3);
    pill.style.visibility = frame.expansion >= 0.5 ? 'hidden' : 'visible';
  }
}
