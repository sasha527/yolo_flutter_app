import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _openUrl(String url) {
    // TODO: implement URL launch
    print('Open URL: $url');
  }

  @override
  Widget build(BuildContext context) {
    const deepRed = Color(0xFF8B0000);
    const iconColor = Color.fromARGB(255, 224, 73, 73);
    const textColor = Colors.black87;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 224, 73, 73),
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
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        children: [
          const _SectionHeader(title: 'Загальні'),
          _SettingsTile(
            icon: Icons.language,
            iconColor: iconColor,
            title: 'Мова',
            onTap: () {
              // TODO
              print('Натиснуто на Мова');
            },
          ),
          _SettingsTile(
            icon: Icons.question_answer,
            iconColor: iconColor,
            title: 'Q&A',
            onTap: () {
              // TODO
              print('Натиснуто на Q&A');
            },
          ),
          _SettingsTile(
            icon: Icons.feedback,
            iconColor: iconColor,
            title: 'Зворотній зв’язок',
            onTap: () {
              // TODO
              print('Натиснуто на Зворотній зв’язок');
            },
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Слідкуйте за нами'),
          const SizedBox(height: 12),
          _SocialMediaTile(
            iconData: Icons.ondemand_video,
            iconColor: iconColor,
            label: 'YouTube',
            onTap: () {
              // TODO
              print('Відкрити YouTube');
            },
          ),
          _SocialMediaTile(
            iconData: Icons.music_note,
            iconColor: iconColor,
            label: 'TikTok',
            onTap: () {
              // TODO
              print('Відкрити TikTok');
            },
          ),
          _SocialMediaTile(
            iconData: Icons.camera_alt,
            iconColor: iconColor,
            label: 'Instagram',
            onTap: () {
              // TODO
              print('Відкрити Instagram');
            },
          ),
          _SocialMediaTile(
            iconData: Icons.share,
            iconColor: iconColor,
            label: 'Запросити друзів',
            onTap: () {
              // TODO
              print('Запросити друзів');
            },
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Інше'),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: iconColor,
            title: 'Конфіденційність і умови',
            onTap: () {
              // TODO
              print('Натиснуто на Конфіденційність і умови');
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
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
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
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}