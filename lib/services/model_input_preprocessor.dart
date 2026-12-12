import 'dart:typed_data';
import 'dart:ui' as ui;

class ModelInputPreprocessor {
  static const int width = 224;
  static const int height = 224;
  static const int channels = 3;

  Future<Float32List> preprocess(Uint8List encodedImage) async {
    if (encodedImage.isEmpty) {
      throw const FormatException('Image bytes are empty.');
    }

    ui.Codec? codec;
    ui.Image? source;
    ui.Image? resized;
    ui.Picture? picture;
    try {
      codec = await ui.instantiateImageCodec(encodedImage);
      source = (await codec.getNextFrame()).image;

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(
        source,
        ui.Rect.fromLTWH(
          0,
          0,
          source.width.toDouble(),
          source.height.toDouble(),
        ),
        ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.low,
      );
      picture = recorder.endRecording();
      resized = await picture.toImage(width, height);

      final byteData = await resized.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        throw const FormatException('Could not read resized image pixels.');
      }
      final rgba = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      return normalizeRgba(rgba);
    } finally {
      picture?.dispose();
      resized?.dispose();
      source?.dispose();
      codec?.dispose();
    }
  }

  static Float32List normalizeRgba(Uint8List rgba) {
    const pixelCount = width * height;
    if (rgba.length != pixelCount * 4) {
      throw ArgumentError.value(
        rgba.length,
        'rgba.length',
        'Expected ${pixelCount * 4} RGBA bytes.',
      );
    }

    final normalized = Float32List(pixelCount * channels);
    for (var pixel = 0; pixel < pixelCount; pixel++) {
      final sourceOffset = pixel * 4;
      final targetOffset = pixel * channels;
      normalized[targetOffset] = _normalize(rgba[sourceOffset]);
      normalized[targetOffset + 1] = _normalize(rgba[sourceOffset + 1]);
      normalized[targetOffset + 2] = _normalize(rgba[sourceOffset + 2]);
    }
    return normalized;
  }

  static double _normalize(int pixel) => pixel / 127.5 - 1.0;
}
