import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

// Deterministic local staging. No network, credentials or user data.
Future<void> main() async {
  final app = File.fromUri(Platform.script).parent.parent;
  final repo = app.parent.parent;
  final nativeManifest =
      jsonDecode(
            await File(
              '${repo.path}/third-party/astronomy-engine/source/c/manifest.json',
            ).readAsString(),
          )
          as Map<String, dynamic>;
  for (final entry
      in (nativeManifest['files'] as Map<String, dynamic>).entries) {
    final bytes = await File(
      '${repo.path}/third-party/astronomy-engine/source/c/${entry.key}',
    ).readAsBytes();
    if (sha256.convert(bytes).toString() != (entry.value as Map)['sha256']) {
      throw StateError('Pinned astronomy source checksum mismatch');
    }
  }

  for (final name in ['sgp4', 'wmm2025']) {
    final root = '${repo.path}/third-party/$name';
    final manifest =
        jsonDecode(await File('$root/manifest.json').readAsString())
            as Map<String, dynamic>;
    for (final entry in (manifest['files'] as Map<String, dynamic>).entries) {
      final bytes = await File('$root/${entry.key}').readAsBytes();
      if (sha256.convert(bytes).toString() != (entry.value as Map)['sha256']) {
        throw StateError('Pinned native source mismatch');
      }
    }
  }
  final cof = await File(
    '${repo.path}/third-party/wmm2025/WMM.COF',
  ).readAsLines();
  final coefficients = cof
      .skip(1)
      .map((line) => line.trim().split(RegExp(r'\s+')))
      .where((row) => row.length == 6)
      .toList();
  final expectedHeader =
      '/* Generated from pinned WMM2025 WMM.COF; NOAA/NCEI and BGS. Public domain source data. */\nstatic const double yg_wmm_coefficients[90][6] = {\n${coefficients.map((row) => '    {${row.join(',')}},\n').join()}};\n';
  if (coefficients.length != 90 ||
      (await File(
            '${app.path}/native/wmm_coefficients.h',
          ).readAsString()).replaceAll('\r\n', '\n') !=
          expectedHeader) {
    throw StateError('WMM coefficient transcription mismatch');
  }
  final output = Directory('${app.path}/assets/generated');
  await Directory('${output.path}/images').create(recursive: true);
  final files = <String, String>{};
  Future<void> copy(String relative, String target, {String? expected}) async {
    final bytes = await File('${repo.path}/$relative').readAsBytes();
    final digest = sha256.convert(bytes).toString();
    if (expected != null && digest != expected) {
      throw StateError('Canonical public asset checksum mismatch: $relative');
    }
    await File('${output.path}/$target').writeAsBytes(bytes);
    files[target] = digest;
  }

  final eventManifest =
      jsonDecode(
            await File('${repo.path}/data/events/manifest.json').readAsString(),
          )
          as Map<String, dynamic>;
  await copy(
    'data/events/calendar.json',
    'calendar.json',
    expected: eventManifest['sha256'] as String,
  );
  await copy('data/events/manifest.json', 'calendar-manifest.json');
  final brightManifest =
      jsonDecode(
            await File(
              '${repo.path}/data/catalog/manifest.json',
            ).readAsString(),
          )
          as Map<String, dynamic>;
  final overlayManifest =
      jsonDecode(
            await File(
              '${repo.path}/data/catalog/overlays-manifest.json',
            ).readAsString(),
          )
          as Map<String, dynamic>;
  await copy(
    'data/catalog/bright-sky.json',
    'bright-sky.json',
    expected: brightManifest['derivedSha256'] as String,
  );
  final overlayBytes = await File(
    '${repo.path}/data/catalog/overlays.json',
  ).readAsBytes();
  if (sha256.convert(overlayBytes).toString() != overlayManifest['sha256']) {
    throw StateError('Canonical overlay checksum mismatch');
  }
  // Independently licensed figures retain canonical celestial anchors and hashes.
  final overlays =
      jsonDecode(utf8.decode(overlayBytes)) as Map<String, dynamic>;
  await copy('data/catalog/mobile-deep-sky.json', 'mobile-deep-sky.json');
  final extension =
      jsonDecode(
            await File('${output.path}/mobile-deep-sky.json').readAsString(),
          )
          as Map<String, dynamic>;
  final pinnedOpenNgc = (overlayManifest['sources'] as List).first;
  if (extension['schemaVersion'] != 1 ||
      extension['source']['sha256'] != pinnedOpenNgc['sha256'] ||
      extension['source']['url'] != pinnedOpenNgc['url']) {
    throw StateError('Unsupported OpenNGC supplement');
  }
  final additionalAliases =
      extension['aliasesById'] as Map<String, dynamic>? ?? const {};
  final deepSky = [
    for (final object
        in (overlays['deepSky'] as List).cast<Map<String, dynamic>>())
      {
        ...object,
        'aliases': {
          ...object['aliases'] as List,
          ...?(additionalAliases[object['id']] as List?),
        }.toList(),
      },
    ...extension['deepSky'] as List,
  ];
  final dsoBytes = utf8.encode(
    jsonEncode({
      'schemaVersion': overlays['schemaVersion'],
      'deepSky': deepSky,
      'art': overlays['art'],
    }),
  );
  await File('${output.path}/overlays.json').writeAsBytes(dsoBytes);
  files['overlays.json'] = sha256.convert(dsoBytes).toString();
  await Directory('${output.path}/sky-art').create(recursive: true);
  for (final entry in overlayManifest['artFiles'] as List) {
    final file = entry['file'] as String;
    await copy(
      file,
      'sky-art/${file.split('/').last}',
      expected: entry['sha256'] as String,
    );
  }
  await copy('data/branding/source/app-icon-fullbleed.png', 'app-icon.png');
  await copy('data/catalog/mobile-object-info.json', 'mobile-object-info.json');
  await copy(
    'data/catalog/mobile-discovery-names.json',
    'mobile-discovery-names.json',
  );
  await copy('data/catalog/sky-features.json', 'sky-features.json');
  await copy(
    'src/Modules/Catalog/Yorungez.Catalog.Infrastructure/Data/glossary.json',
    'glossary.json',
  );
  final sky =
      jsonDecode(
            await File('${repo.path}/data/sky/manifest.json').readAsString(),
          )
          as Map<String, dynamic>;
  await copy(
    'data/sky/eso0932a.jpg',
    'cosmic-sky.jpg',
    expected: sky['sha256'] as String,
  );
  await copy('data/sky/manifest.json', 'cosmic-sky.json');

  final media =
      jsonDecode(
            await File(
              '${repo.path}/data/catalog/object-media.json',
            ).readAsString(),
          )
          as Map<String, dynamic>;
  final sun =
      jsonDecode(
            await File(
              '${repo.path}/data/catalog/sun-content.json',
            ).readAsString(),
          )
          as Map<String, dynamic>;
  (media['images'] as Map<String, dynamic>)['sun'] =
      (sun['en'] as Map<String, dynamic>)['image'];
  final features =
      jsonDecode(await File('${output.path}/sky-features.json').readAsString())
          as Map<String, dynamic>;
  final milkyWay = features['milkyWay'] as Map<String, dynamic>;
  media['images'][milkyWay['id']] = milkyWay['image'];
  final nativeMedia =
      jsonDecode(
            await File(
              '${repo.path}/data/catalog/mobile-object-media.json',
            ).readAsString(),
          )
          as Map<String, dynamic>;
  if (nativeMedia['schemaVersion'] != 1) {
    throw StateError('Unsupported mobile media manifest');
  }
  (media['images'] as Map<String, dynamic>).addAll(
    nativeMedia['images'] as Map<String, dynamic>,
  );
  final mediaBytes = utf8.encode(jsonEncode(media));
  await File('${output.path}/object-media.json').writeAsBytes(mediaBytes);
  files['object-media.json'] = sha256.convert(mediaBytes).toString();
  for (final id in (media['images'] as Map<String, dynamic>).keys) {
    final entry =
        (media['images'] as Map<String, dynamic>)[id] as Map<String, dynamic>;
    await copy(
      (entry['file'] as String?) ?? 'src/Yorungez.Web/public${entry['url']}',
      'images/$id.jpg',
      expected: entry['sha256'] as String,
    );
  }
  final audioManifest =
      jsonDecode(
            await File('${repo.path}/data/audio/manifest.json').readAsString(),
          )
          as Map<String, dynamic>;
  await copy(
    'data/audio/cylinder-four.m4a',
    'cylinder-four.m4a',
    expected: audioManifest['sha256'] as String,
  );
  final notices = <String, String>{
    'flutter_secure_storage 11.2.0 — German Saprykin and contributors, BSD-3-Clause; https://pub.dev/packages/flutter_secure_storage':
        'third-party/flutter-account-plugins/flutter_secure_storage.LICENSE',
    'url_launcher 6.3.3 — The Flutter Authors, BSD-3-Clause; https://pub.dev/packages/url_launcher':
        'third-party/flutter-account-plugins/url_launcher.LICENSE',
    'Yorungez original code — Apache-2.0; https://github.com/YeloraStudio/yorungez':
        'LICENSE',
    'Astronomy Engine 2.1.19 — Don Cross; https://github.com/cosinekitty/astronomy':
        'third-party/astronomy-engine/LICENSE',
    'HYG 4.1 — David Nash / Astronomy Nexus; https://github.com/astronexus/HYG-Database':
        'third-party/hyg/LICENSE.md',
    'OpenNGC — Mattia Verga; https://github.com/mattiaverga/OpenNGC':
        'third-party/openngc/LICENSE.txt',
    'd3-celestial — Olaf Frohn; https://github.com/ofrohn/d3-celestial':
        'third-party/d3-celestial/LICENSE',
  };
  // Keep exact upstream notices accessible offline, independent of UI summaries.
  final noticeText = StringBuffer();
  noticeText.writeln(
    'timezone 0.11.2 — Dart authors. BSD-3-Clause; bundled IANA tzdb 2025c. https://pub.dev/packages/timezone',
  );
  noticeText.writeln(
    await File(
      '${repo.path}/third-party/flutter-account-plugins/timezone-LICENSE',
    ).readAsString(),
  );
  noticeText.writeln(
    await File('${repo.path}/third-party/sgp4/NOTICE.md').readAsString(),
  );
  noticeText.writeln(
    await File('${repo.path}/third-party/wmm2025/NOTICE.md').readAsString(),
  );
  noticeText.writeln(
    'path_provider — Flutter authors, BSD-3-Clause. https://pub.dev/packages/path_provider/license',
  );
  noticeText.writeln(
    '360-degree sky: ESO/S. Brunier, CC BY 4.0. https://www.eso.org/public/images/eso0932a/ Photographic composite, runtime filtered/projected, not astrometric point data. https://creativecommons.org/licenses/by/4.0/',
  );
  noticeText.writeln(
    await File(
      '${repo.path}/third-party/stellarium-art/NOTICE.md',
    ).readAsString(),
  );
  noticeText.writeln(
    await File(
      '${repo.path}/third-party/stellarium-art/UPSTREAM-description.md',
    ).readAsString(),
  );
  noticeText.writeln(
    'Cylinder Four by Chris Zabriskie. From the album Cylinders (2014). Licensed under CC BY 4.0. https://creativecommons.org/licenses/by/4.0/ https://chriszabriskie.com/cylinders/ Unmodified author audio; repeated playback and local volume control.',
  );
  for (final entry in notices.entries) {
    noticeText.writeln('# ${entry.key}');
    noticeText.writeln(
      await File('${repo.path}/${entry.value}').readAsString(),
    );
  }
  for (final entry in (media['images'] as Map<String, dynamic>).values) {
    noticeText.writeln(
      "${entry['credit']} — ${entry['license']} · ${entry['sourceUrl']} · ${entry['licenseUrl']}",
    );
  }
  final noticeBytes = utf8.encode(noticeText.toString());
  await File('${output.path}/notices.txt').writeAsBytes(noticeBytes);
  files['notices.txt'] = sha256.convert(noticeBytes).toString();
  await File('${output.path}/manifest.json').writeAsString(
    '${const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': 1,
      'catalogueVersion': brightManifest['version'],
      'epoch': 'J2000.0',
      'stars': brightManifest['starCount'],
      'constellations': brightManifest['constellationCount'],
      'deepSky': deepSky.length,
      'sourceDigests': {'bright-sky.json': brightManifest['derivedSha256'], 'overlays.json': overlayManifest['sha256']},
      'files': files,
    })}\n',
  );
  stdout.writeln(
    'Staged ${files.length} verified public assets. No data downloaded.',
  );
}
