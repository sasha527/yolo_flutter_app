import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthEntryScreen extends StatelessWidget {
  const AuthEntryScreen({super.key});

  Future<void> _signInWithGoogle(BuildContext context) async {
  final Color accent = Colors.redAccent;

  try {
    final google = GoogleSignIn();

    
    final isSignedIn = await google.isSignedIn();
    if (isSignedIn) {
      await google.signOut();     // вихід
    }

   
    try {
      await google.disconnect();
    } catch (_) {
      
    }

    
    final googleUser = await google.signIn();
    if (googleUser == null) return;

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    await FirebaseAuth.instance.signInWithCredential(credential);

    if (!context.mounted) return;
    Navigator.pop(context);

  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Помилка входу через Google: $e'),
        backgroundColor: accent,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final Color accent = Colors.redAccent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Увійдіть'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Icon(Icons.auto_awesome, size: 72, color: accent),
            const SizedBox(height: 16),
            const Text(
              'Увійдіть і почніть',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Доступ до збережених колекцій\n'
              '• Синхронізація між пристроями\n'
              '• Безпечний персоналізований досвід',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 28),

            SizedBox(
              height: 48,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _signInWithGoogle(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                icon: const Icon(Icons.g_mobiledata, size: 26),
                label: const Text(
                  'Увійти через Google',
                  style: TextStyle(fontSize: 15),
                ),
              ),
            ),

            const SizedBox(height: 22),
            Text(
              'Продовжуючи, ви приймаєте Умови використання та Політику конфіденційності.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
