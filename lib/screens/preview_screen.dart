import 'package:flutter/material.dart';
import 'dart:io';
import '../services/yolo_service.dart';
import '../widgets/bounding_box_widget.dart';

class PreviewScreen extends StatefulWidget {
  final File? file;
  final bool isVideo;

  const PreviewScreen({super.key, this.file, this.isVideo = false});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  List<BoundingBox> yoloResults = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.file != null) analyze();
  }

  Future<void> analyze() async {
    setState(() {
      isLoading = true;
    });
    if (widget.isVideo) {
      yoloResults = []; // відео ще не підтримується
    }
      
    
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Preview"),
        leading: BackButton(
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          widget.file != null
              ? widget.isVideo
                  ? Center(
                      child: Text(
                        "Відео відтворення поки не реалізовано",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                    )
                  : Image.file(widget.file!)
              : Container(color: Colors.black),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else
            BoundingBoxWidget(objects: yoloResults),
          Positioned(
            bottom: 20,
            left: 20,
            child: ElevatedButton(
              child: const Text("Вийти"),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}