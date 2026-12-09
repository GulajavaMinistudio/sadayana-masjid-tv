import 'dart:io';

import 'package:path/path.dart' as p;

const String _subpathPrefix = '/miqotul-khoir-tv-masjid-web/';

const Map<String, String> _mimeTypes = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.wasm': 'application/wasm',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.ttf': 'font/ttf',
  '.css': 'text/css; charset=utf-8',
  '.mp3': 'audio/mpeg',
};

Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.tryParse(args.first) ?? 8080 : 8080;
  final buildDir = Directory('build/web');
  if (!buildDir.existsSync()) {
    stderr.writeln(
      'build/web tidak ditemukan. Jalankan flutter build web dahulu.',
    );
    exitCode = 1;
    return;
  }

  final buildRoot = p.canonicalize(buildDir.path);
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln(
    'Serving build/web at http://localhost:$port$_subpathPrefix (zero COOP/COEP)',
  );

  await for (final request in server) {
    final path = request.uri.path;
    if (path == '/' || path == '/miqotul-khoir-tv-masjid-web') {
      await request.response.redirect(Uri.parse(_subpathPrefix));
      continue;
    }
    if (!path.startsWith(_subpathPrefix)) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      continue;
    }

    final rel = path.substring(_subpathPrefix.length);
    final safeRel = rel.isEmpty ? 'index.html' : rel;
    final resolvedPath = p.normalize(p.join(buildRoot, safeRel));
    if (!p.isWithin(buildRoot, resolvedPath)) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      continue;
    }

    if (!FileSystemEntity.isFileSync(resolvedPath)) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      continue;
    }

    final file = File(resolvedPath);
    final ext = p.extension(resolvedPath).toLowerCase();
    final contentType = _mimeTypes[ext] ?? 'application/octet-stream';
    request.response.headers.set(HttpHeaders.contentTypeHeader, contentType);
    request.response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    await request.response.addStream(file.openRead());
    await request.response.close();
  }
}
