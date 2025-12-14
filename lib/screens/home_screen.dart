import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:yolo_app/screens/settings_screen.dart';
import 'package:yolo_app/screens/gallery_screen.dart';
import 'package:yolo_app/screens/camera_screen.dart';
import 'package:yolo_app/screens/boards_screen.dart';
import 'package:yolo_app/auth/auth_entry_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  
  final List<List<String>> _hints = [
    ["Щоб розпочати — оберіть дію.", "Можна використати камеру або завантажити файл."],
    ["Натисніть на іконку, щоб вибрати режим.", "Інтернет не потрібен для розпізнавання!"],
  ];
  int _hintIdx = 0;

  
  late AnimationController _appearCtrl;
  late Animation<double> _fadeMain;
  late Animation<Offset> _slideButtons;

  
  String _selectedModel = "yolov5";   

  @override
  void initState() {
    super.initState();
    _loadSelectedModel();

    _appearCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeMain = CurvedAnimation(parent: _appearCtrl, curve: Curves.easeOut);

    _slideButtons = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _appearCtrl, curve: Curves.easeOutBack),
    );

    _appearCtrl.forward();

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 10));
      if (!mounted) return false;
      setState(() => _hintIdx = (_hintIdx + 1) % _hints.length);
      return true;
    });
  }

  Future<void> _loadSelectedModel() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedModel = prefs.getString("selected_model") ?? "yolov5";
    });
  }

  Future<void> _saveSelectedModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("selected_model", model);
    setState(() => _selectedModel = model);
  }

  @override
  void dispose() {
    _appearCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _fadeMain,
        child: Stack(
          fit: StackFit.expand,
          children: [
            
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF5A1F30),
                    Color(0xFF7A2F3A),
                    Color(0xFF2D3A7A),
                    Color(0xFF1E2A5A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 0.7, sigmaY: 0.7),
                child: Container(color: Colors.black.withOpacity(0.03)),
              ),
            ),

            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const SizedBox(height: 18),

                          
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Row(
                              children: [
                                const Text(
                                  "Objectify",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 26,
                                    color: Colors.white,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.settings_rounded,
                                      color: Colors.white, size: 27),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const SettingsScreen(),
                                      ),
                                    );
                                  },
                                  splashRadius: 22,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 60),

                          
                          Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 550),
                              child: _ShortHintBlock(
                                key: ValueKey(_hintIdx),
                                mainHint: _hints[_hintIdx][0],
                                subHint: _hints[_hintIdx][1],
                              ),
                            ),
                          ),

                          const SizedBox(height: 170),

                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              "Оберіть дію",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          Center(
                            child: SlideTransition(
                              position: _slideButtons,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                 
                                  Shimmer.fromColors(
                                    baseColor: Colors.white.withOpacity(0.25),
                                    highlightColor: Colors.white.withOpacity(0.45),
                                    period: const Duration(seconds: 3),
                                    child: Container(
                                      width: 380,
                                      height: 180,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(38),
                                      ),
                                    ),
                                  ),

                                  
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 28, horizontal: 42),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        
                                        _SmallBrownActionButton(
                                          size: 120,
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFE06666),
                                              Color(0xFF9E2A2B),
                                            ],
                                          ),
                                          icon: Icons.photo_camera_rounded,
                                          label: "Камера",
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => CameraScreen(
                                                  selectedModel: _selectedModel,
                                                ),
                                              ),
                                            );
                                          },
                                        ),

                                        const SizedBox(width: 45),

                                       
                                        _SmallBrownActionButton(
                                          size: 120,
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF9FD1FF),
                                              Color(0xFF5A7FFF),
                                            ],
                                          ),
                                          icon: Icons.photo_library_rounded,
                                          label: "Фото",
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => GalleryScreen(
                                                  mode: GalleryMode.photo,
                                                  selectedModel: _selectedModel,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 45),

                          
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              "Мої колекції",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                final user = FirebaseAuth.instance.currentUser;

                                if (user == null) {
                                  final goLogin = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Потрібен вхід"),
                                      content: const Text(
                                          "Щоб переглядати та створювати колекції — увійдіть у свій акаунт."),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text("Скасувати"),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text("Увійти"),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (goLogin == true) {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const AuthEntryScreen()),
                                    );
                                  }

                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const BoardsScreen()),
                                );
                              },
                              child: Container(
                                width: 380,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 22, horizontal: 26),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFFB84A4A),
                                            Color(0xFFE6734A),
                                          ],
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.folder_copy_rounded,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(width: 22),
                                    const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Колекції аналізів",
                                          style: TextStyle(
                                            fontSize: 17,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Перегляд фото та детекцій",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFFCFCFCF),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 35),

                         
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              "YOLO моделі",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 12,
                              children: [
                                _ModelTile(
                                  modelId: "yolov5",
                                  label: "YOLOv5",
                                  selectedModel: _selectedModel,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFF8A75), Color(0xFFFF4A31)],
                                  ),
                                  onTap: () => _saveSelectedModel("yolov5"),
                                ),
                                _ModelTile(
                                  modelId: "yolov8",
                                  label: "YOLOv8",
                                  selectedModel: _selectedModel,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF9FD1FF), Color(0xFF5A7FFF)],
                                  ),
                                  onTap: () => _saveSelectedModel("yolov8"),
                                ),
                                _ModelTile(
                                  modelId: "backup",
                                  label: "Запасна YOLOv5",
                                  selectedModel: _selectedModel,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFD9C7FF), Color(0xFF9A7CFF)],
                                  ),
                                  onTap: () => _saveSelectedModel("backup"),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 55),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class _ShortHintBlock extends StatelessWidget {
  final String mainHint;
  final String subHint;

  const _ShortHintBlock({
    super.key,
    required this.mainHint,
    required this.subHint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          mainHint,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, color: Colors.white),
        ),
        const SizedBox(height: 5),
        Text(
          subHint,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15.3, color: Color(0xFFD6D6D6)),
        ),
      ],
    );
  }
}

class _SmallBrownActionButton extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;

  const _SmallBrownActionButton({
    required this.gradient,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.last.withOpacity(0.28),
                  blurRadius: 20,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                size: size * 0.45,
                color: const Color(0xFFE7E2DD),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15.5,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModelTile extends StatelessWidget {
  final String modelId;
  final String label;
  final Gradient gradient;
  final String selectedModel;
  final VoidCallback onTap;

  const _ModelTile({
    required this.modelId,
    required this.label,
    required this.gradient,
    required this.selectedModel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = selectedModel == modelId;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        width: 120,
        height: 130,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: gradient.colors.last.withOpacity(0.28),
              blurRadius: isSelected ? 24 : 14,
              offset: const Offset(0, 6),
            ),
          ],
          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
        ),
        child: Stack(
          children: [
            Opacity(
              opacity: 0.25,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'lib/screens/images/square_background/firework.png',
                  fit: BoxFit.cover,
                  width: 120,
                  height: 130,
                ),
              ),
            ),

            Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Montserrat',
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            if (isSelected)
              Positioned(
                top: 8,
                right: 8,
                child: AnimatedScale(
                  scale: 1,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
