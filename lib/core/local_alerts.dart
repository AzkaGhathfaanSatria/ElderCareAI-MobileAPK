import 'package:flutter/services.dart';

/// Notifikasi sistem Android dari aplikasi sendiri (tanpa Firebase), dipakai saat polling menemukan
/// peringatan baru dan saat push masuk ketika aplikasi sedang terbuka. Kode native ada di MainActivity.
class LocalAlerts {
  LocalAlerts._();

  static final LocalAlerts instance = LocalAlerts._();

  static const MethodChannel _channel = MethodChannel('id.eldercare/wearable');

  /// Minta izin notifikasi (Android 13+). Aman dipanggil berulang; bukan Android: diabaikan.
  Future<void> requestPermission() async {
    try {
      await _channel.invokeMethod<bool>('requestNotificationPermission');
    } catch (_) {}
  }

  Future<void> show({required int id, required String title, required String body}) async {
    try {
      await _channel.invokeMethod<bool>('notify', {'id': id, 'title': title, 'body': body});
    } catch (_) {
      // Tidak kritis: peringatan tetap terlihat di aplikasi.
    }
  }
}
