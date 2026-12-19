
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

  // Koordinat lokasi gempa untuk penanda pada peta.
  // Dibuat opsional agar data lama tetap bisa digunakan.
  final double? latitude;
  final double? longitude;

  // Waktu kejadian absolut (UTC) untuk pengurutan akurat lintas zona waktu
  // dan detik tanpa mengubah format tampilan `dateTime`.
  final DateTime? occurredAt;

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
    this.latitude,
    this.longitude,
    this.occurredAt,
  });

  /// Parsing aman dari Map (JSON/backend).
  factory EarthquakeModel.fromMap(Map<String, dynamic> map) {
    return EarthquakeModel(
      id: _safeText(map['id'], fallback: ''),
      location: _safeText(
        map['location'],
        fallback: 'Lokasi belum tersedia',
      ),
      region: _safeText(
        map['region'],
        fallback: 'Wilayah belum tersedia',
      ),
      magnitude: _safeDouble(map['magnitude']),
      depth: _safeDouble(map['depth']),
      dateTime: _safeText(
        map['dateTime'],
        fallback: 'Waktu belum tersedia',
      ),
      description: _safeText(
        map['description'],
        fallback: 'Deskripsi belum tersedia.',
      ),
      impact: _safeText(
        map['impact'],
        fallback: 'Informasi dampak belum tersedia.',
      ),
      source: _safeText(
        map['source'],
        fallback: 'Sumber tidak diketahui',
      ),
      tsunamiPotential: _safeNullableText(map['tsunamiPotential']),
      latitude: _safeNullableDouble(map['latitude']),
      longitude: _safeNullableDouble(map['longitude']),
    );
  }

  /// Mengubah data model menjadi Map.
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
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Format magnitudo.
  String get formattedMagnitude {
    if (!magnitude.isFinite || magnitude <= 0) {
      return 'M -';
    }
    return 'M ${magnitude.toStringAsFixed(1)}';
  }

  /// Format kedalaman.
  String get formattedDepth {
    if (!depth.isFinite || depth <= 0) {
      return 'Belum tersedia';
    }

    final isWhole = depth % 1 == 0;
    final value = isWhole
        ? depth.toInt().toString()
        : depth.toStringAsFixed(1);

    return '$value km';
  }

  /// Teks wilayah yang aman jika kosong.
  String get displayRegion =>
      region.trim().isEmpty ? 'Wilayah belum tersedia' : region.trim();

  /// Teks lokasi yang aman jika kosong.
  String get displayLocation =>
      location.trim().isEmpty ? 'Lokasi belum tersedia' : location.trim();

  /// Teks potensi tsunami.
  String get displayTsunamiPotential {
    final value = tsunamiPotential?.trim() ?? '';

    if (value.isEmpty) {
      return 'Belum ada informasi potensi tsunami';
    }

    return value;
  }

  /// Memeriksa apakah koordinat tersedia dan berada dalam rentang valid.
  bool get hasValidCoordinates {
    return latitude != null &&
        longitude != null &&
        latitude!.isFinite &&
        longitude!.isFinite &&
        latitude! >= -90 &&
        latitude! <= 90 &&
        longitude! >= -180 &&
        longitude! <= 180;
  }

  /// Parsing tanggal/waktu (wall-clock untuk tampilan).
  /// Mendukung ISO 8601, dd/MM/yyyy, dan nama bulan Indonesia (termasuk detik).
  DateTime? get parsedDateTime {
    final raw = dateTime.trim();

    if (raw.isEmpty) return null;

    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;

    return _parseLocalizedDateTime(raw);
  }

  /// Representasi waktu kejadian (UTC jika zona waktu tersedia) untuk sorting
  /// akurat lintas WIB, WITA, WIT, UTC, dan perbedaan detik.
  DateTime? get sortDateTime {
    if (occurredAt != null) {
      return occurredAt!.toUtc();
    }

    final raw = dateTime.trim();
    if (raw.isEmpty) return null;

    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso.toUtc();

    final localized = _parseLocalizedDateTime(raw);
    if (localized == null) return null;

    final offset = _timezoneOffset(raw);
    if (offset != null) {
      return DateTime.utc(
        localized.year,
        localized.month,
        localized.day,
        localized.hour,
        localized.minute,
        localized.second,
      ).subtract(offset);
    }

    return localized;
  }

  static DateTime? _parseLocalizedDateTime(String raw) {
    final slashMatch = RegExp(
      r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:,\s*(\d{1,2}):(\d{2})(?::(\d{2}))?)?',
    ).firstMatch(raw);

    if (slashMatch != null) {
      final day = int.tryParse(slashMatch.group(1) ?? '');
      final month = int.tryParse(slashMatch.group(2) ?? '');
      final year = int.tryParse(slashMatch.group(3) ?? '');
      final hour = int.tryParse(slashMatch.group(4) ?? '0') ?? 0;
      final minute = int.tryParse(slashMatch.group(5) ?? '0') ?? 0;
      final second = int.tryParse(slashMatch.group(6) ?? '0') ?? 0;

      if (day != null && month != null && year != null) {
        return DateTime(year, month, day, hour, minute, second);
      }
    }

    final textMatch = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})(?:,\s*(\d{1,2}):(\d{2})(?::(\d{2}))?)?',
    ).firstMatch(raw);

    if (textMatch != null) {
      final day = int.tryParse(textMatch.group(1) ?? '');
      final month = _monthFromIndonesianName(
        textMatch.group(2) ?? '',
      );
      final year = int.tryParse(textMatch.group(3) ?? '');
      final hour = int.tryParse(textMatch.group(4) ?? '0') ?? 0;
      final minute = int.tryParse(textMatch.group(5) ?? '0') ?? 0;
      final second = int.tryParse(textMatch.group(6) ?? '0') ?? 0;

      if (day != null && month != null && year != null) {
        return DateTime(year, month, day, hour, minute, second);
      }
    }

    return null;
  }

  static Duration? _timezoneOffset(String raw) {
    final tzMatch = RegExp(
      r'\b(WITA|WIB|WIT|UTC)\b',
      caseSensitive: false,
    ).firstMatch(raw);

    switch (tzMatch?.group(1)?.toUpperCase()) {
      case 'WIB':
        return const Duration(hours: 7);
      case 'WITA':
        return const Duration(hours: 8);
      case 'WIT':
        return const Duration(hours: 9);
      case 'UTC':
        return Duration.zero;
      default:
        return null;
    }
  }

  /// Format tanggal dan jam.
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

  static String _safeText(
    dynamic value, {
    required String fallback,
  }) {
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
      final parsed = double.tryParse(
        value.trim().replaceAll(',', '.'),
      );

      if (parsed != null && parsed.isFinite) return parsed;
    }

    return 0;
  }

  static double? _safeNullableDouble(dynamic value) {
    if (value == null) return null;

    final parsed = value is num
        ? value.toDouble()
        : double.tryParse(
            value.toString().trim().replaceAll(',', '.'),
          );

    if (parsed == null || !parsed.isFinite) return null;

    return parsed;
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
