import '../services/yolo_service.dart';

class YoloResult extends BoundingBox {
  YoloResult({
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    required super.label,
    required super.confidence,
  });
}
