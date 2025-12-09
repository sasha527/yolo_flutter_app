import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
  
import 'preview_screen.dart';

enum GalleryMode { photo, video }

class GalleryScreen extends StatefulWidget {
  final GalleryMode mode;

  const GalleryScreen({super.key, required this.mode});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMedia() async {
    XFile? pickedFile;

    try {
      if (widget.mode == GalleryMode.photo) {
        pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      } else {
        pickedFile = await _picker.pickVideo(source: ImageSource.gallery);
      }
    } catch (e) {
      debugPrint('Помилка при виборі медіа: $e');
    }

    if (pickedFile != null) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PreviewScreen(
            //file: File(pickedFile.path),
            isVideo: widget.mode == GalleryMode.video,
          ),
        ),
      );
    } else {
      Navigator.pop(context); // якщо вибір скасовано повертаємось
    }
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
      appBar: AppBar(
        title: widget.mode == GalleryMode.photo
            ? const Text('Виберіть фото')
            : const Text('Виберіть відео'),
        leading: BackButton(
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: widget.mode == GalleryMode.photo
            ? const Text('Будь ласка, виберіть фото з галереї')
            : const Text('Будь ласка, виберіть відео з галереї'),
      ),
    );
  }
}