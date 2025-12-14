import 'dart:io';
import 'package:flutter/material.dart';
import '../screens/collections_service.dart';
import 'dart:ui';
class BoardViewScreen extends StatefulWidget {
  final int boardIndex;

  const BoardViewScreen({super.key, required this.boardIndex});

  @override
  State<BoardViewScreen> createState() => _BoardViewScreenState();
}

class _BoardViewScreenState extends State<BoardViewScreen> {
  @override
  Widget build(BuildContext context) {
    final board = CollectionsService.boards[widget.boardIndex];

    const softRose = Color(0xFFFFAFA3);
    const darkGlass = Colors.black54;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0A0A),

      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF4C1F2F),
        title: Text(
          board.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.white),
            onPressed: () => _confirmDeleteCollection(),
          )
        ],
      ),

      body: board.imagePaths.isEmpty
          ? const Center(
              child: Text(
                "Тут поки немає фото",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(14),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.82,
              ),
              itemCount: board.imagePaths.length,
              itemBuilder: (_, i) {
                final path = board.imagePaths[i];
                final labels = board.labels.length > i
                ? List<String>.from(board.labels[i] ?? [])
                : <String>[];

                return GestureDetector(
                  onLongPress: () => _confirmDeletePhoto(i),
                  onTap: () => _openFullscreen(context, path, labels),

                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: softRose.withOpacity(0.35),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          // ------------------ IMAGE ------------------
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(
                                File(path),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                          ),

                         
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // ---------------- DELETE PHOTO ----------------
  void _confirmDeletePhoto(int photoIndex) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Видалити фото?"),
        content: const Text("Фото буде видалено з цієї колекції назавжди."),
        actions: [
          TextButton(
            child: const Text("Скасувати"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Видалити"),
            onPressed: () async {
              final board = CollectionsService.boards[widget.boardIndex];

              board.imagePaths.removeAt(photoIndex);
              board.labels.removeAt(photoIndex);
              await CollectionsService.save();

              setState(() {});
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // ---------------- DELETE COLLECTION ----------------
  void _confirmDeleteCollection() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Видалити колекцію?"),
        content: const Text(
            "Усі фото в цій колекції залишаться на вашому пристрої, але сама колекція буде видалена."),
        actions: [
          TextButton(
            child: const Text("Скасувати"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Видалити"),
            onPressed: () async {
              CollectionsService.boards.removeAt(widget.boardIndex);
              await CollectionsService.save();

              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // ---------------- FULLSCREEN ----------------
    void _openFullscreen(BuildContext context, String path, List<String> labels) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullImageScreen(
            imagePath: path,
            labels: labels,
          ),
        ),
      );
    }
}

// ------------------------------------------------------------
//                FULLSCREEN IMAGE
// ------------------------------------------------------------
class FullImageScreen extends StatelessWidget {
  final String imagePath;
  final List<String> labels;

  const FullImageScreen({
    super.key,
    required this.imagePath,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    const softRose = Color(0xFFFFAFA3);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Center(
            child: Image.file(
              File(imagePath),
              fit: BoxFit.contain,
              width: double.infinity,
            ),
          ),

          // ---------- LABELS  ----------
          if (labels.isNotEmpty)
            Positioned(
              bottom: 26,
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
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: labels.map((l) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: softRose.withOpacity(0.20),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: softRose.withOpacity(0.65),
                            ),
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
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

