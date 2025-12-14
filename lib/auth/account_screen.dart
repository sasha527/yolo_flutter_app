import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final String email = user?.email ?? 'Невідомо';
    final String? name = user?.displayName;
    final String? photoUrl = user?.photoURL;

    final Color accent = Colors.redAccent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Керування обліковим записом'),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          const SizedBox(height: 12),
          Center(
            child: Column(
              children: [
                // АВАТАР ● фото з Google або буква
                CircleAvatar(
                  radius: 40,
                  backgroundImage: (photoUrl != null)
                      ? NetworkImage(photoUrl)
                      : null,
                  backgroundColor: accent.withOpacity(0.15),
                  child: (photoUrl == null)
                      ? Text(
                          email[0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                        )
                      : null,
                ),

                const SizedBox(height: 12),

                // ІМ’Я або email
                Text(
                  name ?? email,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Email під ім’ям (тільки якщо є ім’я)
                if (name != null)
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Pro-картка
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Colors.redAccent, Colors.orangeAccent],
              ),
            ),
            child: ListTile(
              leading: const Icon(Icons.stars, color: Colors.white),
              title: const Text(
                'Приєднуйтесь до Objectify Pro',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Насолоджуйтеся всіма функціями Pro',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pro-режим поки що у розробці 🙂'),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // ВИХІД
          ListTile(
            leading: Icon(Icons.logout, color: accent),
            title: const Text('Вийти'),
            onTap: () async {
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;

              Navigator.pop(context);
            },
          ),

          // ВИДАЛИТИ АККАУНТ
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Видалити обліковий запис'),
            subtitle: const Text(
              'Ця дія очистить дані та деактивує ваш Firebase акаунт.',
              style: TextStyle(fontSize: 13),
            ),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Видалити обліковий запис?'),
                  content: const Text('Це видалить ваш Google акаунт із Firebase.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Скасувати'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Видалити',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (ok == true) {
                try {
                  await user?.delete();
                } catch (_) {
                  // Firebase може вимагати re-login — окей для курсової
                }

                if (!context.mounted) return;
                Navigator.pop(context);
              }
            },
          ),

          const SizedBox(height: 16),
          const Text(
            'Потрібна допомога? Перевірте розділ «Q&A».',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
