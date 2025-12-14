import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:ui';
import '../services/yolo_service.dart';
import '../widgets/bounding_box_widget.dart';
import 'boards_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:yolo_app/auth/auth_entry_screen.dart';

class PreviewScreen extends StatefulWidget {
  final File? file;
  final bool isVideo;

 
  final String selectedModel;

  const PreviewScreen({
    super.key,
    this.file,
    this.isVideo = false,
    required this.selectedModel,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  List<BoundingBox> yoloResults = [];
  bool isLoading = true;
  bool isRendering = false;

  @override
  void initState() {
    super.initState();
    if (widget.file != null) analyze();
  }

  Future<void> analyze() async {
    final file = widget.file;
    if (file == null) {
      setState(() => isLoading = false);
      return;
    }

    setState(() {
      isLoading = true;
      yoloResults = [];
    });

    try {
      print("🔵 PreviewScreen → loading model: ${widget.selectedModel}");

      
      await YOLOService.loadModelFor(widget.selectedModel);

      if (!widget.isVideo) {
        yoloResults = await YOLOService.analyzeImage(file);
      }
    } catch (e, st) {
      debugPrint('[YOLO] ERROR → $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Помилка під час аналізу зображення')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = widget.file;

    const deepBordo = Color(0xFF7A2F3A);
    const softRose = Color(0xFFFFAFA3);
    const darkGlass = Colors.black54;

    final detectedLabels = yoloResults.map((e) => e.label).toSet().toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: deepBordo,
        elevation: 0,
        title: Text(
          "Модель: ${widget.selectedModel.toUpperCase()}",
          style: const TextStyle(color: Colors.white),
        ),
        leading: BackButton(
          color: Colors.white,
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ),

  
      body: Stack(
        children: [
          if (file != null && !widget.isVideo)
            Positioned.fill(
              child: Image.file(file, fit: BoxFit.contain),
            )
          else if (widget.isVideo)
            const Center(
              child: Text(
                "Аналіз відео поки не реалізовано",
                style: TextStyle(fontSize: 20, color: Colors.white70),
              ),
            ),

          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: softRose),
            ),

          if (!isLoading && yoloResults.isNotEmpty && !widget.isVideo)
            Positioned.fill(
              child: BoundingBoxWidget(
                objects: yoloResults,
                imagePath: file!.path,
              ),
            ),

          if (!isLoading)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: darkGlass,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: softRose.withOpacity(0.6)),
                ),
                child: Text(
                  'Знайдено: ${yoloResults.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

          if (!isLoading && detectedLabels.isNotEmpty)
            Positioned(
              bottom: 90,
              left: 20,
              right: 20,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: softRose.withOpacity(0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Виявлено об’єкти:",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: detectedLabels.map((l) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: softRose.withOpacity(0.20),
                                border: Border.all(
                                  color: softRose.withOpacity(0.65),
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          if (isRendering)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: softRose),
              ),
            ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              children: [
                _BlurButton(
                  label: "Вийти",
                  color: Colors.white70,
                  onTap: () => Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  ),
                ),

                const Spacer(),

                if (!isLoading)
                  _BlurButton(
                    label: "У колекцію",
                    color: softRose,
                    onTap: () async {
                      if (file == null) return;

                      final user = FirebaseAuth.instance.currentUser;

                      if (user == null) {
                        final goLogin = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text("Потрібен вхід"),
                            content: const Text(
                                "Щоб зберегти результат — увійдіть у свій акаунт."),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Скасувати"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text("Увійти"),
                              ),
                            ],
                          ),
                        );

                        if (goLogin == true) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AuthEntryScreen()),
                          );
                        }

                        return;
                      }

                      setState(() => isRendering = true);

                      final rendered = await YOLOService.renderAnalyzedImage(
                        file.path,
                        yoloResults,
                      );

                      if (!mounted) return;
                      setState(() => isRendering = false);

                      if (rendered == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Помилка при створенні PNG')),
                        );
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BoardsScreen(
                            imageToAdd: rendered,
                            labels: detectedLabels,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BlurButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withOpacity(0.7)),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
