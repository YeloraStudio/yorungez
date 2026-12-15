import type { DeepSkyRecord, DiscoveryNames } from './types.ts';

const catalogueId = /^(hip|hyg|hd|sao|ngc|ic|messier|m|melotte|mel|ugc|ugca|pgc|leda|caldwell|c|collinder|cr|barnard|b|hcg|lbn|ldn|mwsc) *([0-9]+)(?: *([a-z](?:[0-9]+)?))?$/;
const esoId = /^eso *([0-9]+) +([0-9]+)$/;
const shortPrefix: Record<string, string> = { messier: 'm', melotte: 'mel', caldwell: 'c', collinder: 'cr', barnard: 'b' };
const omitPadding = (digits: string) => digits.replace(/^0+(?=[0-9])/, '');

export function objectSearchKey(value: string) {
  const folded = value.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/ı/g, 'i')
    .replace(/['’]/g, '').replace(/[\s\p{Pd}]+/gu, ' ').trim().replace(/^the /, '');
  const eso = esoId.exec(folded);
  if (eso) return 'eso' + omitPadding(eso[1]) + ' ' + omitPadding(eso[2]);
  const identifier = catalogueId.exec(folded);
  if (!identifier) return folded;
  const [, prefix, digits, suffix = ''] = identifier;
  return (shortPrefix[prefix] ?? prefix) + omitPadding(digits) + suffix;
}

export function deepSkySearchLabels(object: DeepSkyRecord) {
  return [object.name, object.designation, ...discoverySearchLabels(object)];
}

export function discoverySearchLabels(discovery: DiscoveryNames | undefined) {
  return discovery ? [...Object.values(discovery.names ?? {}), ...discovery.aliases] : [];
}

export function objectSearchEntry<T>(object: T, labels: string[]) {
  const names = [...new Set(labels.map(objectSearchKey).filter(Boolean))];
  return { object, names, key: names.join('\n') };
}

export function findObjects<T>(rows: ReturnType<typeof objectSearchEntry<T>>[], query: string, limit = 12): T[] {
  const key = objectSearchKey(query);
  if (!key) return [];
  if (catalogueId.test(key) || esoId.test(key)) return rows.filter(row => row.names.includes(key)).slice(0, limit).map(row => row.object);
  return rows.filter(row => row.key.includes(key))
    .map(row => ({ object: row.object, rank: row.names.includes(key) ? 0 : row.names.some(name => name.startsWith(key)) ? 1 : 2 }))
    .sort((a, b) => a.rank - b.rank).slice(0, limit).map(row => row.object);
}
