import 'dart:io';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';


class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;
  final String label;
  final double confidence;

  BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.label,
    required this.confidence,
  });
}

class YOLOService {
  static Interpreter? _interpreter;

  static const String modelPath = "assets/models/yolov5s_f16.tflite";

  static List<String> labels = [
    'person','bicycle','car','motorbike','aeroplane','bus','train','truck','boat',
    'traffic light','fire hydrant','stop sign','parking meter','bench','bird','cat','dog',
    'horse','sheep','cow','elephant','bear','zebra','giraffe','backpack','umbrella',
    'handbag','tie','suitcase','frisbee','skis','snowboard','sports ball','kite',
    'baseball bat','baseball glove','skateboard','surfboard','tennis racket','bottle',
    'wine glass','cup','fork','knife','spoon','bowl','banana','apple','sandwich',
    'orange','broccoli','carrot','hot dog','pizza','donut','cake','chair','sofa',
    'pottedplant','bed','diningtable','toilet','tvmonitor','laptop','mouse','remote',
    'keyboard','cell phone','microwave','oven','toaster','sink','refrigerator','book',
    'clock','vase','scissors','teddy bear','hair drier','toothbrush'
  ];

  // ==============================================================
  // LOAD MODEL
  // ==============================================================
  static Future<void> loadModel() async {
    if (_interpreter != null) return;
    _interpreter = await Interpreter.fromAsset(modelPath);
  }

  // ==============================================================
  // ANALYZE IMAGE (PHOTO)
  // ==============================================================
  static Future<List<BoundingBox>> analyzeImage(File file) async {
    await loadModel();
    const int inputSize = 160;

    // Read and resize using image package
    final bytes = file.readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return [];

    final resized = img.copyResize(decoded, width: inputSize, height: inputSize);

    final inputTensor = _imageTo4DTensor(resized, inputSize);

    // YOLO output: 25200 × 85
    final outputFlat = List<double>.filled(25200 * 85, 0.0);

    _interpreter!.run(inputTensor, outputFlat);

    final parsed = _parseYOLO(_reshapeTo2D(outputFlat, 25200, 85));
    return parsed;
  }

  // ==============================================================
  // ANALYZE CAMERA FRAME
  // ==============================================================
  static Future<List<BoundingBox>> analyzeLiveCamera(CameraImage image) async {
    await loadModel();
    const int inputSize = 160;

    img.Image rgb = _convertYUV420(image);
    img.Image resized = img.copyResize(rgb, width: inputSize, height: inputSize);

    final inputTensor = _imageTo4DTensor(resized, inputSize);

    final outputFlat = List<double>.filled(25200 * 85, 0.0);

    _interpreter!.run(inputTensor, outputFlat);

    return _parseYOLO(_reshapeTo2D(outputFlat, 25200, 85));
  }

  // ==============================================================
  // convert img.Image → 4D TENSOR [1, size, size, 3]
  // ==============================================================
 static List<List<List<List<double>>>> _imageTo4DTensor(
    img.Image image, int size) {
  return [
    List.generate(size, (y) {
      return List.generate(size, (x) {
        final int p = image.getPixel(x, y);

        // Image package: ARGB 32-bit → вручну дістаємо канали
        final r = (p >> 24) & 0xFF;
        final g = (p >> 16) & 0xFF;
        final b = (p >> 8) & 0xFF;

        return [
          r / 255.0,
          g / 255.0,
          b / 255.0,
        ];
      });
    })
  ];
}


  // ==============================================================
  // RESHAPE FLAT → 2D MATRIX [N, M]
  // ==============================================================
  static List<List<double>> _reshapeTo2D(
      List<double> list, int rows, int cols) {
    List<List<double>> matrix =
        List.generate(rows, (_) => List.filled(cols, 0.0));

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        matrix[r][c] = list[r * cols + c];
      }
    }
    return matrix;
  }

  // ==============================================================
  // YOLO PARSER
  // ==============================================================
  static List<BoundingBox> _parseYOLO(List<List<double>> output) {
    List<BoundingBox> boxes = [];

    for (int i = 0; i < output.length; i++) {
      final row = output[i];

      final double objConf = row[4];
      if (objConf < 0.35) continue;

      double cx = row[0];
      double cy = row[1];
      double w = row[2];
      double h = row[3];

      double maxProb = -1;
      int classId = -1;

      for (int c = 5; c < 85; c++) {
        if (row[c] > maxProb) {
          maxProb = row[c];
          classId = c - 5;
        }
      }

      boxes.add(
        BoundingBox(
          x: cx - w / 2,
          y: cy - h / 2,
          width: w,
          height: h,
          label: labels[classId],
          confidence: objConf * maxProb,
        ),
      );
    }

    return boxes;
  }

  // ==============================================================
  // YUV420 → RGB (image package format)
  // ==============================================================
  static img.Image _convertYUV420(CameraImage image) {
    final int width = image.width;
    final int height = image.height;

    final img.Image rgb = img.Image(width, height);

    final Plane Y = image.planes[0];
    final Plane U = image.planes[1];
    final Plane V = image.planes[2];

    int uvRowStride = U.bytesPerRow;
    int uvPixelStride = U.bytesPerPixel!;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int yp = Y.bytes[y * Y.bytesPerRow + x];

        int uvIndex = (y ~/ 2) * uvRowStride + (x ~/ 2) * uvPixelStride;

        final int up = U.bytes[uvIndex];
        final int vp = V.bytes[uvIndex];

        int r = (yp + 1.370705 * (vp - 128)).round().clamp(0, 255);
        int g = (yp - 0.337633 * (up - 128) - 0.698001 * (vp - 128)).round().clamp(0, 255);
        int b = (yp + 1.732446 * (up - 128)).round().clamp(0, 255);

        rgb.setPixelRgba(x, y, r, g, b);
      }
    }

    return rgb;
  }
}
