import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:ui';
import '../screens/collections_service.dart';
import '../screens/board_view_screen.dart';

class BoardsScreen extends StatefulWidget {
  final File? imageToAdd;
  final List<String>? labels;  

  const BoardsScreen({
    super.key,
    this.imageToAdd,
    this.labels,               
  });

  @override
  State<BoardsScreen> createState() => _BoardsScreenState();
}

class _BoardsScreenState extends State<BoardsScreen> {
  double removeOpacity = 1.0;
  bool addMode = false; 

  @override
  void initState() {
    super.initState();

    CollectionsService.load().then((_) {
      setState(() {
        addMode = widget.imageToAdd != null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF5E4637);
    final boards = CollectionsService.boards;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: brown,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _createNewBoardDialog,
      ),

      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF4C1F2F),
                  Color(0xFF7A2F3F),
                  Color(0xFFE6C7A6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: brown,
                              size: 30,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            "Мої колекції",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: brown,
                            ),
                          ),
                        ],
                      ),

                      if (addMode)
                        IconButton(
                          icon: const Icon(Icons.check, color: brown, size: 30),
                          onPressed: () {
                            setState(() {
                              addMode = false;
                            });
                          },
                        ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  if (addMode)
                    const Text(
                      "Оберіть колекцію для додавання:",
                      style: TextStyle(
                        color: Color(0xFF7A665A),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.78,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: boards.length,
                      itemBuilder: (context, i) {
                        final board = boards[i];

                        return GestureDetector(
                          onTap: () => _handleBoardTap(i),
                          onLongPress: () => _openBoardActions(context, i),

                          child: AnimatedOpacity(
                            opacity: removeOpacity,
                            duration: const Duration(milliseconds: 260),
                            child: AnimatedScale(
                              scale: removeOpacity == 1 ? 1 : 0.85,
                              duration: const Duration(milliseconds: 260),
                              child: _BoardTile(
                                name: board.name,
                                count: board.imagePaths.length,
                                images: board.imagePaths,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------- TAP -------------------------
  void _handleBoardTap(int index) async {
    final image = widget.imageToAdd;

    if (addMode && image != null) {
      await CollectionsService.addImageToBoard(
        index,
        image,
        widget.labels ?? [],   
      );


      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Фото додано у '${CollectionsService.boards[index].name}'"),
          duration: const Duration(seconds: 2),
        ),
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BoardViewScreen(boardIndex: index),
      ),
    ).then((_) => setState(() {}));
  }

  // ------------------------ ACTIONS MENU ------------------------
  void _openBoardActions(BuildContext context, int index) {
    final board = CollectionsService.boards[index];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                board.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Divider(),

              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text("Перейменувати"),
                onTap: () {
                  Navigator.pop(context);
                  _renameBoardDialog(index);
                },
              ),

              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Видалити"),
                onTap: () {
                  Navigator.pop(context);
                  _deleteBoardAnimated(index);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------------ RENAME ------------------------
  void _renameBoardDialog(int index) {
    final controller = TextEditingController(
      text: CollectionsService.boards[index].name,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Перейменувати колекцію"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Нова назва"),
        ),
        actions: [
          TextButton(
            child: const Text("Скасувати"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Зберегти"),
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              CollectionsService.boards[index].name = name;
              await CollectionsService.save();
              setState(() {});
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // ------------------------ DELETE ANIM ------------------------
  void _deleteBoardAnimated(int index) async {
    setState(() => removeOpacity = 0.0);

    await Future.delayed(const Duration(milliseconds: 260));

    CollectionsService.boards.removeAt(index);
    await CollectionsService.save();

    setState(() => removeOpacity = 1.0);
  }

  // ------------------------ CREATE NEW ------------------------
  void _createNewBoardDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Нова колекція"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Назва колекції"),
        ),
        actions: [
          TextButton(
            child: const Text("Скасувати"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Створити"),
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              await CollectionsService.createBoard(name);
              setState(() {});
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

// ------------------------ UI TILE ------------------------
class _BoardTile extends StatelessWidget {
  final String name;
  final int count;
  final List<String> images;

  const _BoardTile({
    required this.name,
    required this.count,
    required this.images,
  });

  @override
  Widget build(BuildContext context) {
    final hasImages = images.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 150,
            width: double.infinity,
            child: hasImages
                ? GridView.count(
                    crossAxisCount: 2,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    children: images.take(4).map((path) {
                      return Image.file(
                        File(path),
                        fit: BoxFit.cover,
                      );
                    }).toList(),
                  )
                : Container(color: Colors.grey.shade400),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),

        Text(
          "$count фото",
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }
}
