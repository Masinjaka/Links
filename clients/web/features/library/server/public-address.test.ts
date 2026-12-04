import test from 'node:test';
import assert from 'node:assert/strict';
import { isPublicAddress } from './public-address';

test('previews reject private, loopback, link-local and mapped private addresses', () => {
  for (const address of [
    '127.0.0.1',
    '10.2.3.4',
    '172.16.1.1',
    '192.168.1.1',
    '169.254.169.254',
    '::1',
    'fc00::1',
    'fe80::1',
    '::ffff:127.0.0.1',
  ]) {
    assert.equal(isPublicAddress(address), false, address);
  }
  assert.equal(isPublicAddress('8.8.8.8'), true);
  assert.equal(isPublicAddress('2606:4700:4700::1111'), true);
});
