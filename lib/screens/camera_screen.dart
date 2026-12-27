import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/polling.dart';
import '../core/theme.dart';
import '../models/camera.dart';
import '../services/camera_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/elder_widgets.dart';

/// Tampilan langsung satu kamera. Gambar diambil ulang tiap ~1 detik selama layar terbuka
/// dan aplikasi berada di depan; berhenti otomatis saat aplikasi masuk background.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.camera});

  final CameraDevice camera;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver, PollingMixin<CameraScreen> {
  late final CameraService _service;
  CameraFrame? _frame;
  String? _error;
  bool _fetching = false;
  bool _loadedOnce = false;

  /// Gambar lebih tua dari ini dianggap tertunda (kamera berhenti mengirim).
  static const int _staleSeconds = 6;

  @override
  Duration get pollInterval => const Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _service = context.read<CameraService>();
    onPoll();
    startPolling();
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  @override
  Future<void> onPoll() async {
    // Satu permintaan pada satu waktu, supaya jaringan lambat tidak menumpuk antrean.
    if (_fetching) return;
    _fetching = true;
    try {
      final frame = await _service.frame(widget.camera.id);
      if (!mounted) return;
      setState(() {
        _frame = frame;
        _error = null;
        _loadedOnce = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadedOnce = true;
      });
    } finally {
      _fetching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = widget.camera;
    final frame = _frame;
    final age = frame?.ageSeconds(DateTime.now());
    final stale = age != null && age > _staleSeconds;
    final fall = frame?.deteksi.any((d) => d.isFall) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          camera.name,
          style: const TextStyle(fontFamily: kSerif, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  color: Colors.black,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (frame != null && frame.hasImage)
                        Image.memory(
                          frame.bytes!,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        )
                      else
                        _Placeholder(loading: !_loadedOnce, error: _error != null),
                      if (frame != null && frame.hasImage)
                        Positioned(
                          left: 10,
                          top: 10,
                          child: _LiveBadge(stale: stale),
                        ),
                      if (frame != null && frame.hasImage && frame.deteksi.isNotEmpty)
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final d in frame.deteksi) _DetectionChip(detection: d),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (fall)
              const StatusBanner(
                message:
                    'Pola jatuh terdeteksi pada gambar kamera. Pastikan kondisi lansia, lalu konfirmasi di halaman detail.',
              )
            else if (_error != null && !(frame?.hasImage ?? false))
              StatusBanner(message: _error!),
            if (stale) ...[
              const SizedBox(height: 12),
              StatusBanner(
                message:
                    'Gambar terakhir diterima $age detik lalu. Kamera mungkin berhenti mengirim; periksa jaringan atau komputer penghubung kamera.',
                isError: false,
              ),
            ],
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          camera.elderName.isNotEmpty ? camera.elderName : 'Lansia',
                          style: const TextStyle(
                            fontFamily: kSerif,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      TagChip(
                        label: camera.connected ? 'Terhubung' : 'Terputus',
                        color: camera.connected ? AppColors.safe : AppColors.muted,
                      ),
                    ],
                  ),
                  if (camera.location.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(camera.location, style: const TextStyle(color: AppColors.muted)),
                  ],
                  if (frame?.updatedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Gambar diterima ${_clock(frame!.updatedAt!)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Siaran langsung, tidak direkam dan tidak disimpan oleh sistem. Kotak deteksi AI ditampilkan di versi web.',
              style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  String _clock(DateTime t) => '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.loading, required this.error});

  final bool loading;
  final bool error;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentLight),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          error
              ? 'Gambar belum bisa dimuat.'
              : 'Menunggu gambar dari kamera. Pastikan kamera sudah terhubung lewat penghubung (bridge) di komputer rumah.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, height: 1.4),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.stale});

  final bool stale;

  @override
  Widget build(BuildContext context) {
    final color = stale ? AppColors.warn : AppColors.safe;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(160),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            stale ? 'TERTUNDA' : 'LIVE',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetectionChip extends StatelessWidget {
  const _DetectionChip({required this.detection});

  final CameraDetection detection;

  @override
  Widget build(BuildContext context) {
    final color = detection.isFall ? AppColors.danger : AppColors.safe;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(
        '${detection.kelas} ${(detection.confidence * 100).round()}%',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
