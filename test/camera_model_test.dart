import 'dart:convert';

import 'package:eldercare_mobile/models/camera.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CameraFrame membaca data URL JPEG dan hasil deteksi', () {
    final payload = base64Encode([1, 2, 3, 4]);
    final frame = CameraFrame.fromJson({
      'available': true,
      'image': 'data:image/jpeg;base64,$payload',
      'updatedAt': '2026-12-27T07:00:00.000Z',
      'deteksi': [
        {'kelas': 'Fall', 'confidence': 0.91},
        {'kelas': 'Non-Fall', 'confidence': 0.8},
      ],
    });

    expect(frame.hasImage, isTrue);
    expect(frame.bytes, [1, 2, 3, 4]);
    expect(frame.deteksi.length, 2);
    expect(frame.deteksi[0].isFall, isTrue);
    expect(frame.deteksi[1].isFall, isFalse);
  });

  test('CameraFrame tanpa gambar dianggap belum tersedia', () {
    final frame = CameraFrame.fromJson({
      'available': false,
      'image': null,
      'updatedAt': null,
      'deteksi': [],
    });

    expect(frame.hasImage, isFalse);
    expect(frame.ageSeconds(DateTime.now()), isNull);
  });

  test('CameraDevice hanya mengenali id berawalan c-', () {
    expect(CameraDevice.isCamera({'id': 'c-3'}), isTrue);
    expect(CameraDevice.isCamera({'id': 'w-3'}), isFalse);

    final camera = CameraDevice.fromJson({
      'id': 'c-3',
      'name': 'Ruang tamu',
      'location': 'Lantai 1',
      'status': 'Terhubung',
      'elderId': '7',
      'elderName': 'Ibu Sumiati',
    });
    expect(camera.connected, isTrue);
    expect(camera.elderId, '7');
  });
}
