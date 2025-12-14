import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'preview_screen.dart';

enum GalleryMode { photo, video }

class GalleryScreen extends StatefulWidget {
  final GalleryMode mode;
  final String selectedModel;        

  const GalleryScreen({
    super.key,
    required this.mode,
    required this.selectedModel,     
  });

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMedia() async {
    XFile? pickedFile;

    try {
      if (widget.mode == GalleryMode.photo) {
        pickedFile = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 100, 
        );
      } else {
        pickedFile = await _picker.pickVideo(
          source: ImageSource.gallery,
        );
      }
    } catch (e) {
      debugPrint("Помилка при виборі медіа: $e");
    }

    
    if (pickedFile == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(
          file: File(pickedFile!.path),
          isVideo: widget.mode == GalleryMode.video,
          selectedModel: widget.selectedModel,    
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pickMedia(); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          widget.mode == GalleryMode.photo
              ? 'Виберіть фото'
              : 'Виберіть відео',
        ),
        leading: BackButton(
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Text(
          widget.mode == GalleryMode.photo
              ? 'Будь ласка, виберіть фото з галереї'
              : 'Будь ласка, виберіть відео з галереї',
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
