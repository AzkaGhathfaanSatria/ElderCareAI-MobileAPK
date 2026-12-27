import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/camera.dart';
import '../services/camera_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/elder_widgets.dart';
import 'camera_screen.dart';

/// Daftar kamera. Bila [elderId] diisi, hanya kamera lansia itu yang tampil.
/// Dengan [openSingle] dan tepat satu kamera, layar langsung membuka tampilan kamera tersebut.
class CameraListScreen extends StatefulWidget {
  const CameraListScreen({
    super.key,
    this.elderId,
    this.elderName,
    this.openSingle = false,
  });

  final String? elderId;
  final String? elderName;
  final bool openSingle;

  @override
  State<CameraListScreen> createState() => _CameraListScreenState();
}

class _CameraListScreenState extends State<CameraListScreen> {
  late final CameraService _service;
  List<CameraDevice> _cameras = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = context.read<CameraService>();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var cameras = await _service.listCameras();
      final elderId = widget.elderId;
      if (elderId != null) {
        cameras = cameras.where((c) => c.elderId == elderId).toList();
      }
      if (!mounted) return;
      setState(() {
        _cameras = cameras;
        _loading = false;
      });
      if (widget.openSingle && cameras.length == 1) {
        final only = cameras.first;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => CameraScreen(camera: only)),
          );
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _open(CameraDevice camera) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CameraScreen(camera: camera)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.elderName != null ? 'Kamera ${widget.elderName}' : 'Livecam';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontFamily: kSerif, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: _children(),
          ),
        ),
      ),
    );
  }

  List<Widget> _children() {
    if (_loading && _cameras.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 48),
          child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
        ),
      ];
    }

    if (_error != null) {
      return [
        StatusBanner(message: _error!),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Coba lagi', onPressed: _load),
      ];
    }

    if (_cameras.isEmpty) {
      return const [
        AppCard(
          padding: EdgeInsets.all(20),
          child: Text(
            'Belum ada kamera. Tambahkan kamera CCTV lewat versi web (menu Perangkat), lalu gambarnya akan tampil di sini.',
            style: TextStyle(color: AppColors.muted, height: 1.45),
          ),
        ),
      ];
    }

    return [
      for (final camera in _cameras) ...[
        AppCard(
          onTap: () => _open(camera),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.videocam_outlined, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      camera.name,
                      style: const TextStyle(
                        fontFamily: kSerif,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (camera.elderName.isNotEmpty) camera.elderName,
                        if (camera.location.isNotEmpty) camera.location,
                      ].join(' · '),
                      style: const TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TagChip(
                label: camera.connected ? 'Terhubung' : 'Terputus',
                color: camera.connected ? AppColors.safe : AppColors.muted,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }
}
