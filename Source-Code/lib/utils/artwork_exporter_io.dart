import 'dart:io';
import 'dart:typed_data';

Future<String> saveArtworkImage(Uint8List bytes, String fileName) async {
  Directory? target;
  final candidates = <Directory>[];

  final env = Platform.environment;
  final home = env['USERPROFILE'] ?? env['HOME'];
  if (home != null && home.isNotEmpty) {
    candidates.add(Directory('$home${Platform.pathSeparator}Downloads'));
  }
  final xdg = env['XDG_DOWNLOAD_DIR'];
  if (xdg != null && xdg.isNotEmpty) {
    candidates.add(Directory(xdg));
  }
  if (Platform.isAndroid) {
    candidates.add(Directory('/storage/emulated/0/Download'));
  }

  for (final candidate in candidates) {
    try {
      if (await candidate.exists()) {
        target = candidate;
        break;
      }
    } catch (_) {
      // Try the next location.
    }
  }
  target ??= Directory.systemTemp;

  final dot = fileName.lastIndexOf('.');
  final stem = dot > 0 ? fileName.substring(0, dot) : fileName;
  final extension = dot > 0 ? fileName.substring(dot) : '';
  var file = File('${target.path}${Platform.pathSeparator}$fileName');
  var suffix = 1;
  try {
    while (await file.exists()) {
      suffix += 1;
      file = File(
        '${target.path}${Platform.pathSeparator}$stem-$suffix$extension',
      );
    }
    await file.writeAsBytes(bytes, flush: true);
  } catch (_) {
    // If the Downloads folder is not writable, fall back to a safe temp file.
    var fallback = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName',
    );
    var fallbackSuffix = 1;
    while (await fallback.exists()) {
      fallbackSuffix += 1;
      fallback = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}$stem-$fallbackSuffix$extension',
      );
    }
    await fallback.writeAsBytes(bytes, flush: true);
    file = fallback;
  }
  return file.path;
}
