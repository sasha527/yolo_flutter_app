import 'package:flutter/material.dart';

class QAScreen extends StatelessWidget {
  const QAScreen({super.key});

  final Color mainColor = const Color(0xFF7A2F3A);

  final List<Map<String, String>> qaItems = const [
    {
      "q": "Як працює Objectify?",
      "a": "Objectify використовує локальну модель YOLO, яка аналізує фото повністю офлайн."
    },
    {
      "q": "Чи зберігаються мої фото на сервері?",
      "a": "Ні. Фото не передаються на сервер і не зберігаються."
    },
    {
      "q": "Чи потрібен інтернет для роботи?",
      "a": "Інтернет потрібен лише для входу в акаунт. Аналіз офлайн."
    },
    {
      "q": "Що таке колекції?",
      "a": "Це місце, де ви зберігаєте результати аналізів."
    },
    {
      "q": "Переваги акаунту?",
      "a": "Доступ до колекцій та синхронізації."
    },
    {
      "q": "Які моделі є?",
      "a": "Nano, Small, Medium, Large."
    },
    {
      "q": "Аналіз відео?",
      "a": "Функція у розробці."
    },
    {
      "q": "Objectify Pro?",
      "a": "Преміум функції запускаються поступово."
    },
    {
      "q": "Поділитись результатом?",
      "a": "У Preview-екрані є функція експорту."
    },
    {
      "q": "Додати свої моделі?",
      "a": "Заплановано в оновленнях."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        title: const Text(
          "Q&A",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          // ------------------------------------------------------
          //  ЛАМПОЧКА
          // ------------------------------------------------------
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 12),
            child: Center(
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: mainColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: mainColor.withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
            ),
          ),

          // ------------------------------------------------------
          //  СКРОЛЮВАНИЙ СПИСОК Q&A
          // ------------------------------------------------------
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: qaItems.length,
              itemBuilder: (context, index) {
                final item = qaItems[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                    
                      Container(
                        width: 5,
                        height: 60,
                        decoration: BoxDecoration(
                          color: mainColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                          ),
                        ),
                      ),

                      Expanded(
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                            collapsedIconColor: mainColor,
                            iconColor: mainColor,
                            childrenPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            title: Text(
                              item["q"]!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.5,
                              ),
                            ),
                            children: [
                              Text(
                                item["a"]!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  height: 1.45,
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // ------------------------------------------------------
          //  ФУТЕР
          // ------------------------------------------------------
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Column(
              children: [
                Text(
                  "Objectify • 2025",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "Знай — аналізуй — зберігай",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withOpacity(0.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
