// Проверка, что тестовый пайплайн работает: make test t=01
import { test } from 'node:test';
import assert from 'node:assert/strict';

test('smoke: node:test и node:assert работают', () => {
  assert.equal(1 + 1, 2);
});
