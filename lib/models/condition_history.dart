/// Riwayat kondisi lansia per periode (GET /elders/:id/riwayat-kondisi).
double? _num(Object? v) => v is num ? v.toDouble() : null;
int _int(Object? v) => v is num ? v.toInt() : 0;

class ConditionRecord {
  const ConditionRecord({
    required this.id,
    required this.waktu,
    required this.jam,
    required this.tanggal,
    required this.status,
    required this.dataJamAda,
    this.detakRata,
    this.spo2,
    this.suhu,
    required this.deteksiKamera,
    required this.jatuh,
    required this.jumlahAlert,
    required this.ringkasan,
  });

  final String id;
  final DateTime waktu;
  final String jam;
  final String tanggal;

  /// aman | waspada | bahaya | tidak_ada_data
  final String status;
  final bool dataJamAda;
  final double? detakRata;
  final double? spo2;
  final double? suhu;
  final int deteksiKamera;
  final bool jatuh;
  final int jumlahAlert;
  final String ringkasan;

  bool get needsAttention => status == 'waspada' || status == 'bahaya';

  factory ConditionRecord.fromJson(Map<String, dynamic> j) {
    return ConditionRecord(
      id: '${j['id'] ?? ''}',
      waktu: DateTime.tryParse('${j['waktu'] ?? ''}')?.toLocal() ?? DateTime.now(),
      jam: '${j['jam'] ?? ''}',
      tanggal: '${j['tanggal'] ?? ''}',
      status: '${j['status'] ?? 'tidak_ada_data'}',
      dataJamAda: j['dataJamAda'] == true,
      detakRata: _num(j['detakRata']),
      spo2: _num(j['spo2']),
      suhu: _num(j['suhu']),
      deteksiKamera: _int(j['deteksiKamera']),
      jatuh: j['jatuh'] == true,
      jumlahAlert: _int(j['jumlahAlert']),
      ringkasan: '${j['ringkasan'] ?? ''}',
    );
  }
}

class ConditionHistory {
  const ConditionHistory({
    required this.intervalMenit,
    required this.total,
    required this.aman,
    required this.waspada,
    required this.bahaya,
    required this.tidakAdaData,
    this.detakRata,
    required this.items,
  });

  final int intervalMenit;
  final int total;
  final int aman;
  final int waspada;
  final int bahaya;
  final int tidakAdaData;
  final double? detakRata;

  /// Terbaru dulu.
  final List<ConditionRecord> items;

  factory ConditionHistory.fromJson(Map<String, dynamic> j) {
    final sum = j['ringkasan'] is Map<String, dynamic>
        ? j['ringkasan'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final raw = j['items'];
    return ConditionHistory(
      intervalMenit: _int(j['intervalMenit']),
      total: _int(sum['total']),
      aman: _int(sum['aman']),
      waspada: _int(sum['waspada']),
      bahaya: _int(sum['bahaya']),
      tidakAdaData: _int(sum['tidakAdaData']),
      detakRata: _num(sum['detakRata']),
      items: raw is List
          ? raw.whereType<Map<String, dynamic>>().map(ConditionRecord.fromJson).toList()
          : const [],
    );
  }
}
