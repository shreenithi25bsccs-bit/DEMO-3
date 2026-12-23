import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../models/artwork.dart';
import '../widgets/artwork_view.dart';
import 'artwork_exporter_stub.dart'
    if (dart.library.js_interop) 'artwork_exporter_web.dart'
    if (dart.library.io) 'artwork_exporter_io.dart'
    as platform;

/// The result of downloading one saved artwork as a PNG image.
class ArtworkDownload {
  final String fileName;
  final String location;
  final bool savedInBrowser;

  const ArtworkDownload({
    required this.fileName,
    required this.location,
    required this.savedInBrowser,
  });
}

/// Test hook to avoid touching the real Downloads folder in widget tests.
Future<String> Function(Uint8List bytes, String fileName)?
artworkImageSaverOverride;

String _fileNameFor(SavedArtwork artwork) {
  final slug = artwork.title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return 'hobby-hunt-${slug.isEmpty ? 'artwork' : slug}.png';
}

/// Renders a saved artwork (drawing, mandala or makeup look) as PNG bytes.
Future<Uint8List> renderArtworkPng(
  SavedArtwork artwork, {
  double width = 1200,
}) async {
  final aspect = artwork.aspectRatio.clamp(0.4, 4.0);
  final height = (width / aspect).roundToDouble();
  final size = ui.Size(width, height);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final bounds = ui.Offset.zero & size;
  canvas.drawRect(bounds, ui.Paint()..color = const ui.Color(0xFFFFFDF8));
  ArtworkPainter(artwork).paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.round(), height.round());
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) {
      throw StateError('Could not create the image.');
    }
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

/// Renders [artwork] to a PNG and downloads it to the user's laptop.
///
/// On the web this triggers a browser download. On desktop platforms it saves
/// into the Downloads folder (falling back to a temporary folder).
Future<ArtworkDownload> downloadArtworkImage(SavedArtwork artwork) async {
  final bytes = await renderArtworkPng(artwork);
  final fileName = _fileNameFor(artwork);
  final location = artworkImageSaverOverride != null
      ? await artworkImageSaverOverride!(bytes, fileName)
      : await platform.saveArtworkImage(bytes, fileName);
  return ArtworkDownload(
    fileName: fileName,
    location: location,
    savedInBrowser: kIsWeb,
  );
}
