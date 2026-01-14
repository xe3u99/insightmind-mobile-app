// lib/src/features/insightmind/presentation/pages/biometric_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import '../../providers/sensors_provider.dart';
import '../../providers/ppg_provider.dart';

class BiometricPage extends ConsumerStatefulWidget {
  const BiometricPage({super.key});

  @override
  ConsumerState<BiometricPage> createState() => _BiometricPageState();
}

class _BiometricPageState extends ConsumerState<BiometricPage> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak ada kamera tersedia')),
        );
        return;
      }

      // Prioritaskan kamera belakang
      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        backCamera,
        ResolutionPreset.medium, // Medium cukup untuk PPG & tidak terlalu berat
        enableAudio: false,
      );

      _initializeControllerFuture = _controller!.initialize();
      await _initializeControllerFuture; // Tunggu sampai siap
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuka kamera: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ppg = ref.watch(ppgProvider);
    final accel = ref.watch(accelFeatureProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor & Biometrik'),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // CAMERA PREVIEW - SELALU MUNCUL, PROPORSIONAL, TIDAK GEPENG
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5, // Maks 50% layar
                minHeight: 200,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.indigo, width: 2),
              ),
              clipBehavior: Clip.hardEdge,
              child: _controller != null && _controller!.value.isInitialized
                  ? FutureBuilder<void>(
                      future: _initializeControllerFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return FittedBox(
                            fit: BoxFit.cover, // Potong kalau kelebihan, jaga proporsi
                            child: SizedBox(
                              width: _controller!.value.previewSize!.width,
                              height: _controller!.value.previewSize!.height,
                              child: CameraPreview(_controller!),
                            ),
                          );
                        } else if (snapshot.hasError) {
                          return const Center(child: Text('Error memuat kamera'));
                        } else {
                          return const Center(child: CircularProgressIndicator());
                        }
                      },
                    )
                  : const Center(child: Text('Memuat kamera...')),
            ),

            const SizedBox(height: 24),

            // PPG STATUS & KONTROL
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      ppg.capturing ? 'PPG Aktif (Sedang Mengukur)' : 'PPG Siap',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ppg.capturing ? Colors.green : Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildDataTile('Mean Luminance', ppg.mean.toStringAsFixed(4)),
                        _buildDataTile('Variance', ppg.variance.toStringAsFixed(4)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Jumlah Sample: ${ppg.samples.length}'),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      icon: Icon(ppg.capturing ? Icons.stop : Icons.play_arrow),
                      label: Text(ppg.capturing ? 'Stop Pengukuran' : 'Mulai PPG'),
                      style: FilledButton.styleFrom(
                        backgroundColor: ppg.capturing ? Colors.red : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        if (ppg.capturing) {
                          ref.read(ppgProvider.notifier).stopCapture();
                        } else {
                          ref.read(ppgProvider.notifier).startCapture();
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Letakkan jari di kamera belakang (gunakan flash jika gelap)',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ACCELEROMETER STATUS
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Accelerometer',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    accel.when(
                      data: (f) => Column(
                        children: [
                          Text('Mean Magnitude: ${f.mean.toStringAsFixed(4)}'),
                          Text('Variance: ${f.variance.toStringAsFixed(4)}'),
                        ],
                      ),
                      loading: () => const Text('Mengukur gerakan...'),
                      error: (_, __) => const Text('Error accelerometer'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTile(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}