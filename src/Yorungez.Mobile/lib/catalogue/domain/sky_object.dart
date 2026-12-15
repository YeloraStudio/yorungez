enum ObjectKind {
  star,
  deepSky,
  constellation,
  solarSystem,
  satellite,
  extended,
}

const issObject = SkyObject(
  id: 'sat-25544',
  names: {
    'en': 'International Space Station',
    'tr': 'Uluslararası Uzay İstasyonu',
  },
  kind: ObjectKind.satellite,
  designation: 'NORAD 25544',
  aliases: ['ISS', 'Uzay İstasyonu'],
  summaries: {
    'en': 'Crewed space station in low Earth orbit',
    'tr': 'Alçak Dünya yörüngesinde insanlı uzay istasyonu',
  },
);

const solarObjects = [
  SkyObject(
    id: 'sun',
    names: {'en': 'Sun', 'tr': 'Güneş'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'moon',
    names: {'en': 'Moon', 'tr': 'Ay'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'mercury',
    names: {'en': 'Mercury', 'tr': 'Merkür'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'venus',
    names: {'en': 'Venus', 'tr': 'Venüs'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'mars',
    names: {'en': 'Mars', 'tr': 'Mars'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'jupiter',
    names: {'en': 'Jupiter', 'tr': 'Jüpiter'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'saturn',
    names: {'en': 'Saturn', 'tr': 'Satürn'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'uranus',
    names: {'en': 'Uranus', 'tr': 'Uranüs'},
    kind: ObjectKind.solarSystem,
  ),
  SkyObject(
    id: 'neptune',
    names: {'en': 'Neptune', 'tr': 'Neptün'},
    kind: ObjectKind.solarSystem,
  ),
];

final class SkyObject {
  const SkyObject({
    required this.id,
    required this.names,
    required this.kind,
    this.designation = '',
    this.aliases = const [],
    this.raHours,
    this.decDegrees,
    this.magnitude,
    this.distanceParsecs,
    this.constellation = '',
    this.subtype = '',
    this.summaries = const {},
    this.regionId,
    this.regionNotes = const {},
  });

  final String id;
  final Map<String, String> names;
  final ObjectKind kind;
  final String designation;
  final List<String> aliases;
  final double? raHours;
  final double? decDegrees;
  final double? magnitude;
  final double? distanceParsecs;
  final String constellation, subtype;
  final Map<String, String> summaries;
  final String? regionId;
  final Map<String, String> regionNotes;
  bool get isGalaxy =>
      kind == ObjectKind.extended ||
      const {'G', 'GPair', 'GTrpl', 'GGroup'}.contains(subtype);

  String name(String language) => names[language] ?? names['en'] ?? id;

  Iterable<String> get searchTerms => [
    id,
    designation,
    ...names.values,
    ...aliases,
    if (isGalaxy) ...[
      'galaxy',
      'galaxies',
      'galaksi',
      'galaksiler',
      'gökada',
      'gökadalar',
    ],
  ];
}

String normalizeSearch(String value) {
  var result = value.replaceAll('İ', 'i').replaceAll('I', 'i').toLowerCase();
  const replacements = {
    'ı': 'i',
    'ö': 'o',
    'ü': 'u',
    'ş': 's',
    'ğ': 'g',
    'ç': 'c',
  };
  for (final entry in replacements.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result.replaceAll(RegExp(r'[^a-z0-9]'), '');
}

final _leadingEnglishArticle = RegExp(r'^the[\s-]+', caseSensitive: false);
final _esoIdentifier = RegExp(
  r'^eso\s*0*([0-9]+)[\s\-\u2010-\u2015]+0*([0-9]+)$',
  caseSensitive: false,
);
final _catalogueIdentifier = RegExp(
  r'^(hip|hyg|ngc|ic|messier|m|melotte|mel|ugc|pgc|caldwell|c|collinder|cr|hcg|barnard|b|hd|sao|mwsc|ugca|leda|lbn|ldn)'
  r'0*([0-9]+)([a-z](?:[0-9]+)?)?$',
);

String _withoutArticle(String value) =>
    value.trim().replaceFirst(_leadingEnglishArticle, '');

String? _identifierKey(String value, String normalized) {
  if (normalized.startsWith('eso')) {
    if (_esoIdentifier.firstMatch(value) case final eso?) {
      return 'eso${eso.group(1)} ${eso.group(2)}';
    }
  }
  final identifier = _catalogueIdentifier.firstMatch(normalized);
  if (identifier == null) return null;
  final prefix = switch (identifier.group(1)!) {
    'messier' => 'm',
    'melotte' => 'mel',
    'caldwell' => 'c',
    'collinder' => 'cr',
    'barnard' => 'b',
    final prefix => prefix,
  };
  return '$prefix${identifier.group(2)}${identifier.group(3) ?? ''}';
}

List<SkyObject> searchObjects(List<SkyObject> objects, String query) {
  final queryText = _withoutArticle(query);
  final text = normalizeSearch(queryText);
  if (text.isEmpty) return objects;
  final identifier = _identifierKey(queryText, text);
  final term = identifier ?? text;
  String? searchKey(String value) {
    final label = _withoutArticle(value);
    final normalized = normalizeSearch(label);
    return identifier == null ? normalized : _identifierKey(label, normalized);
  }

  final matches = <(SkyObject, int, int)>[];
  for (final object in objects) {
    var best = 3;
    for (final alias in object.searchTerms) {
      final normalized = searchKey(alias);
      if (normalized == null) continue;
      final score = normalized == term
          ? 0
          : identifier != null
          ? 3
          : normalized.startsWith(term)
          ? 1
          : normalized.contains(term)
          ? 2
          : 3;
      if (score < best) best = score;
    }
    if (best < 3) {
      final hasName = object.names.values.any(
        (name) => searchKey(name) == term,
      );
      matches.add((object, best, hasName ? 0 : 1));
    }
  }
  matches.sort((a, b) {
    final rank = a.$2.compareTo(b.$2);
    if (rank != 0) return rank;
    final nameRank = a.$3.compareTo(b.$3);
    return nameRank != 0 ? nameRank : a.$1.id.compareTo(b.$1.id);
  });
  return matches.map((entry) => entry.$1).toList(growable: false);
}
