export function deepSkyDiscovery(overlays, supplement, discoveryNames) {
  const ids = new Set();
  return [...overlays.deepSky, ...supplement.deepSky].map(object => {
    if (ids.has(object.id)) throw new Error('Duplicate deep-sky object ' + object.id);
    ids.add(object.id);
    const discovery = discoveryNames[object.id];
    const aliases = [...new Set([
      ...object.aliases.flatMap(alias => alias.split(/\s*[,;]\s*/)),
      ...(supplement.aliasesById?.[object.id] ?? []),
      ...(discovery?.aliases ?? []),
    ].filter(Boolean))];
    return discovery ? { ...object, aliases, names: discovery.names } : { ...object, aliases };
  });
}
