import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import { deepSkyCategory } from '../lib/explorer-text.ts';
import { deepSkySearchLabels, discoverySearchLabels, findObjects, objectSearchEntry, objectSearchKey } from '../lib/sky/object-search.ts';
import type { DeepSkyRecord } from '../lib/sky/types.ts';
import { deepSkyDiscovery } from '../scripts/deep-sky-discovery.mjs';

const read = (name: string) => JSON.parse(fs.readFileSync(new URL('../../../data/catalog/' + name, import.meta.url), 'utf8'));
const base = read('overlays.json');
const supplement = read('mobile-deep-sky.json');
const deepSky: DeepSkyRecord[] = deepSkyDiscovery(base, supplement, read('mobile-discovery-names.json'));
const rows = deepSky.map(object => objectSearchEntry(object, deepSkySearchLabels(object)));

test('both language variants and scientific identifiers resolve to the same catalogue object', () => {
  const cases = [
    ['dso-mel022', ['M45', 'M 045', 'Messier-45', 'Melotte 22', 'Pleiades', 'The Pleiades', 'Ülker', 'Ulker', 'U\u0308lker']],
    ['dso-ngc0224', ['Andromeda Galaxy', 'Andromeda Gökadası', 'Messier 31', 'NGC 0224', 'PGC 002557', 'UGC 00454']],
    ['dso-ngc5194', ['The Whirlpool Galaxy', 'Girdap Galaksisi', 'NGC5194', 'Messier 51']],
    ['dso-ic0342', ['IC 342', 'IC-0342', 'Hidden Galaxy', 'Caldwell 5']],
    ['dso-eso056-115', ['Large Magellanic Cloud', 'LMC', 'Büyük Macellan Bulutu', 'PGC 017223', 'ESO 056-115']],
    ['dso-ngc0292', ['Small Magellanic Cloud', 'SMC', 'Küçük Macellan Bulutu', 'NGC 0292']],
    ['dso-b033', ['Horsehead Nebula', 'Barnard 33', 'B 033', 'Atbaşı Bulutsusu']],
    ['dso-hcg092', ['Stephan’s Quintet', 'HCG 092']],
    ['dso-m040', ['Messier 040']],
    ['dso-ngc5866', ['Messier 102', 'NGC 5866']],
  ] as const;
  for (const [id, aliases] of cases) {
    for (const alias of aliases) assert.equal(findObjects(rows, alias)[0]?.id, id, alias);
  }
  assert.equal(deepSkyCategory(deepSky.find(object => object.id === 'dso-mel022')!.type, 'tr'), 'Açık yıldız kümesi');
  assert.equal(deepSkyCategory(deepSky.find(object => object.id === 'dso-m040')!.type, 'en'), 'Double star');
});

test('all Messier designations open a real object and incomplete catalogue numbers do not match other entries', () => {
  assert.equal(new Set(deepSky.map(object => object.id)).size, deepSky.length);
  for (let number = 1; number <= 110; number++) {
    assert.equal(findObjects(rows, 'Messier ' + number).length, 1, 'M' + number);
  }
  assert.equal(findObjects(rows, 'IC 999999').length, 0);
  assert.equal(objectSearchKey('NGC 0001-A'), 'ngc1a');
  assert.notEqual(objectSearchKey('ESO 056-115'), objectSearchKey('ESO 056115'));
});

test('star discovery records can have aliases without bilingual display names', () => {
  const altair = read('mobile-discovery-names.json')['hyg-97338'];
  assert.equal(altair.names, undefined);
  const star = objectSearchEntry('hyg-97338', ['Altair', ...discoverySearchLabels(altair)]);
  for (const alias of altair.aliases) assert.equal(findObjects([star], alias)[0], 'hyg-97338');
});
