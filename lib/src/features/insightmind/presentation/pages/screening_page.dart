// lib/src/features/insightmind/presentation/pages/screening_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/question.dart';
import '../../providers/questionnaire_provider.dart';
import '../../providers/score_provider.dart';
import '../widgets/question_tile.dart'; // BARU
import 'result_page.dart';

class ScreeningPage extends ConsumerWidget {
  const ScreeningPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = ref.watch(questionsProvider);
    final qState = ref.watch(questionnaireProvider);

    final progressPercent =
        questions.isEmpty ? 0.0 : (qState.answers.length / questions.length);
    final progress = '${qState.answers.length}/${questions.length} pertanyaan terisi';

    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: Text('Screening InsightMind ($progress)', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Progress Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progressPercent,
                    minHeight: 10,
                    backgroundColor: Colors.white,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('${(progressPercent * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          // Daftar Pertanyaan
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final q = questions[index];
                final selected = qState.answers[q.id];
                return QuestionTile(
                  question: q,
                  selectedScore: selected,
                  onSelected: (score) {
                    ref.read(questionnaireProvider.notifier)
                       .selectAnswer(questionId: q.id, score: score);
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.refresh),
        label: const Text('Reset Jawaban'),
        onPressed: () {
          ref.read(questionnaireProvider.notifier).resetAnswers();
          ref.read(answersProvider.notifier).state = [];
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Semua jawaban berhasil direset')),
          );
        },
      ),

      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.indigo,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            if (!qState.isComplete) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Lengkapi semua pertanyaan dulu.')),
              );
              return;
            }

            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Ringkasan Jawaban'),
                content: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: questions.map((q) {
                      final label = qState.getAnswerLabel(q.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('${q.text}\nJawaban: $label'),
                      );
                    }).toList(),
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Kembali')),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      final answersOrdered = <int>[];
                      for (final q in questions) {
                        answersOrdered.add(qState.answers[q.id]!);
                      }
                      ref.read(answersProvider.notifier).state = answersOrdered;
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ResultPage()));
                    },
                    child: const Text('Lanjut ke Hasil'),
                  ),
                ],
              ),
            );
          },
          child: const Text('Lihat Hasil', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}