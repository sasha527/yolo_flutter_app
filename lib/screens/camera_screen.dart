import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'preview_screen.dart';

class CameraScreen extends StatefulWidget {
  final String selectedModel;
  const CameraScreen({super.key, required this.selectedModel});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();

    final backCamera = cameras.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      backCamera,
      ResolutionPreset.max,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _cameraController!.initialize();

    // 📝 Логи
    final preview = _cameraController!.value.previewSize;
    final desc = _cameraController!.description;

    print('[CAM] Selected camera: ${desc.name}');
    print('[CAM] Preview: ${preview?.width} x ${preview?.height}');
    print('[CAM] Photo resolution = FULL sensor');

    if (mounted) setState(() {});
  }

  Future<ui.Image> _decode(Uint8List bytes) {
    final c = Completer<ui.Image>();
    ui.decodeImageFromList(bytes, c.complete);
    return c.future;
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final cam = _cameraController;
    if (cam == null || !cam.value.isInitialized) return;

    final XFile picture = await cam.takePicture();
    final file = File(picture.path);

    
    final bytes = await file.readAsBytes();
    try {
      final decoded = await _decode(bytes);
      print('[CAM] Saved photo: ${decoded.width} x ${decoded.height}, '
          '${(bytes.length / 1024).toStringAsFixed(1)} KB');
    } catch (_) {
      print('[CAM] Saved photo (decode failed)');
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(
          file: file,
          isVideo: false,
          selectedModel: widget.selectedModel, 
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cam = _cameraController;
    if (cam == null || !cam.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(cam),

         
          Positioned(
            bottom: 30,
            left: MediaQuery.of(context).size.width / 2 - 35,
            child: FloatingActionButton(
              onPressed: _takePhoto,
              child: const Icon(Icons.camera_alt),
            ),
          ),

          
          Positioned(
            top: 50,
            left: 20,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.arrow_back,
                    color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
