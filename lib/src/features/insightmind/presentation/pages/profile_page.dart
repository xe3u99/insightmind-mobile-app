// lib/src/features/insightmind/presentation/pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../../providers/questionnaire_provider.dart';
import 'history_page.dart';
import 'login_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  void _logoutAndReset(BuildContext context, WidgetRef ref) {
    ref.read(userProvider.notifier).state = null;
    ref.read(questionnaireProvider.notifier).resetAnswers(); // PAKAI YANG ASLI

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    if (user == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logoutAndReset(context, ref),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo.shade100,
              child: Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.indigo)),
            ),
            const SizedBox(height: 16),
            Text(user.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('${user.age} tahun', style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Lihat Riwayat Screening'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage())),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () => _logoutAndReset(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}