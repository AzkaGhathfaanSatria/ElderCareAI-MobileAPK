import '../core/api_client.dart';
import '../models/camera.dart';

/// Endpoint kamera (lihat `camera.routes.ts` dan `monitoring.routes.ts` di backend).
///
/// - GET /devices                     -> {data: [wearable dan kamera]}; kamera berid "c-<angka>"
/// - GET /devices/:id/stream/frame    -> {available, image (data URL JPEG), updatedAt, deteksi}
///
/// Aplikasi mengambil gambar berulang kali (polling) karena widget gambar Flutter tidak
/// membaca aliran MJPEG. Hasilnya cukup untuk memantau; web memakai MJPEG langsung.
class CameraService {
  CameraService(this._api);

  final ApiClient _api;

  Future<List<CameraDevice>> listCameras() async {
    final res = await _api.get('/devices');
    final data = res['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .where(CameraDevice.isCamera)
        .map(CameraDevice.fromJson)
        .toList();
  }

  Future<CameraFrame> frame(String cameraId) async {
    final res = await _api.get(
      '/devices/${Uri.encodeComponent(cameraId)}/stream/frame',
    );
    return CameraFrame.fromJson(res);
  }
}
