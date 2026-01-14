// lib/src/features/insightmind/presentation/pages/result_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/questionnaire_provider.dart';
import '../../data/local/history_storage.dart';
import '../../domain/entities/screening_history.dart';
import 'history_page.dart'; // kalau dipakai di tempat lain
import 'login_page.dart';
import 'home_page.dart';
import 'screening_page.dart'; // <-- Tambahkan import ini!

class ResultPage extends ConsumerWidget {
  const ResultPage({super.key});

  String _getPersonalMessage(String name, int age, String risk) {
    final firstName = name.split(' ').first;
    if (risk == 'Tinggi') {
      return age < 20
          ? '$firstName, segera ceritakan pada orang tua atau konselor sekolah.'
          : '$firstName, segera hubungi psikolog atau layanan kesehatan mental.';
    } else if (risk == 'Sedang') {
      return age < 25
          ? '$firstName, coba olahraga, tidur cukup, dan curhat ke teman.'
          : '$firstName, atur istirahat dan pertimbangkan konsultasi.';
    } else {
      return '$firstName, kondisimu baik! Pertahankan pola hidup sehat.';
    }
  }

  void _logoutAndReset(BuildContext context, WidgetRef ref) {
    ref.read(userProvider.notifier).state = null;
    ref.read(questionnaireProvider.notifier).resetAnswers();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false, // hapus semua route, langsung ke Login
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionnaire = ref.watch(questionnaireProvider);
    final user = ref.watch(userProvider);

    if (user == null) {
      return const Scaffold(
          body: Center(child: Text('User tidak ditemukan')));
    }

    final score = questionnaire.totalScore;
    final riskLevel = score >= 20
        ? 'Tinggi'
        : score >= 10
            ? 'Sedang'
            : 'Rendah';

    // Simpan riwayat screening
    Future.microtask(() async {
      final history = ScreeningHistory(
        date: DateTime.now(),
        score: score,
        riskLevel: riskLevel,
        name: user.name,
        age: user.age,
      );
      await ref.read(historyStorageProvider).saveHistory(history);
      ref.invalidate(historyProvider);
    });

    final color = riskLevel == 'Tinggi'
        ? Colors.red
        : riskLevel == 'Sedang'
            ? Colors.orange
            : Colors.green;

    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: const Text('Hasil Screening'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _logoutAndReset(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.indigo.shade100,
                        child: Text(
                          user.name[0].toUpperCase(),
                          style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Halo, ${user.name.split(' ').first}!',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text('Umur: ${user.age} tahun'),
                      const SizedBox(height: 20),
                      Icon(
                        riskLevel == 'Tinggi'
                            ? Icons.warning_rounded
                            : riskLevel == 'Sedang'
                                ? Icons.info_rounded
                                : Icons.check_circle_rounded,
                        size: 60,
                        color: color,
                      ),
                      const SizedBox(height: 12),
                      Text('Level Risiko:',
                          style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: color),
                        ),
                        child: Text(
                          riskLevel,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: color),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Skor Total: $score',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      Text(
                        _getPersonalMessage(user.name, user.age, riskLevel),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Hasil ini bukan diagnosis medis. Konsultasikan dengan ahli jika diperlukan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.home),
                        label: const Text('Kembali ke Home'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.indigo),
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HomePage()),
                            (route) => false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Ulangi Screening'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          ref
                              .read(questionnaireProvider.notifier)
                              .resetAnswers();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ScreeningPage()),
                            (route) => route.isFirst, // <-- Ini yang diperbaiki!
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}