import test from 'node:test';
import assert from 'node:assert/strict';
import {
  cardClip,
  carouselMetrics,
  centreOffset,
  settleIndex,
  slideFrame,
  windowRange,
} from './carousel-geometry.ts';

const desktop = carouselMetrics(1200);
const phone = carouselMetrics(331);

test('metrics fit a phone and cap the card on wide screens', () => {
  assert.equal(desktop.cardWidth, 440);
  assert.ok(phone.cardWidth + 2 * (phone.pillWidth + phone.gap) <= 331);
  assert.ok(phone.cardWidth >= 200);
  assert.ok(desktop.pillHeight < desktop.cardHeight);
});

test('the focused slide is centred, expanded and on top', () => {
  const frame = slideFrame(0, desktop);
  assert.equal(frame.x, 0);
  assert.equal(frame.expansion, 1);
  assert.equal(frame.scale, 1);
  assert.equal(frame.opacity, 1);
  assert.ok(frame.zIndex > slideFrame(1, desktop).zIndex);
});

test('positions interpolate continuously and symmetrically', () => {
  for (const offset of [0.25, 0.5, 1, 1.5, 3.2]) {
    assert.equal(slideFrame(-offset, desktop).x, -slideFrame(offset, desktop).x);
  }
  const half = slideFrame(0.5, desktop);
  assert.equal(half.expansion, 0.5);
  assert.equal(half.x, desktop.firstStep / 2);
  // No jumps across integer boundaries.
  assert.ok(Math.abs(centreOffset(1.999, desktop) - centreOffset(2.001, desktop)) < 1);
});

test('slides further away get smaller and fainter', () => {
  let previous = slideFrame(1, desktop);
  for (const offset of [2, 3, 4, 6]) {
    const frame = slideFrame(offset, desktop);
    assert.ok(frame.x > previous.x);
    assert.ok(frame.scale <= previous.scale);
    assert.ok(frame.opacity < previous.opacity);
    previous = frame;
  }
  assert.equal(slideFrame(9, desktop).opacity, 0);
});

test('card clip grows from the pill footprint to the full card', () => {
  const closed = cardClip(0, desktop);
  assert.equal(desktop.cardWidth - 2 * closed.x, desktop.pillWidth);
  assert.equal(desktop.cardHeight - 2 * closed.y, desktop.pillHeight);
  assert.deepEqual(cardClip(1, desktop), { x: 0, y: 0, radius: 24 });
});

test('drag release settles on a nearby, valid index', () => {
  assert.equal(settleIndex(2.4, 0, 10), 2);
  assert.equal(settleIndex(2.4, 0.01, 10), 4);
  assert.equal(settleIndex(0.2, -0.05, 10), 0);
  assert.equal(settleIndex(8.8, 1, 10), 9);
  assert.equal(settleIndex(0, 0, 0), 0);
});

test('only slides near the active index are rendered', () => {
  assert.deepEqual(windowRange(0, 500, 7), [0, 7]);
  assert.deepEqual(windowRange(250, 500, 7), [243, 257]);
  assert.deepEqual(windowRange(499, 500, 7), [492, 499]);
});
