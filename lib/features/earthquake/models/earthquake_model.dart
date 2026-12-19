class EarthquakeModel {
  final String id;
  final String location;
  final String region;
  final double magnitude;
  final double depth;
  final String dateTime;
  final String description;
  final String impact;
  final String source;
  final String? tsunamiPotential;

  const EarthquakeModel({
    required this.id,
    required this.location,
    required this.region,
    required this.magnitude,
    required this.depth,
    required this.dateTime,
    required this.description,
    required this.impact,
    required this.source,
    this.tsunamiPotential,
  });

  /// Parsing aman dari Map (JSON/backend) dengan fallback untuk field null/opsional.
  factory EarthquakeModel.fromMap(Map<String, dynamic> map) {
    return EarthquakeModel(
      id: _safeText(map['id'], fallback: ''),
      location: _safeText(map['location'], fallback: 'Lokasi belum tersedia'),
      region: _safeText(map['region'], fallback: 'Wilayah belum tersedia'),
      magnitude: _safeDouble(map['magnitude']),
      depth: _safeDouble(map['depth']),
      dateTime: _safeText(map['dateTime'], fallback: 'Waktu belum tersedia'),
      description: _safeText(
        map['description'],
        fallback: 'Deskripsi belum tersedia.',
      ),
      impact: _safeText(
        map['impact'],
        fallback: 'Informasi dampak belum tersedia.',
      ),
      source: _safeText(map['source'], fallback: 'Sumber tidak diketahui'),
      tsunamiPotential: _safeNullableText(map['tsunamiPotential']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'location': location,
      'region': region,
      'magnitude': magnitude,
      'depth': depth,
      'dateTime': dateTime,
      'description': description,
      'impact': impact,
      'source': source,
      'tsunamiPotential': tsunamiPotential,
    };
  }

  /// Format magnitudo konsisten (contoh: "M 4.2").
  String get formattedMagnitude {
    if (!magnitude.isFinite || magnitude <= 0) {
      return 'M -';
    }
    return 'M ${magnitude.toStringAsFixed(1)}';
  }

  /// Format kedalaman konsisten dengan satuan km (contoh: "10 km" atau "12.5 km").
  String get formattedDepth {
    if (!depth.isFinite || depth <= 0) {
      return 'Belum tersedia';
    }
    final isWhole = depth % 1 == 0;
    final value = isWhole ? depth.toInt().toString() : depth.toStringAsFixed(1);
    return '$value km';
  }

  /// Teks wilayah yang aman jika kosong.
  String get displayRegion =>
      region.trim().isEmpty ? 'Wilayah belum tersedia' : region.trim();

  /// Teks lokasi yang aman jika kosong.
  String get displayLocation =>
      location.trim().isEmpty ? 'Lokasi belum tersedia' : location.trim();

  /// Teks potensi tsunami yang aman jika null/kosong.
  String get displayTsunamiPotential {
    final value = tsunamiPotential?.trim() ?? '';
    if (value.isEmpty) {
      return 'Belum ada informasi potensi tsunami';
    }
    return value;
  }

  /// Parsing tanggal/waktu untuk pengurutan terbaru dan format tampilan.
  /// Mendukung ISO 8601, "dd/MM/yyyy, HH:mm", dan "18 Desember 2026, 10:30 WITA".
  DateTime? get parsedDateTime {
    final raw = dateTime.trim();
    if (raw.isEmpty) return null;

    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;

    final slashMatch = RegExp(
      r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:,\s*(\d{1,2}):(\d{2}))?',
    ).firstMatch(raw);
    if (slashMatch != null) {
      final day = int.tryParse(slashMatch.group(1) ?? '');
      final month = int.tryParse(slashMatch.group(2) ?? '');
      final year = int.tryParse(slashMatch.group(3) ?? '');
      final hour = int.tryParse(slashMatch.group(4) ?? '0') ?? 0;
      final minute = int.tryParse(slashMatch.group(5) ?? '0') ?? 0;
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day, hour, minute);
      }
    }

    final textMatch = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})(?:,\s*(\d{1,2}):(\d{2}))?',
    ).firstMatch(raw);
    if (textMatch != null) {
      final day = int.tryParse(textMatch.group(1) ?? '');
      final month = _monthFromIndonesianName(textMatch.group(2) ?? '');
      final year = int.tryParse(textMatch.group(3) ?? '');
      final hour = int.tryParse(textMatch.group(4) ?? '0') ?? 0;
      final minute = int.tryParse(textMatch.group(5) ?? '0') ?? 0;
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day, hour, minute);
      }
    }

    return null;
  }

  /// Format tanggal dan jam yang konsisten untuk kartu daftar dan halaman detail.
  String get formattedDateTime {
    final raw = dateTime.trim();
    if (raw.isEmpty) return 'Waktu belum tersedia';

    final parsed = parsedDateTime;
    if (parsed == null) return raw;

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final day = parsed.day.toString().padLeft(2, '0');
    final month = months[parsed.month - 1];
    final year = parsed.year;
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');

    final tzMatch = RegExp(r'\b(WIB|WITA|WIT|UTC)\b').firstMatch(raw);
    final tzSuffix = tzMatch != null ? ' ${tzMatch.group(1)}' : '';

    return '$day $month $year, $hour:$minute$tzSuffix';
  }

  static String _safeText(dynamic value, {required String fallback}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String? _safeNullableText(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double _safeDouble(dynamic value) {
    if (value is num) {
      final result = value.toDouble();
      return result.isFinite ? result : 0;
    }
    if (value is String) {
      final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
      if (parsed != null && parsed.isFinite) return parsed;
    }
    return 0;
  }

  static int? _monthFromIndonesianName(String name) {
    switch (name.toLowerCase()) {
      case 'januari':
      case 'jan':
        return 1;
      case 'februari':
      case 'feb':
        return 2;
      case 'maret':
      case 'mar':
        return 3;
      case 'april':
      case 'apr':
        return 4;
      case 'mei':
        return 5;
      case 'juni':
      case 'jun':
        return 6;
      case 'juli':
      case 'jul':
        return 7;
      case 'agustus':
      case 'agu':
      case 'agt':
        return 8;
      case 'september':
      case 'sep':
        return 9;
      case 'oktober':
      case 'okt':
        return 10;
      case 'november':
      case 'nov':
        return 11;
      case 'desember':
      case 'des':
        return 12;
      default:
        return null;
    }
  }
}
