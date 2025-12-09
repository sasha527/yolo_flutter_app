import 'dart:typed_data';
import 'package:camera/camera.dart';

class CameraUtils {
  /// Convert YUV420 camera frame to RGB
  static Uint8List convertYUV420toRGB(CameraImage image) {
    final int width = image.width;
    final int height = image.height;
    final int uvRowStride = image.planes[1].bytesPerRow;
    final int uvPixelStride = image.planes[1].bytesPerPixel!;

    var img = Uint8List(width * height * 3);

    int index = 0;
    for (int y = 0; y < height; y++) {
      final int uvRow = (y / 2).floor();
      for (int x = 0; x < width; x++) {
        final int uvCol = (x / 2).floor();

        final int uvIndex = uvRow * uvRowStride + uvCol * uvPixelStride;

        final yp = image.planes[0].bytes[y * image.planes[0].bytesPerRow + x];
        final up = image.planes[1].bytes[uvIndex];
        final vp = image.planes[2].bytes[uvIndex];

        // YUV to RGB
        int r = (yp + (1.370705 * (vp - 128))).round();
        int g = (yp - (0.337633 * (up - 128)) - (0.698001 * (vp - 128))).round();
        int b = (yp + (1.732446 * (up - 128))).round();

        r = r.clamp(0, 255);
        g = g.clamp(0, 255);
        b = b.clamp(0, 255);

        img[index++] = r;
        img[index++] = g;
        img[index++] = b;
      }
    }
    return img;
  }
}
