import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Logo kotak "E" + judul serif, dipakai di layar login dan register.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandLogo(),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontFamily: kSerif,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.muted,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

/// Logo ElderCare AI: pasangan lansia dalam hati, dinaungi atap pelindung, di atas garis denyut nadi.
/// Sama dengan logo di web (`BrandMark`).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    // Gambar digambar pada kotak 32 x 32 yang menempati 80% tile, sama seperti di web.
    final unit = size * 0.8 / 32;
    final offset = size * 0.1;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(size * 0.16),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _LogoPainter(unit: unit, offset: offset)),
          ),
          Positioned(
            left: offset + 5.5 * unit,
            top: offset + 6.5 * unit,
            width: 21 * unit,
            height: 21 * unit,
            child: Image.asset(
              'assets/logo_mark.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              semanticLabel: 'Logo ElderCare AI',
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.unit, required this.offset});

  final double unit;
  final double offset;

  Offset _p(double x, double y) => Offset(offset + x * unit, offset + y * unit);

  @override
  void paint(Canvas canvas, Size size) {
    final arch = Paint()
      ..color = AppColors.accentLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final archPath = Path()
      ..moveTo(_p(4.5, 26.5).dx, _p(4.5, 26.5).dy)
      ..lineTo(_p(4.5, 15).dx, _p(4.5, 15).dy)
      ..arcTo(
        Rect.fromPoints(_p(4.5, 3.5), _p(27.5, 26.5)),
        3.141592653589793,
        3.141592653589793,
        false,
      )
      ..lineTo(_p(27.5, 26.5).dx, _p(27.5, 26.5).dy);
    canvas.drawPath(archPath, arch);

    final pulse = Paint()
      ..color = const Color(0xFFE8806A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final points = <Offset>[
      _p(1.5, 29),
      _p(8, 29),
      _p(9.6, 26.6),
      _p(11.8, 31),
      _p(13.6, 29),
      _p(30.5, 29),
    ];
    final pulsePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      pulsePath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(pulsePath, pulse);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.unit != unit || old.offset != offset;
}

/// Kotak pesan error (merah) atau info/sukses (hijau).
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.message, this.isError = true});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.danger : AppColors.safe;
    final background = isError ? const Color(0x1AB0432C) : const Color(0x1A74804A);

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(90)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontSize: 14, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol utama dengan indikator loading.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(label),
    );
  }
}
