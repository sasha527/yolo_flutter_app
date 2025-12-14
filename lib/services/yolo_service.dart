import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BoundingBox {
  final double x;      
  final double y;      
  final double width;  
  final double height; 
  final String label;
  final double confidence;

  const BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.label,
    required this.confidence,
  });
}

class YOLOService {
  YOLOService._();

  static Interpreter? _interpreter;

 
  static const String _modelV5Path = 'assets/models/yolov5s_f16.tflite';
  static const String _modelV5BackupPath = 'assets/models/yolov5s_fp32_backup.tflite';
  static const String _modelV8Path = 'assets/models/yolov8n_fp16.tflite';

 
  static String _currentModelId = 'yolov5';
  static String _currentModelPath = _modelV5Path;

  
  static late int inputSize;
  static late int numBoxes;
  static late int numAttributes;

 
  static const List<String> labels = [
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


  static Future<void> loadModel() async {
    final prefs = await SharedPreferences.getInstance();
    final selectedId = prefs.getString('selected_model') ?? 'yolov5';

    if (_interpreter != null && selectedId == _currentModelId) {
      return;
    }

    _interpreter?.close();
    _interpreter = null;

    _currentModelId = selectedId;

    switch (selectedId) {
      case 'yolov8':
        _currentModelPath = _modelV8Path;
        break;
      case 'backup':
        _currentModelPath = _modelV5BackupPath;
        break;
      default:
        _currentModelPath = _modelV5Path;
    }

    print("🔵 [YOLO] Loading model: $_currentModelId → $_currentModelPath");

    _interpreter = await Interpreter.fromAsset(
      _currentModelPath,
      options: InterpreterOptions()..threads = 2,
    );

    final inputTensor = _interpreter!.getInputTensor(0);
    final outputTensor = _interpreter!.getOutputTensor(0);

    final inputShape = inputTensor.shape;
    final outputShape = outputTensor.shape;

    inputSize = inputShape[1];
    numBoxes = outputShape[1];
    numAttributes = outputShape[2];

    print("✅ [YOLO] Model loaded");
    print("   Input shape : $inputShape");
    print("   Output shape: $outputShape");
  }


  static Future<void> loadModelFor(String modelId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_model', modelId);

    if (_interpreter != null && _currentModelId == modelId) {
      print("⚡ [YOLO] '$modelId' already loaded → skip");
      return;
    }

    print("🔄 [YOLO] Switching model → $modelId");

    _interpreter?.close();
    _interpreter = null;

    _currentModelId = modelId;

    switch (modelId) {
      case 'yolov8':
        _currentModelPath = _modelV8Path;
        break;
      case 'backup':
        _currentModelPath = _modelV5BackupPath;
        break;
      default:
        _currentModelPath = _modelV5Path;
    }

    print("🔵 [YOLO] Loading model file: $_currentModelPath");

    _interpreter = await Interpreter.fromAsset(
      _currentModelPath,
      options: InterpreterOptions()..threads = 2,
    );

    final inputTensor = _interpreter!.getInputTensor(0);
    final outputTensor = _interpreter!.getOutputTensor(0);

    final inputShape = inputTensor.shape;
    final outputShape = outputTensor.shape;

    inputSize = inputShape[1];
    numBoxes = outputShape[1];
    numAttributes = outputShape[2];

    print("✅ [YOLO] Model switched successfully!");
    print("   Input shape : $inputShape");
    print("   Output shape: $outputShape");
  }


  static Future<List<BoundingBox>> analyzeImage(File file) async {
    await loadModel();

    final bytes = file.readAsBytesSync();
    final original = img.decodeImage(bytes);
    if (original == null) return [];

    final srcW = original.width;
    final srcH = original.height;

    final letterboxed = _letterbox(original, inputSize);
    final tensor = _toTensor(letterboxed);

    final output = List.generate(
      1,
      (_) => List.generate(
        numBoxes,
        (_) => List<double>.filled(numAttributes, 0),
      ),
    );

    final sw = Stopwatch()..start();
    _interpreter!.run(tensor, output);
    sw.stop();

    print("[YOLO] Inference (${_currentModelId}): ${sw.elapsedMilliseconds} ms");

    final raw = _parse(output[0]);
    final corrected = raw.map((b) {
      return _correctBox(b, srcW, srcH, letterboxed.width, letterboxed.height);
    }).toList();

    return corrected;
  }

 
  static img.Image _letterbox(img.Image src, int size) {
    final r = size / max(src.width, src.height);

    final newW = (src.width * r).round();
    final newH = (src.height * r).round();

    final resized = img.copyResize(
      src,
      width: newW,
      height: newH,
    );

    final canvas = img.Image(size, size);
    canvas.fill(0xFF7F7F7F);

    final padX = ((size - newW) / 2).round();
    final padY = ((size - newH) / 2).round();

    img.copyInto(canvas, resized, dstX: padX, dstY: padY);

    return canvas;
  }


  static List<List<List<List<double>>>> _toTensor(img.Image image) {
    final size = image.width;

    return [
      List.generate(size, (y) {
        return List.generate(size, (x) {
          final pixel = image.getPixel(x, y);
          return [
            img.getRed(pixel) / 255.0,
            img.getGreen(pixel) / 255.0,
            img.getBlue(pixel) / 255.0,
          ];
        });
      }),
    ];
  }


static List<BoundingBox> _parse(List<List<double>> out) {
  
  if (_currentModelId == 'yolov8' || numAttributes > 200) {
    print("🟣 Using YOLOv8 parser");
    return _parseYoloV8(out);
  }

 
  print("🟢 Using YOLOv5 parser");
  return _parseYoloV5(out);
}



  static List<BoundingBox> _parseYoloV5(List<List<double>> out) {
    final results = <BoundingBox>[];

    for (final row in out) {
      if (row.length < 6) continue;

      final objConf = row[4];
      if (objConf < 0.35) continue;

      double maxClassProb = 0;
      int classId = -1;

      for (int c = 5; c < numAttributes; c++) {
        if (row[c] > maxClassProb) {
          maxClassProb = row[c];
          classId = c - 5;
        }
      }

      final confidence = objConf * maxClassProb;
      if (confidence < 0.35) continue;

      double cx = row[0];
      double cy = row[1];
      double w = row[2];
      double h = row[3];

      final looksPixels = cx > 1 || cy > 1 || w > 1 || h > 1;
      if (looksPixels) {
        cx /= inputSize;
        cy /= inputSize;
        w /= inputSize;
        h /= inputSize;
      }

      final x = (cx - w / 2).clamp(0.0, 1.0);
      final y = (cy - h / 2).clamp(0.0, 1.0);
      w = w.clamp(0.0, 1.0);
      h = h.clamp(0.0, 1.0);

      final label = (classId >= 0 && classId < labels.length)
          ? labels[classId]
          : "obj_$classId";

      results.add(BoundingBox(
        x: x,
        y: y,
        width: w,
        height: h,
        label: label,
        confidence: confidence,
      ));
    }

    return _nms(results, 0.5);
  }



  static List<BoundingBox> _parseYoloV8(List<List<double>> out) {
    final results = <BoundingBox>[];
    final clsCount = 80;        
    final totalBoxes = out[0].length; 

    for (int i = 0; i < totalBoxes; i++) {
      final cx = out[0][i];
      final cy = out[1][i];
      final w  = out[2][i];
      final h  = out[3][i];

      
      double bestScore = 0;
      int bestClass = -1;

      for (int c = 4; c < 4 + clsCount; c++) {
        final score = out[c][i];
        if (score > bestScore) {
          bestScore = score;
          bestClass = c - 4;
        }
      }

      if (bestScore < 0.30) continue;

      double x = (cx - w / 2).clamp(0.0, 1.0);
      double y = (cy - h / 2).clamp(0.0, 1.0);
      double ww = w.clamp(0.0, 1.0);
      double hh = h.clamp(0.0, 1.0);

      results.add(BoundingBox(
        x: x,
        y: y,
        width: ww,
        height: hh,
        label: labels[bestClass],
        confidence: bestScore,
      ));
    }

    return _nms(results, 0.5);
  }

  static List<BoundingBox> _nms(List<BoundingBox> boxes, double thr) {
    if (boxes.isEmpty) return [];

    boxes.sort((a, b) => b.confidence.compareTo(a.confidence));
    final selected = <BoundingBox>[];

    while (boxes.isNotEmpty) {
      final curr = boxes.removeAt(0);
      selected.add(curr);

      boxes = boxes.where((b) => _iou(curr, b) < thr).toList();
    }
    return selected;
  }

  static double _iou(BoundingBox a, BoundingBox b) {
    final x1 = max(a.x, b.x);
    final y1 = max(a.y, b.y);
    final x2 = min(a.x + a.width, b.x + b.width);
    final y2 = min(a.y + a.height, b.y + b.height);

    final w = max(0, x2 - x1);
    final h = max(0, y2 - y1);

    final inter = w * h;
    final union = a.width * a.height + b.width * b.height - inter;

    return union == 0 ? 0 : inter / union;
  }

  
  static BoundingBox _correctBox(
    BoundingBox b,
    int srcW,
    int srcH,
    int lbW,
    int lbH,
  ) {
    final scale = lbW / max(srcW, srcH);

    final newW = srcW * scale;
    final newH = srcH * scale;

    final padX = (lbW - newW) / 2;
    final padY = (lbH - newH) / 2;

    double x = b.x * lbW - padX;
    double y = b.y * lbH - padY;
    double w = b.width * lbW;
    double h = b.height * lbH;

    x = (x / newW).clamp(0.0, 1.0);
    y = (y / newH).clamp(0.0, 1.0);
    w = (w / newW).clamp(0.0, 1.0);
    h = (h / newH).clamp(0.0, 1.0);

    return BoundingBox(
      x: x,
      y: y,
      width: w,
      height: h,
      label: b.label,
      confidence: b.confidence,
    );
  }


  static Future<File?> renderAnalyzedImage(
    String imagePath,
    List<BoundingBox> boxes,
  ) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final original = img.decodeImage(bytes);
      if (original == null) return null;

      final scaled = img.copyResize(
        original,
        width: original.width > original.height ? 1280 : null,
        height: original.height >= original.width ? 1280 : null,
      );

      final canvas = img.Image.from(scaled);

      for (final b in boxes) {
        final x1 = (b.x * canvas.width).round();
        final y1 = (b.y * canvas.height).round();
        final x2 = ((b.x + b.width) * canvas.width).round();
        final y2 = ((b.y + b.height) * canvas.height).round();

        final color = _colorForImage(b.confidence);

        img.drawRect(canvas, x1, y1, x2, y2, color);

        final label = '${b.label} ${(b.confidence * 100).toStringAsFixed(1)}%';
        final textY = (y1 - 16) < 0 ? y1 + 4 : y1 - 16;

        img.drawString(
          canvas,
          img.arial_14,
          x1 + 4,
          textY,
          label,
          color: color,
        );
      }

      final pngBytes = img.encodePng(canvas);
      final dir = await getTemporaryDirectory();

      final outPath =
          '${dir.path}/yolo_result_${DateTime.now().millisecondsSinceEpoch}.png';

      final outFile = File(outPath);
      await outFile.writeAsBytes(pngBytes);

      return outFile;
    } catch (e) {
      print('[YOLO] renderAnalyzedImage error: $e');
      return null;
    }
  }

  static int _colorForImage(double c) {
    if (c >= 0.8) return img.getColor(0, 255, 120);
    if (c >= 0.6) return img.getColor(255, 210, 0);
    return img.getColor(255, 80, 0);
  }

  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
