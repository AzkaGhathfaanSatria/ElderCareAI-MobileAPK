import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Konfigurasi aplikasi.
///
/// Alamat server ditentukan dengan urutan: alamat yang disimpan pengguna di aplikasi
/// (layar login -> "Alamat server"), lalu `--dart-define=API_BASE_URL=...`, lalu default
/// server produksi di VPS. Untuk uji lokal dengan backend di laptop:
/// `flutter run --dart-define=API_BASE_URL=http://localhost:4000` bersama `adb reverse tcp:4000 tcp:4000`.
///
/// Dengan alamat tersimpan, ganti Wi-Fi cukup mengubah IP di aplikasi, tanpa `flutter run` ulang.
class AppConfig {
  AppConfig._();

  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.eldercare.unsmadiun.id',
  );

  static const _storageKey = 'eldercare_server_url';
  static const _storage = FlutterSecureStorage();

  static String? _override;

  static String _trim(String v) => v.endsWith('/') ? v.substring(0, v.length - 1) : v;

  static String get apiBaseUrl => _trim(_override ?? _rawBaseUrl);

  /// Alamat bawaan build (tanpa pengganti dari pengguna).
  static String get defaultBaseUrl => _trim(_rawBaseUrl);

  static bool get hasOverride => _override != null;

  /// Muat alamat tersimpan. Dipanggil sekali sebelum runApp.
  static Future<void> load() async {
    try {
      final saved = (await _storage.read(key: _storageKey))?.trim();
      if (saved != null && saved.isNotEmpty) _override = _trim(saved);
    } catch (_) {
      // Penyimpanan tak terbaca: pakai alamat bawaan.
    }
  }

  /// Normalisasi masukan pengguna. Mengembalikan null bila bukan alamat http(s) yang valid.
  static String? normalize(String input) {
    var v = input.trim();
    if (v.isEmpty) return null;
    if (!v.contains('://')) v = 'http://$v';
    final uri = Uri.tryParse(v);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
      return null;
    }
    return _trim(v);
  }

  /// Simpan alamat baru; `null` menghapus pengganti dan kembali ke alamat bawaan build.
  static Future<void> setServerUrl(String? url) async {
    _override = url;
    try {
      if (url == null) {
        await _storage.delete(key: _storageKey);
      } else {
        await _storage.write(key: _storageKey, value: url);
      }
    } catch (_) {}
  }
}
