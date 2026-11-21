import 'dart:io';
import 'dart:ui' as ui;
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service managing high-definition [RepaintBoundary] image capture,
/// photo gallery saving via [Gal], and 1-tap social sharing via [SharePlus].
abstract final class StudioExportService {
  /// Captures PNG bytes from the provided [boundaryKey] scaled to [aspectRatio]'s 1080px resolution.
  static Future<Uint8List?> capturePngBytes({
    required GlobalKey boundaryKey,
    required StudioAspectRatio aspectRatio,
  }) async {
    final BuildContext? context = boundaryKey.currentContext;
    if (context == null) return null;

    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;

    final double renderedWidth = renderObject.size.width;
    if (renderedWidth <= 0) return null;

    // Calculate exact pixel ratio for 1080px export width
    final double pixelRatio =
        (aspectRatio.exportWidth / renderedWidth).clamp(1.0, 4.0);

    final ui.Image image = await renderObject.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (byteData == null) return null;

    return byteData.buffer.asUint8List();
  }

  /// Saves image bytes to temporary disk storage and returns the local file path.
  static Future<String> writeToTempFile(
    Uint8List bytes, {
    String prefix = 'flexgpa_card',
  }) async {
    final Directory tempDir = await getTemporaryDirectory();
    final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final String filePath = '${tempDir.path}/${prefix}_$timestamp.png';
    final File file = File(filePath);
    await file.writeAsBytes(bytes);
    return filePath;
  }

  /// Saves the captured image file directly into the device's Gallery (Album "FlexGPA").
  static Future<bool> saveToGallery(String filePath) async {
    try {
      final bool hasPermission = await Gal.hasPermission(toAlbum: true);
      if (!hasPermission) {
        final bool granted = await Gal.requestPermission(toAlbum: true);
        if (!granted) return false;
      }

      await Gal.putImage(filePath, album: 'FlexGPA');
      return true;
    } catch (e) {
      debugPrint('StudioExportService.saveToGallery error: $e');
      return false;
    }
  }

  /// Opens the native Share Sheet with the rendered card attached.
  static Future<void> shareCard({
    required String filePath,
    String caption = 'Tạo bằng FlexGPA Studio ✨',
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        text: caption,
      ),
    );
  }
}
