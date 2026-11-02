import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/theme.dart';

/// Dialog untuk mengganti alamat backend dari dalam aplikasi (mis. setelah pindah Wi-Fi).
/// Mengembalikan true bila alamat diubah.
Future<bool> showServerAddressDialog(BuildContext context) async {
  final changed = await showDialog<bool>(
    context: context,
    builder: (_) => const _ServerAddressDialog(),
  );
  return changed ?? false;
}

class _ServerAddressDialog extends StatefulWidget {
  const _ServerAddressDialog();

  @override
  State<_ServerAddressDialog> createState() => _ServerAddressDialogState();
}

class _ServerAddressDialogState extends State<_ServerAddressDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: AppConfig.apiBaseUrl);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final url = AppConfig.normalize(_controller.text);
    if (url == null) {
      setState(() => _error = 'Alamat tidak valid. Contoh: 192.168.1.13:4000');
      return;
    }
    await AppConfig.setServerUrl(url);
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _reset() async {
    await AppConfig.setServerUrl(null);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Alamat server'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Isi alamat laptop yang menjalankan backend. IP berubah bila Wi-Fi berganti.',
            style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'http://192.168.1.13:4000',
              errorText: _error,
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        if (AppConfig.hasOverride)
          TextButton(onPressed: _reset, child: const Text('Kembalikan bawaan')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
