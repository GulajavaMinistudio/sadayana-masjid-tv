// Mechanical Clean Architecture import-purity guards for Android TV & Web.
//
// Spec: docs/spec/flutter-web-pwa-spec.md (CON-005, AC-012)
// Plan: docs/plan/flutter-web-pwa-plan.md (TASK-020)
// Ref:  docs/ARCHITECTURE.md (§5.2 INV-001..INV-004, §6.2)

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

enum _LexerState { code, singleQuoted, doubleQuoted }

/// Strips `//` line comments and `/* ... */` block comments while preserving
/// string literals so doc comments (e.g. `/// ... dart:io`) never produce false
/// positives when extracting `import` / `export` directives.
String _stripComments(String source) {
  final buffer = StringBuffer();
  var state = _LexerState.code;
  var isRawString = false;
  var blockDepth = 0;
  var i = 0;

  while (i < source.length) {
    final ch = source[i];
    final next = i + 1 < source.length ? source[i + 1] : '';

    if (state == _LexerState.code) {
      if (blockDepth == 0 && ch == '/' && next == '/') {
        while (i < source.length && source[i] != '\n') {
          i++;
        }
        continue;
      }
      if (ch == '/' && next == '*') {
        blockDepth++;
        i += 2;
        continue;
      }
      if (blockDepth > 0 && ch == '*' && next == '/') {
        blockDepth--;
        i += 2;
        continue;
      }
      if (blockDepth > 0) {
        i++;
        continue;
      }
      if (ch == "'" || ch == '"') {
        isRawString = i > 0 && source[i - 1] == 'r';
        state = ch == "'" ? _LexerState.singleQuoted : _LexerState.doubleQuoted;
      }
      buffer.write(ch);
      i++;
      continue;
    }

    buffer.write(ch);
    final quote = state == _LexerState.singleQuoted ? "'" : '"';
    if (!isRawString && ch == r'\') {
      if (i + 1 < source.length) {
        buffer.write(source[i + 1]);
        i += 2;
        continue;
      }
    } else if (ch == quote) {
      state = _LexerState.code;
      isRawString = false;
    }
    i++;
  }

  return buffer.toString();
}

/// Lists all `.dart` files under [relativeDir], throwing loudly if missing.
List<File> _dartFilesIn(String relativeDir) {
  final dir = Directory(relativeDir);
  if (!dir.existsSync()) {
    throw StateError(
      'Required directory "$relativeDir" not found from "${Directory.current.path}".',
    );
  }
  final files =
      dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return files;
}

String _normalizePath(String path) => path.replaceAll(r'\', '/');

/// Extracts full `import ...;` and `export ...;` directives from [source].
List<String> _extractDirectives(String source) {
  final clean = _stripComments(source);
  final regex = RegExp(r'(?:^|\n)\s*(?:import|export)\s+[^;]+;');
  return regex.allMatches(clean).map((m) => m.group(0)!.trim()).toList();
}

/// Scans [files] and returns `<relativePath>: <directive>` for every directive
/// matching any pattern in [forbiddenPatterns].
List<String> _findViolations(List<File> files, List<RegExp> forbiddenPatterns) {
  final violations = <String>[];
  for (final file in files) {
    final normalizedPath = _normalizePath(file.path);
    final directives = _extractDirectives(file.readAsStringSync());
    for (final directive in directives) {
      for (final pattern in forbiddenPatterns) {
        if (pattern.hasMatch(directive)) {
          violations.add('$normalizedPath -> $directive');
          break;
        }
      }
    }
  }
  return violations;
}

void main() {
  group('Web Clean Architecture import purity (CON-005, AC-012)', () {
    test(
      'lib/domain/ has 0 Flutter, SQLite, Firebase, dart:io, js_interop, or web imports',
      () {
        final files = _dartFilesIn('lib/domain');
        expect(files, isNotEmpty);

        final violations = _findViolations(files, [
          RegExp(r'package:flutter/'),
          RegExp(r'package:sqflite'),
          RegExp(r'package:sqlite'),
          RegExp(r'package:firebase_'),
          RegExp(r'''['"]dart:io['"]'''),
          RegExp(r'''['"]dart:html['"]'''),
          RegExp(r'''['"]dart:js'''),
          RegExp(r'package:web/'),
        ]);

        expect(
          violations,
          isEmpty,
          reason:
              'lib/domain/ must remain 100% pure Dart (INV-001): $violations',
        );
      },
    );

    test('lib/core/ has 0 domain, data, or presentation imports', () {
      final files = _dartFilesIn('lib/core');
      expect(files, isNotEmpty);

      final violations = _findViolations(files, [
        RegExp(r'package:miqotul_khoir_tv/(domain|data|presentation)/'),
        RegExp(r'''['"](\.\./)+(domain|data|presentation)/'''),
      ]);

      expect(
        violations,
        isEmpty,
        reason:
            'lib/core/ must not import domain/data/presentation: $violations',
      );
    });

    test(
      'lib/presentation/ has 0 dart:io, 0 conditional imports, and 0 lib/data/ imports',
      () {
        final files = _dartFilesIn('lib/presentation');
        expect(files, isNotEmpty);

        final violations = _findViolations(files, [
          RegExp(r'''['"]dart:io['"]'''),
          RegExp(r'\bif\s*\(\s*dart\.library\.'),
          RegExp(r'package:miqotul_khoir_tv/data/'),
          RegExp(r'''['"](\.\./)+data/'''),
        ]);

        expect(
          violations,
          isEmpty,
          reason:
              'lib/presentation/ must have 0 dart:io, 0 conditional imports, and 0 data/ imports (INV-002): $violations',
        );
      },
    );

    test('lib/data/ has 0 lib/presentation/ and 0 lib/core/ imports', () {
      final files = _dartFilesIn('lib/data');
      expect(files, isNotEmpty);

      final violations = _findViolations(files, [
        RegExp(r'package:miqotul_khoir_tv/(presentation|core)/'),
        RegExp(r'''['"](\.\./)+(presentation|core)/'''),
      ]);

      expect(
        violations,
        isEmpty,
        reason:
            'lib/data/ must not import lib/presentation/ or lib/core/ (INV-003): $violations',
      );
    });

    test(
      'lib/core/ keeps dart:js_interop and package:web isolated inside *_web.dart files',
      () {
        final nonWebCoreFiles = _dartFilesIn('lib/core').where((file) {
          final p = _normalizePath(file.path);
          return !p.endsWith('_web.dart');
        }).toList();

        final violations = _findViolations(nonWebCoreFiles, [
          RegExp(r'''['"]dart:js'''),
          RegExp(r'package:web/'),
        ]);

        expect(
          violations,
          isEmpty,
          reason:
              'JS interop and package:web inside lib/core/ must live strictly in *_web.dart: $violations',
        );
      },
    );

    test(
      'only lib/main.dart imports lib/bootstrap/ (outside lib/bootstrap/)',
      () {
        final allLibFiles = _dartFilesIn('lib');
        expect(allLibFiles, isNotEmpty);

        final outsideBootstrap = allLibFiles.where((file) {
          final p = _normalizePath(file.path);
          return p != 'lib/main.dart' && !p.startsWith('lib/bootstrap/');
        }).toList();

        final violations = _findViolations(outsideBootstrap, [
          RegExp(r'package:miqotul_khoir_tv/bootstrap/'),
          RegExp(r'''['"](\.\./)*bootstrap/'''),
        ]);

        expect(
          violations,
          isEmpty,
          reason:
              'Only Composition Root lib/main.dart may import lib/bootstrap/: $violations',
        );
      },
    );
  });
}
