import 'package:flutter/material.dart';
import '../services/yolo_service.dart';

class BoundingBoxWidget extends StatelessWidget {
  final List<BoundingBox> objects;
  final Color boxColor;
  final double minConfidence;

  const BoundingBoxWidget({
    super.key,
    required this.objects,
    this.boxColor = Colors.deepPurple,
    this.minConfidence = 0.4,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: objects.where((o) => o.confidence >= minConfidence).map((o) {
            final double left = o.x * constraints.maxWidth;
            final double top = o.y * constraints.maxHeight;
            final double w = o.width * constraints.maxWidth;
            final double h = o.height * constraints.maxHeight;
            return Positioned(
              left: left,
              top: top,
              width: w,
              height: h,
              child: _BoundingBoxRect(
                label: o.label,
                confidence: o.confidence,
                rectColor: boxColor,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _BoundingBoxRect extends StatelessWidget {
  final String label;
  final double confidence;
  final Color rectColor;

  const _BoundingBoxRect({
    required this.label,
    required this.confidence,
    required this.rectColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = rectColor.withOpacity(0.83);
    return Stack(
      children: [
        // Rectangle
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 3),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        // Label box and text
        Positioned(
          left: 0,
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Text(
              "$label ${(confidence * 100).toStringAsFixed(1)}%",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                fontFamily: "Montserrat",
                shadows: [Shadow(blurRadius: 2, color: Colors.black38)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
