import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/polling.dart';
import '../core/theme.dart';
import '../models/condition_history.dart';
import '../models/elder.dart';
import '../services/elder_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/elder_widgets.dart';

/// Riwayat kondisi satu lansia: ringkasan, tren detak jantung, dan daftar per periode.
/// Datanya dicatat otomatis oleh backend (tiap beberapa menit) dan dimuat ulang tiap 30 detik.
class ConditionHistoryScreen extends StatefulWidget {
  const ConditionHistoryScreen({super.key, required this.elder});

  final Elder elder;

  @override
  State<ConditionHistoryScreen> createState() => _ConditionHistoryScreenState();
}

class _ConditionHistoryScreenState extends State<ConditionHistoryScreen>
    with WidgetsBindingObserver, PollingMixin<ConditionHistoryScreen> {
  static const _ranges = <String, String>{
    '6h': '6 jam',
    '24h': '24 jam',
    '7d': '7 hari',
    '30d': '30 hari',
  };
  static const _pageSize = 50;

  late final ElderService _service;
  String _range = '24h';
  bool _onlyIssues = false;
  int _visible = _pageSize;

  ConditionHistory? _data;
  bool _loading = true;
  String? _error;

  @override
  Duration get pollInterval => const Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _service = context.read<ElderService>();
    _load();
    startPolling();
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  @override
  Future<void> onPoll() => _load(silent: true);

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    try {
      final data = await _service.conditionHistory(widget.elder.id, _range);
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Riwayat tidak dapat dimuat. Periksa koneksi ke server.';
        _loading = false;
      });
    }
  }

  void _setRange(String range) {
    if (range == _range) return;
    setState(() {
      _range = range;
      _visible = _pageSize;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat kondisi')),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: _buildChildren(data),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildChildren(ConditionHistory? data) {
    final header = <Widget>[
      Text(
        widget.elder.nama,
        style: const TextStyle(
          fontFamily: kSerif,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        data != null && data.intervalMenit > 0
            ? 'Dicatat otomatis tiap ${data.intervalMenit} menit.'
            : 'Dicatat otomatis secara berkala.',
        style: const TextStyle(color: AppColors.muted, fontSize: 13),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final entry in _ranges.entries)
            ChoiceChip(
              label: Text(entry.value),
              selected: _range == entry.key,
              selectedColor: AppColors.ink,
              labelStyle: TextStyle(
                color: _range == entry.key ? AppColors.paper : AppColors.inkSoft,
              ),
              showCheckmark: false,
              onSelected: (_) => _setRange(entry.key),
            ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        value: _onlyIssues,
        onChanged: (v) => setState(() {
          _onlyIssues = v;
          _visible = _pageSize;
        }),
        title: const Text('Hanya yang perlu perhatian'),
        activeColor: AppColors.accent,
      ),
      const SizedBox(height: 8),
    ];

    if (_loading && data == null) {
      return [
        ...header,
        const Padding(
          padding: EdgeInsets.only(top: 48),
          child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
        ),
      ];
    }

    if (data == null) {
      return [
        ...header,
        StatusBanner(message: _error ?? 'Riwayat tidak dapat dimuat.'),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Coba lagi', onPressed: _load),
      ];
    }

    final rows = _onlyIssues ? data.items.where((r) => r.needsAttention).toList() : data.items;
    final shown = rows.take(_visible).toList();

    return [
      ...header,
      if (_error != null) ...[
        StatusBanner(message: _error!),
        const SizedBox(height: 12),
      ],
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _StatTile(label: 'Periode', value: '${data.total}', color: AppColors.ink),
          _StatTile(label: 'Aman', value: '${data.aman}', color: AppColors.safe),
          _StatTile(label: 'Waspada', value: '${data.waspada}', color: AppColors.accentDark),
          _StatTile(label: 'Bahaya', value: '${data.bahaya}', color: AppColors.danger),
          _StatTile(
            label: 'Detak rata-rata',
            value: data.detakRata != null ? '${data.detakRata!.round()} bpm' : '-',
            color: AppColors.ink,
          ),
        ],
      ),
      const SizedBox(height: 20),
      const SectionTitle('Tren detak jantung'),
      const SizedBox(height: 10),
      AppCard(child: _TrendChart(items: data.items)),
      const SizedBox(height: 20),
      const SectionTitle('Catatan per periode'),
      const SizedBox(height: 4),
      const Text(
        'Data jam masuk tiap 15 menit atau lebih, jadi sebagian periode memakai data jam terakhir.',
        style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
      ),
      const SizedBox(height: 10),
      if (shown.isEmpty)
        AppCard(
          child: Text(
            _onlyIssues
                ? 'Tidak ada periode yang perlu perhatian pada rentang ini.'
                : 'Belum ada riwayat. Pencatatan berjalan otomatis setelah ada jam pintar atau kamera terhubung.',
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
        )
      else
        for (final r in shown) ...[
          _RecordCard(record: r),
          const SizedBox(height: 10),
        ],
      if (rows.length > shown.length)
        TextButton(
          onPressed: () => setState(() => _visible += _pageSize),
          child: Text('Tampilkan lebih banyak (${rows.length - shown.length} lagi)'),
        ),
    ];
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'aman':
      return AppColors.safe;
    case 'waspada':
      return AppColors.warn;
    case 'bahaya':
      return AppColors.danger;
    default:
      return AppColors.muted;
  }
}

String _statusLabel(String status) {
  switch (status) {
    case 'aman':
      return 'Aman';
    case 'waspada':
      return 'Waspada';
    case 'bahaya':
      return 'Bahaya';
    default:
      return 'Tidak ada data';
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 96),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});

  final ConditionRecord record;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(record.status);
    final metrics = <String>[
      if (record.detakRata != null) 'Detak ${record.detakRata!.round()} bpm',
      if (record.spo2 != null) 'SpO2 ${record.spo2!.round()}%',
      if (record.suhu != null) 'Suhu ${record.suhu}°C',
      if (record.deteksiKamera > 0) 'Kamera ${record.deteksiKamera} deteksi',
      if (record.jatuh) 'Jatuh terdeteksi',
    ];

    return AppCard(
      borderColor: record.needsAttention ? color : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${record.jam}  ·  ${record.tanggal}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              TagChip(label: _statusLabel(record.status), color: color),
            ],
          ),
          if (metrics.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in metrics)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      m,
                      style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
                    ),
                  ),
              ],
            ),
          ],
          if (record.ringkasan.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              record.ringkasan,
              style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pt {
  const _Pt(this.t, this.v, this.color);
  final double t;
  final double v;
  final Color color;
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.items});

  final List<ConditionRecord> items;

  @override
  Widget build(BuildContext context) {
    // Daftar dari server terbaru dulu; grafik butuh urutan waktu naik.
    final points = items.reversed
        .where((r) => r.detakRata != null)
        .map((r) => _Pt(
              r.waktu.millisecondsSinceEpoch.toDouble(),
              r.detakRata!,
              _statusColor(r.status),
            ))
        .toList();

    if (points.length < 2) {
      return const Text(
        'Grafik muncul setelah ada minimal dua data detak jantung.',
        style: TextStyle(color: AppColors.muted, fontSize: 13),
      );
    }
    return SizedBox(
      height: 150,
      width: double.infinity,
      child: CustomPaint(painter: _TrendPainter(points)),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.points);

  final List<_Pt> points;

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 30.0;
    const padR = 8.0;
    const padT = 8.0;
    const padB = 8.0;

    final tMin = points.first.t;
    final tMax = points.last.t;
    var vMin = points.first.v;
    var vMax = points.first.v;
    for (final p in points) {
      if (p.v < vMin) vMin = p.v;
      if (p.v > vMax) vMax = p.v;
    }
    if (vMin > 50) vMin = 50;
    if (vMax < 110) vMax = 110;
    vMin = (vMin / 10).floorToDouble() * 10;
    vMax = (vMax / 10).ceilToDouble() * 10;

    final w = size.width - padL - padR;
    final h = size.height - padT - padB;
    double x(double t) => padL + (tMax == tMin ? 0 : (t - tMin) / (tMax - tMin)) * w;
    double y(double v) => padT + h - (v - vMin) / (vMax - vMin) * h;

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (final tick in <double>[vMin, (vMin + vMax) / 2, vMax]) {
      canvas.drawLine(Offset(padL, y(tick)), Offset(size.width - padR, y(tick)), grid);
      final tp = TextPainter(
        text: TextSpan(
          text: '${tick.round()}',
          style: const TextStyle(fontSize: 10, color: AppColors.muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y(tick) - tp.height / 2));
    }

    final path = Path()..moveTo(x(points.first.t), y(points.first.v));
    for (final p in points.skip(1)) {
      path.lineTo(x(p.t), y(p.v));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.accent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    for (final p in points) {
      canvas.drawCircle(Offset(x(p.t), y(p.v)), 3.5, Paint()..color = p.color);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.points != points;
}
