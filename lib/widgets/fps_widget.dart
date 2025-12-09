import 'package:flutter/material.dart';

class FPSWidget extends StatelessWidget {
  final double fps;

  const FPSWidget({super.key, required this.fps});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 10,
      top: 10,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          "FPS: ${fps.toStringAsFixed(1)}",
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
