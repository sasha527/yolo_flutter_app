import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  final Color mainColor = const Color(0xFF7A2F3A);

  final List<Map<String, String>> sections = const [
    {
      "title": "Політика конфіденційності",
      "content":
          "Objectify не збирає та не передає ваші фото. Усі обчислення проходять локально на вашому пристрої."
    },
    {
      "title": "Збирання даних",
      "content":
          "Додаток зберігає лише дані акаунту Firebase (email). Ніякі фото чи історія аналізів не синхронізуються."
    },
    {
      "title": "Використання моделі YOLO",
      "content":
          "Модель обробляє дані виключно в памʼяті пристрою. Результати нікуди не надсилаються."
    },
    {
      "title": "Умови використання",
      "content":
          "Ви можете використовувати додаток для особистих некомерційних цілей. Заборонено розповсюдження моделі."
    },
    {
      "title": "Відмова від відповідальності",
      "content":
          "Розробники не несуть відповідальності за неправильне трактування результатів AI."
    },
  ];

  void _openModal(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          content,
          style: const TextStyle(height: 1.45, fontSize: 15),
        ),
        actions: [
          TextButton(
            child: const Text("Закрити"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: mainColor,
        title: const Text("Конфіденційність та умови",
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          // ----------- ІКОНКА ЗВЕРХУ ------------
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 16),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: mainColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: mainColor.withOpacity(0.3),
                    blurRadius: 25,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: const Icon(Icons.privacy_tip_rounded,
                  color: Colors.white, size: 40),
            ),
          ),

          // ----------- СПИСОК РОЗДІЛІВ ------------
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                final item = sections[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.black12),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    title: Text(
                      item["title"]!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: Colors.black54),
                    onTap: () => _openModal(
                      context,
                      item["title"]!,
                      item["content"]!,
                    ),
                  ),
                );
              },
            ),
          ),

          // ----------- ФУТЕР ------------
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: const [
                Text(
                  "Objectify • 2025",
                  style: TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 4),
                Text(
                  "Ми цінуємо вашу приватність",
                  style: TextStyle(
                    color: Colors.black38,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
