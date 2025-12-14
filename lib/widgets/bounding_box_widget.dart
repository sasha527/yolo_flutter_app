import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../services/yolo_service.dart';

class BoundingBoxWidget extends StatefulWidget {
  final List<BoundingBox> objects;
  final double minConfidence;
  final String imagePath;

  const BoundingBoxWidget({
    super.key,
    required this.objects,
    required this.imagePath,
    this.minConfidence = 0.4,
  });

  @override
  State<BoundingBoxWidget> createState() => _BoundingBoxWidgetState();
}

class _BoundingBoxWidgetState extends State<BoundingBoxWidget> {
  int imgW = 0;
  int imgH = 0;

  @override
  void initState() {
    super.initState();
    _loadSize();
  }

  Future<void> _loadSize() async {
    final bytes = await File(widget.imagePath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded != null) {
      setState(() {
        imgW = decoded.width;
        imgH = decoded.height;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (imgW == 0 || imgH == 0) {
      return const SizedBox();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double boxW = constraints.maxWidth;
        final double boxH = constraints.maxHeight;

        final double imgRatio = imgW / imgH;
        final double boxRatio = boxW / boxH;

        double renderW;
        double renderH;
        double offsetX = 0;
        double offsetY = 0;

        // Враховуємо BoxFit.contain
        if (imgRatio > boxRatio) {
          renderW = boxW;
          renderH = renderW / imgRatio;
          offsetY = (boxH - renderH) / 2;
        } else {
          renderH = boxH;
          renderW = renderH * imgRatio;
          offsetX = (boxW - renderW) / 2;
        }

        return Stack(
          children: widget.objects
              .where((o) => o.confidence >= widget.minConfidence)
              .map((o) {
            final double left = offsetX + o.x * renderW;
            final double top = offsetY + o.y * renderH;
            final double w = o.width * renderW;
            final double h = o.height * renderH;

            return Positioned(
              left: left,
              top: top,
              width: w,
              height: h,
              child: _BoundingBoxRect(
                label: o.label,
                confidence: o.confidence,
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

  const _BoundingBoxRect({
    required this.label,
    required this.confidence,
  });

  Color _getColorByConfidence(double c) {
    if (c >= 0.80) return Colors.greenAccent.shade400;
    if (c >= 0.60) return Colors.amberAccent.shade700;
    return Colors.deepOrangeAccent.shade200;
  }

  @override
  Widget build(BuildContext context) {
    final Color color = _getColorByConfidence(confidence);
    final String text = "$label ${(confidence * 100).toStringAsFixed(1)}%";

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool placeAbove = constraints.maxHeight > 60;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // --- РАМКА ---
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: color.withOpacity(0.85), width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // --- ЛЕЙБЛ ---
            Positioned(
              left: 0,
              top: placeAbove ? -28 : null,
              bottom: placeAbove ? null : -28,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.45), // прозорість зберіг
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    shadows: const [
                      Shadow(
                        blurRadius: 1,
                        offset: Offset(0, 0),
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
