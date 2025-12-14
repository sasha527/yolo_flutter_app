import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final Color mainColor = const Color(0xFF7A2F3A);

  final TextEditingController subjectCtrl = TextEditingController();
  final TextEditingController messageCtrl = TextEditingController();

  bool isSending = false;

  Future<void> _sendFeedback() async {
    final user = FirebaseAuth.instance.currentUser;

    // ❗ Перевірка авторизації
    if (user == null) {
      final goLogin = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Потрібен вхід"),
          content: const Text("Щоб надіслати звернення, увійдіть у акаунт."),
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

      if (goLogin == true && mounted) {
        Navigator.pop(context); 
      }

      return;
    }

    final subject = subjectCtrl.text.trim();
    final message = messageCtrl.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Заповніть усі поля")),
      );
      return;
    }

    setState(() => isSending = true);

    
    await Future.delayed(const Duration(seconds: 1));

    setState(() => isSending = false);

    if (!mounted) return;

    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ваше звернення успішно надіслано!"),
        duration: Duration(seconds: 2),
      ),
    );

  
    subjectCtrl.clear();
    messageCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        title: const Text(
          "Зворотній зв’язок",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
         
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 20, bottom: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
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
                  Icons.feedback_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
          ),

          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Тема звернення",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: subjectCtrl,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Опишіть проблему або пропозицію",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: messageCtrl,
                    maxLines: 8,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  Center(
                    child: GestureDetector(
                      onTap: isSending ? null : _sendFeedback,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 34, vertical: 14),
                        decoration: BoxDecoration(
                          color: mainColor,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: mainColor.withOpacity(0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: isSending
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                "Надіслати",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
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
}
