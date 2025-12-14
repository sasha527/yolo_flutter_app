import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/qa_screen.dart';
import '../auth/auth_entry_screen.dart';
import '../auth/account_screen.dart';
import 'feedback_screen.dart';
import 'privacy_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;

    FirebaseAuth.instance.authStateChanges().listen((u) {
      setState(() => user = u);
    });
  }

  void _showProDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Objectify Pro"),
        content: const Text("Pro-режим поки що в розробці."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }
    Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Не вдалося відкрити посилання")),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    const iconColor = Color(0xFF7A2F3A);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: iconColor,
        title: const Text(
          'Налаштування',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        children: [
          const _SectionHeader(title: 'Загальні'),

          // --------------------------
          // ОБЛІКОВИЙ ЗАПИС
          // --------------------------
          if (user == null)
            _SettingsTile(
              icon: Icons.person_outline,
              iconColor: iconColor,
              title: 'Обліковий запис',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthEntryScreen()),
                );
              },
            )
          else
            _SettingsTile(
              icon: Icons.person,
              iconColor: iconColor,
              title: user!.email ?? "Мій профіль",
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountScreen()),
                );
              },
            ),

          // --------------------------
          // Objectify Pro
          // --------------------------
         _SettingsTile(
            icon: Icons.star_rate_rounded,
            iconColor: iconColor,
            title: 'Objectify Pro',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pro-режим поки що у розробці'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),

          
                  _SettingsTile(
            icon: Icons.question_answer,
            iconColor: iconColor,
            title: 'Q&A',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QAScreen()),
              );
            },
          ),
          _SettingsTile(
            icon: Icons.feedback,
            iconColor: iconColor,
            title: 'Зворотній зв’язок',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeedbackScreen()),
              );
            },
          ),

          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 24),

          const _SectionHeader(title: 'Слідкуйте за нами'),
          const SizedBox(height: 12),

          _SocialMediaTile(
            iconData: Icons.ondemand_video,
            iconColor: iconColor,
            label: 'YouTube',
            onTap: () => _openLink("https://youtube.com/@objectifydev"),
          ),
          _SocialMediaTile(
            iconData: Icons.music_note,
            iconColor: iconColor,
            label: 'TikTok',
            onTap: () => _openLink("https://www.tiktok.com/@objectify"),
          ),
          _SocialMediaTile(
            iconData: Icons.camera_alt,
            iconColor: iconColor,
            label: 'Instagram',
            onTap: () => _openLink("https://instagram.com/objectify.dev"),
          ),
          _SocialMediaTile(
            iconData: Icons.share,
            iconColor: iconColor,
            label: 'Запросити друзів',
            onTap: () {
              Share.share(
                "Спробуй Objectify! Мобільний аналіз фото з YOLO. Завантажуй тут: https://objectify.app",
                subject: "Objectify — спробуй!",
              );
            },
          ),

          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 24),

          const _SectionHeader(title: 'Інше'),
         _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: iconColor,
            title: 'Конфіденційність і умови',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyScreen()),
              );
            },
          ),

          const ListTile(
            title: Text(
              'Версія додатку',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
            trailing: Text(
              'Objectify 1.0.0',
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------
// Допоміжні віджети
// ---------------------

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 12, left: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 6),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialMediaTile extends StatelessWidget {
  final IconData iconData;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _SocialMediaTile({
    required this.iconData,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 6),
        child: Row(
          children: [
            Icon(iconData, color: iconColor, size: 22),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
