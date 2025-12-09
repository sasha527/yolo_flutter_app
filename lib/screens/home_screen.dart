import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:yolo_app/screens/settings_screen.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yolo_app/screens/gallery_screen.dart';
import 'package:yolo_app/screens/camera_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final List<List<String>> _hints = [
    [
      "Щоб розпочати — оберіть дію.",
      "Можна використати камеру або завантажити файл."
    ],
    [
      "Натисніть на іконку, щоб вибрати режим.",
      "Інтернет не потрібен для розпізнавання!"
    ],
  ];

  int _hintIdx = 0;

  // --- Animations ---
  late AnimationController _appearCtrl;
  late Animation<double> _fadeMain;
  late Animation<Offset> _slideButtons;

  @override
  void initState() {
    super.initState();

    _appearCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeMain = CurvedAnimation(
      parent: _appearCtrl,
      curve: Curves.easeOut,
    );

    _slideButtons = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _appearCtrl,
        curve: Curves.easeOutBack,
      ),
    );

    _appearCtrl.forward();

    // cycling hints
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 10));
      if (!mounted) return false;
      setState(() => _hintIdx = (_hintIdx + 1) % _hints.length);
      return true;
    });
  }

  @override
  void dispose() {
    _appearCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF5E4637);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _fadeMain,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFC4A3), // теплий кораловий
                    Color(0xFFFF9D7F), // насичений персиковий
                    Color(0xFFFFE07A), // світлий жовто-оранжевий
                    Color(0xFFFFC47B), // м’який золотистий
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // light texture
            IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 0.7, sigmaY: 0.7),
                child: Container(color: Colors.black.withOpacity(0.015)),
              ),
            ),

            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 18),

                          // TOP BAR
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Row(
                              children: [
                                const Text(
                                  "Objectify",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 26,
                                    color: Color(0xff33415C),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(
                                      Icons.record_voice_over_rounded,
                                      color: brown,
                                      size: 28),
                                  onPressed: () {},
                                  splashRadius: 22,
                                ),
                            IconButton(
                              icon: const Icon(Icons.settings_rounded, color: Color(0xFF5E4637), size: 27),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                                );
                              },
                              splashRadius: 22,
                            ),
                              ],
                            ),
                          ),

                          // HINTS
                          const SizedBox(height: 60),
                          Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 550),
                              child: _ShortHintBlock(
                                key: ValueKey(_hintIdx),
                                mainHint: _hints[_hintIdx][0],
                                subHint: _hints[_hintIdx][1],
                              ),
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.07),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                            ),
                          ),

                          // "Оберіть дію"
                          const SizedBox(height: 170),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              "Оберіть дію",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: brown,
                              ),
                            ),
                          ),

                          // MAIN BUTTONS
                          const SizedBox(height: 26),
                          Center(
                            child: SlideTransition(
                              position: _slideButtons,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Шар зі shimmer ефектом (під кнопками)
                                  Shimmer.fromColors(
                                    baseColor: Colors.white.withOpacity(0.85),
                                    highlightColor: Colors.white.withOpacity(0.5),
                                    period: const Duration(seconds: 3),
                                    child: Container(
                                      width: 360, // підлаштуй відповідно до контейнера
                                      height: 160, // приблизна висота контейнера
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.96),
                                        borderRadius: BorderRadius.circular(38),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.06),
                                            blurRadius: 22,
                                            offset: const Offset(0, 9),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Основний контейнер з кнопками (без фону)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 28,
                                    horizontal: 42,
                                  ),
                                  color: Colors.transparent,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // 📸 КАМЕРА
                                      _SmallBrownActionButton(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFFFA493), Color(0xFFFF6C7A)],
                                        ),
                                        icon: Icons.photo_camera_rounded,
                                        label: "Камера",
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const CameraScreen(),
                                            ),
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 30),

                                      // 🖼️ ФОТО
                                      _SmallBrownActionButton(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFB2EBF2), Color(0xFF60A6F9)],
                                        ),
                                        icon: Icons.photo_library_rounded,
                                        label: "Фото",
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const GalleryScreen(mode: GalleryMode.photo),
                                            ),
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 30),

                                      // 🎥 ВІДЕО
                                      _SmallBrownActionButton(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFD3A6FF), Color(0xFF7777FF)],
                                        ),
                                        icon: Icons.videocam_rounded,
                                        label: "Відео",
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const GalleryScreen(mode: GalleryMode.video),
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

                          // --- YOLO MODELS TITLE ---
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              "YOLO моделі",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: brown,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // --- YOLO GRID (Wrap like InShot) ---
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 12,
                              alignment: WrapAlignment.start,
                              children: [
                                _ModelTile(
                                  label: "Nano",
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFF8A75), Color(0xFFFF4A31)], // відтінки більш насичені
                                  ),
                                ),
                                _ModelTile(
                                  label: "Small",
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFB5E8FF), Color(0xFF7AB8FF)],
                                  ),
                                ),
                                _ModelTile(
                                  label: "Medium",
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFD9C7FF), Color(0xFF9A7CFF)],
                                  ),
                                ),
                                _ModelTile(
                                  label: "Large",
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFDF8E), Color(0xFFFFB94D)],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 45),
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

// ---------------- SMALL COMPONENTS ----------------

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
    const brown = Color(0xFF5E4637);

    return Column(
      children: [
        Text(
          mainHint,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            color: brown,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subHint,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15.3,
            color: brown,
          ),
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

  const _SmallBrownActionButton({
    required this.gradient,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF5E4637);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.last.withOpacity(0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                size: 36,
                color: const Color.fromARGB(255, 231, 226, 221),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15.5,
              color: brown,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}



class _ModelTile extends StatelessWidget {
  final String label;
  final Gradient gradient;

  const _ModelTile({
    required this.label,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF5E4637);

    return Stack(
      children: [
        Container(
          width: 120,
          height: 130,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: gradient,
            boxShadow: [
              BoxShadow(
                color: gradient.colors.last.withOpacity(0.22),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
        ),
        Opacity(
          opacity: 0.35,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Image.asset(
              'lib/screens/images/square_background/firework.png',
              fit: BoxFit.cover,
              width: 120,
              height: 130,
            ),
          ),
        ),
        SizedBox(
          width: 120,
          height: 130,
          child: Center(
            child: Text(
              'YOLO $label',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'Montserrat',
                color: brown,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ),
        ),
      ],
    );
  }
}