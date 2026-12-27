import 'dart:convert';
import 'dart:typed_data';

/// Kamera CCTV milik seorang lansia, dari `GET /devices` (id berformat "c-<angka>").
class CameraDevice {
  const CameraDevice({
    required this.id,
    required this.name,
    required this.location,
    required this.connected,
    required this.elderId,
    required this.elderName,
  });

  final String id;
  final String name;
  final String location;

  /// Backend mengirim status "Terhubung" atau "Terputus".
  final bool connected;
  final String elderId;
  final String elderName;

  /// Daftar perangkat berisi wearable dan kamera; kamera dikenali dari id "c-...".
  static bool isCamera(Map<String, dynamic> json) {
    return (json['id']?.toString() ?? '').startsWith('c-');
  }

  factory CameraDevice.fromJson(Map<String, dynamic> json) {
    return CameraDevice(
      id: json['id'].toString(),
      name: (json['name'] as String?) ?? 'Kamera',
      location: (json['location'] as String?) ?? '',
      connected: json['status'] == 'Terhubung',
      elderId: (json['elderId'] ?? '').toString(),
      elderName: (json['elderName'] as String?) ?? '',
    );
  }
}

/// Satu hasil deteksi AI pada gambar kamera.
class CameraDetection {
  const CameraDetection({required this.kelas, required this.confidence});

  final String kelas;

  /// 0..1
  final double confidence;

  /// Sama dengan aturan di web: kelas mengandung "fall" dan bukan "non-fall".
  bool get isFall {
    final k = kelas.toLowerCase();
    return k.contains('fall') && !k.startsWith('non');
  }

  factory CameraDetection.fromJson(Map<String, dynamic> json) {
    return CameraDetection(
      kelas: (json['kelas'] as String?) ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Respons `GET /devices/:id/stream/frame`: satu gambar terbaru (JPEG) beserta hasil deteksi.
class CameraFrame {
  const CameraFrame({
    required this.available,
    this.bytes,
    this.updatedAt,
    this.deteksi = const [],
  });

  final bool available;
  final Uint8List? bytes;
  final DateTime? updatedAt;
  final List<CameraDetection> deteksi;

  bool get hasImage => available && bytes != null;

  /// Umur gambar dalam detik; null bila waktunya tidak diketahui.
  int? ageSeconds(DateTime now) {
    final t = updatedAt;
    if (t == null) return null;
    final diff = now.difference(t).inSeconds;
    return diff < 0 ? 0 : diff;
  }

  factory CameraFrame.fromJson(Map<String, dynamic> json) {
    Uint8List? bytes;
    final image = json['image'];
    if (image is String && image.isNotEmpty) {
      // Formatnya data URL: "data:image/jpeg;base64,<isi>".
      final comma = image.indexOf(',');
      final payload = comma >= 0 ? image.substring(comma + 1) : image;
      try {
        bytes = base64Decode(payload);
      } on FormatException {
        bytes = null;
      }
    }

    final updated = json['updatedAt'];
    final detections = json['deteksi'];

    return CameraFrame(
      available: json['available'] == true && bytes != null,
      bytes: bytes,
      updatedAt: updated is String ? DateTime.tryParse(updated)?.toLocal() : null,
      deteksi: detections is List
          ? detections
              .whereType<Map<String, dynamic>>()
              .map(CameraDetection.fromJson)
              .toList()
          : const [],
    );
  }
}
