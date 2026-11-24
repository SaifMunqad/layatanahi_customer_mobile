import 'dart:convert';
import 'dart:io';

/// Synchronizes shared Web JSON translations (`translations/<locale>/shared.json`
/// and `translations/<locale>/pages/customer.json`) with mobile-only ARB overrides
/// (`lib/l10n/mobile_<locale>.arb`) to generate `lib/l10n/app_<locale>.arb`,
/// then invokes `flutter gen-l10n`.
///
/// Usage:
///   dart run tool/sync_l10n.dart [--no-gen]
Future<void> main(List<String> args) async {
  final runGen = !args.contains('--no-gen');
  final root = Directory.current.path;
  final translationsDir = Directory('$root/translations');
  final l10nDir = Directory('$root/lib/l10n');

  final mobileDir = Directory('$root/lib/l10n_mobile');

  if (!translationsDir.existsSync()) {
    stderr.writeln(
      'Missing translations submodule at ${translationsDir.path}.\n'
      'Run: git submodule update --init --recursive',
    );
    exitCode = 1;
    return;
  }
  if (!l10nDir.existsSync()) {
    stderr.writeln('Missing lib/l10n directory at ${l10nDir.path}.');
    exitCode = 1;
    return;
  }

  const section = 'customer';
  // Maps output ARB locale -> source folder inside translations/.
  const localeMap = <String, String>{
    'en': 'en',
    'fa_AF': 'fa_AF',
    'fa': 'fa_AF', // Flutter requires base 'fa' alongside 'fa_AF'.
    'ps': 'ps',
    'ar': 'ar', // Optional in translations/; mobile_ar.arb is preserved if added.
  };

  final mobileEn = _readArb('${mobileDir.path}/mobile_en.arb');
  final mobileEnKeys = {
    for (final k in mobileEn.keys)
      if (!k.startsWith('@')) k,
  };

  // 1. Load & flatten template locale (en) from shared.json + pages/customer.json.
  final enMerged = _loadSectionBundle(translationsDir.path, 'en', section);
  final enFlat = <String, String>{};
  _flatten(enMerged, '', enFlat);

  // Build deterministic dotPath -> arbKey mapping, avoiding collisions.
  final dotPathToArbKey = <String, String>{};
  final usedArbKeys = <String>{...mobileEnKeys};
  final sortedPaths = enFlat.keys.toList()..sort();

  for (final dotPath in sortedPaths) {
    final baseKey = _toSafeIdentifier(dotPath, isPlaceholder: false);
    var candidate = baseKey;
    var suffix = 2;
    while (usedArbKeys.contains(candidate)) {
      candidate = '${baseKey}_$suffix';
      suffix++;
    }
    usedArbKeys.add(candidate);
    dotPathToArbKey[dotPath] = candidate;
  }

  // Extract template placeholders per dotPath from English values.
  final templatePlaceholders = <String, _PlaceholderSpec>{};
  final enConvertedValues = <String, String>{};

  for (final dotPath in sortedPaths) {
    final raw = enFlat[dotPath] ?? '';
    final spec = _extractPlaceholders(raw);
    templatePlaceholders[dotPath] = spec;
    enConvertedValues[dotPath] = _convertToIcu(raw, spec);
  }

  // 2. Emit each ARB file.
  const encoder = JsonEncoder.withIndent('  ');
  var generatedCount = 0;

  for (final entry in localeMap.entries) {
    final arbLocale = entry.key;
    final srcLocale = entry.value;
    final mobilePath = '${mobileDir.path}/mobile_$arbLocale.arb';
    final mobileData = _readArb(mobilePath);

    final srcDir = Directory('${translationsDir.path}/$srcLocale');
    final hasWebLocale = srcDir.existsSync();

    if (!hasWebLocale && mobileData.isEmpty) {
      continue;
    }

    final output = <String, dynamic>{'@@locale': arbLocale};

    // Write mobile-only keys first (preserving exact keys & @metadata).
    mobileData.forEach((k, v) {
      if (k == '@@locale') return;
      output[k] = v;
    });

    if (hasWebLocale) {
      final merged =
          _loadSectionBundle(translationsDir.path, srcLocale, section);
      final flat = <String, String>{};
      _flatten(merged, '', flat);

      for (final dotPath in sortedPaths) {
        final arbKey = dotPathToArbKey[dotPath]!;
        if (mobileEnKeys.contains(arbKey)) continue;

        final rawVal = flat[dotPath];
        if (rawVal == null) continue; // Missing key falls back to app_en.arb.

        final spec = templatePlaceholders[dotPath]!;
        final converted = arbLocale == 'en'
            ? enConvertedValues[dotPath]!
            : _convertToIcu(rawVal, spec);

        output[arbKey] = converted;

        if (arbLocale == 'en' && spec.safeOrder.isNotEmpty) {
          output['@$arbKey'] = <String, dynamic>{
            'description': 'Synced from web ($section): $dotPath',
            'placeholders': <String, dynamic>{
              for (final ph in spec.safeOrder) ph: <String, dynamic>{'type': 'String'},
            },
          };
        }
      }
    }

    final outFile = File('${l10nDir.path}/app_$arbLocale.arb');
    outFile.writeAsStringSync('${encoder.convert(output)}\n');
    generatedCount++;
    final keyCount = output.keys.where((k) => !k.startsWith('@')).length;
    stdout.writeln('Generated lib/l10n/app_$arbLocale.arb ($keyCount keys)');
  }

  stdout.writeln(
    'Synced $generatedCount ARB files from translations/ (shared + $section).',
  );

  if (runGen) {
    stdout.writeln('Running flutter gen-l10n...');
    final result = await Process.run(
      'flutter',
      ['gen-l10n'],
      workingDirectory: root,
      runInShell: Platform.isWindows,
    );
    if (result.stdout.toString().trim().isNotEmpty) {
      stdout.write(result.stdout);
    }
    if (result.stderr.toString().trim().isNotEmpty) {
      stderr.write(result.stderr);
    }
    if (result.exitCode != 0) {
      stderr.writeln('flutter gen-l10n failed with exit code ${result.exitCode}.');
      exitCode = result.exitCode;
      return;
    }
    stdout.writeln('flutter gen-l10n completed successfully.');
  }
}

Map<String, dynamic> _loadSectionBundle(
  String translationsRoot,
  String locale,
  String section,
) {
  final shared = _readJson('$translationsRoot/$locale/shared.json');
  final page = _readJson('$translationsRoot/$locale/pages/$section.json');
  return _mergeDeep(shared, page);
}

Map<String, dynamic> _readJson(String path) {
  final file = File(path);
  if (!file.existsSync()) return <String, dynamic>{};
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is Map<String, dynamic>) return decoded;
  return <String, dynamic>{};
}

Map<String, dynamic> _readArb(String path) {
  final file = File(path);
  if (!file.existsSync()) return <String, dynamic>{};
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is Map<String, dynamic>) return decoded;
  return <String, dynamic>{};
}

Map<String, dynamic> _mergeDeep(
  Map<String, dynamic> target,
  Map<String, dynamic> source,
) {
  final next = <String, dynamic>{...target};
  source.forEach((key, value) {
    final existing = next[key];
    if (value is Map<String, dynamic> && existing is Map<String, dynamic>) {
      next[key] = _mergeDeep(existing, value);
    } else {
      next[key] = value;
    }
  });
  return next;
}

void _flatten(dynamic node, String prefix, Map<String, String> out) {
  if (node is Map) {
    final keys = node.keys.map((e) => e.toString()).toList()..sort();
    for (final k in keys) {
      final nextPrefix = prefix.isEmpty ? k : '$prefix.$k';
      _flatten(node[k], nextPrefix, out);
    }
  } else if (node is List) {
    for (var i = 0; i < node.length; i++) {
      final nextPrefix = prefix.isEmpty ? '$i' : '$prefix.$i';
      _flatten(node[i], nextPrefix, out);
    }
  } else if (prefix.isNotEmpty) {
    out[prefix] = node?.toString() ?? '';
  }
}

class _PlaceholderSpec {
  _PlaceholderSpec(this.rawToSafe, this.safeOrder);
  final Map<String, String> rawToSafe;
  final List<String> safeOrder;
}

final _colonVarRe = RegExp(r'(?<![A-Za-z0-9_/]):([a-zA-Z_][a-zA-Z0-9_]*)');
final _braceVarRe = RegExp(r'\{([a-zA-Z_][a-zA-Z0-9_]*)\}');

_PlaceholderSpec _extractPlaceholders(String text) {
  final rawToSafe = <String, String>{};
  final safeOrder = <String>[];
  final usedSafe = <String>{};

  void addRaw(String raw) {
    if (rawToSafe.containsKey(raw)) return;
    var candidate = _toSafeIdentifier(raw, isPlaceholder: true);
    var suffix = 2;
    while (usedSafe.contains(candidate)) {
      candidate = '${_toSafeIdentifier(raw, isPlaceholder: true)}$suffix';
      suffix++;
    }
    usedSafe.add(candidate);
    rawToSafe[raw] = candidate;
    safeOrder.add(candidate);
  }

  for (final m in _colonVarRe.allMatches(text)) {
    addRaw(m.group(1)!);
  }
  for (final m in _braceVarRe.allMatches(text)) {
    addRaw(m.group(1)!);
  }
  return _PlaceholderSpec(rawToSafe, safeOrder);
}

String _convertToIcu(String text, _PlaceholderSpec spec) {
  var result = text.replaceAllMapped(_braceVarRe, (m) {
    final raw = m.group(1)!;
    final safe = spec.rawToSafe[raw];
    if (safe != null) return '{$safe}';
    return raw;
  });

  result = result.replaceAllMapped(_colonVarRe, (m) {
    final raw = m.group(1)!;
    final safe = spec.rawToSafe[raw];
    if (safe != null) return '{$safe}';
    return m.group(0)!;
  });

  return result;
}

const _dartReservedWords = <String>{
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'of',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'type',
  'typedef',
  'var',
  'void',
  'when',
  'with',
  'while',
  'yield',
};

String _toSafeIdentifier(String input, {required bool isPlaceholder}) {
  final parts = input
      .split(RegExp(r'[^a-zA-Z0-9]+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return isPlaceholder ? 'param' : 'key';
  }
  final buf = StringBuffer();
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    if (i == 0) {
      buf.write(p[0].toLowerCase());
      if (p.length > 1) buf.write(p.substring(1));
    } else {
      buf.write(p[0].toUpperCase());
      if (p.length > 1) buf.write(p.substring(1));
    }
  }
  var res = buf.toString();
  if (res.isEmpty || RegExp(r'^[0-9]').hasMatch(res)) {
    res = isPlaceholder ? 'p$res' : 'k$res';
  }
  if (_dartReservedWords.contains(res)) {
    res = isPlaceholder ? '${res}Value' : '${res}Label';
  }
  return res;
}
