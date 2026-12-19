import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/earthquake_model.dart';

class BmkgServiceException implements Exception {
  final String message;

  const BmkgServiceException(this.message);

  @override
  String toString() => message;
}

/// Service untuk mengambil dan mem-parsing data gempa resmi dari BMKG (TEWS).
class BmkgEarthquakeService {
  static const String latestEarthquakeUrl =
      'https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json';
  static const String feltEarthquakesUrl =
      'https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json';
  static const String bmkgSourceLabel =
      'BMKG (Badan Meteorologi, Klimatologi, dan Geofisika)';

  static const Duration defaultTimeout = Duration(seconds: 12);

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  BmkgEarthquakeService({
    http.Client? client,
    this.timeout = defaultTimeout,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Mengambil 1 data gempa terbaru dari endpoint `autogempa.json`.
  Future<EarthquakeModel> fetchLatestEarthquake() async {
    final body = await _getJsonBody(latestEarthquakeUrl);
    return parseLatestEarthquakeJson(body);
  }

  /// Mengambil daftar gempa dirasakan dari endpoint `gempadirasakan.json`.
  Future<List<EarthquakeModel>> fetchFeltEarthquakes() async {
    final body = await _getJsonBody(feltEarthquakesUrl);
    return parseFeltEarthquakesJson(body);
  }

  Future<String> _getJsonBody(String url) async {
    final uri = Uri.parse(url);
    try {
      final response = await _client.get(uri).timeout(timeout);

      if (response.statusCode != 200) {
        throw BmkgServiceException(
          'Server BMKG mengembalikan status HTTP ${response.statusCode}.',
        );
      }

      if (response.body.trim().isEmpty) {
        throw const BmkgServiceException(
          'Respons dari server BMKG kosong.',
        );
      }

      return response.body;
    } on BmkgServiceException {
      rethrow;
    } on TimeoutException {
      throw const BmkgServiceException(
        'Permintaan ke server BMKG melebihi batas waktu. Silakan coba lagi.',
      );
    } on SocketException {
      throw const BmkgServiceException(
        'Tidak dapat terhubung ke server BMKG. Periksa koneksi internet Anda.',
      );
    } on http.ClientException catch (error) {
      throw BmkgServiceException(
        'Terjadi kesalahan jaringan saat mengakses BMKG: ${error.message}',
      );
    }
  }

  /// Parsing JSON `autogempa.json` (objek tunggal `Infogempa.gempa`).
  EarthquakeModel parseLatestEarthquakeJson(String jsonBody) {
    final gempaData = _extractGempaNode(jsonBody);
    if (gempaData is! Map<String, dynamic>) {
      throw const BmkgServiceException(
        'Struktur data gempa terbaru BMKG tidak valid.',
      );
    }
    return parseEarthquakeItem(gempaData);
  }

  /// Parsing JSON `gempadirasakan.json` (daftar `Infogempa.gempa`).
  List<EarthquakeModel> parseFeltEarthquakesJson(String jsonBody) {
    final gempaData = _extractGempaNode(jsonBody);
    if (gempaData is! List) {
      throw const BmkgServiceException(
        'Struktur daftar gempa dirasakan BMKG tidak valid.',
      );
    }

    final results = <EarthquakeModel>[];
    for (final item in gempaData) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      try {
        results.add(parseEarthquakeItem(item));
      } on BmkgServiceException {
        // Lewati entri yang rusak agar entri valid lainnya tetap dapat dipakai.
        continue;
      }
    }

    if (gempaData.isNotEmpty && results.isEmpty) {
      throw const BmkgServiceException(
        'Tidak ada data gempa dirasakan BMKG yang valid untuk diproses.',
      );
    }

    return List.unmodifiable(results);
  }

  dynamic _extractGempaNode(String jsonBody) {
    if (jsonBody.trim().isEmpty) {
      throw const BmkgServiceException('Data JSON BMKG kosong.');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonBody);
    } on FormatException {
      throw const BmkgServiceException(
        'Format JSON dari BMKG tidak valid.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BmkgServiceException(
        'Format root JSON BMKG harus berupa objek.',
      );
    }

    final infoGempa = decoded['Infogempa'];
    if (infoGempa is! Map<String, dynamic> || !infoGempa.containsKey('gempa')) {
      throw const BmkgServiceException(
        'Struktur JSON BMKG tidak sesuai (Infogempa.gempa tidak ditemukan).',
      );
    }

    return infoGempa['gempa'];
  }

  /// Memetakan satu objek `gempa` BMKG ke [EarthquakeModel].
  EarthquakeModel parseEarthquakeItem(Map<String, dynamic> map) {
    final isoDateTime = _cleanText(map['DateTime']);
    final tanggal = _cleanText(map['Tanggal']);
    final jam = _cleanText(map['Jam']);
    final rawCoordinates = _cleanText(map['Coordinates']);
    final lintang = _cleanText(map['Lintang']);
    final bujur = _cleanText(map['Bujur']);
    final wilayah = _cleanText(map['Wilayah']);
    final potensi = _cleanText(map['Potensi']);
    final dirasakan = _cleanText(map['Dirasakan']);

    final dateTimeText = _buildDateTimeText(
      tanggal: tanggal,
      jam: jam,
      isoDateTime: isoDateTime,
    );
    if (dateTimeText == null) {
      throw const BmkgServiceException(
        'Data waktu kejadian gempa BMKG tidak tersedia.',
      );
    }

    final magnitude = _parseNumber(map['Magnitude']);
    if (magnitude == null || magnitude <= 0 || magnitude > 12) {
      throw const BmkgServiceException(
        'Nilai magnitudo gempa BMKG tidak valid.',
      );
    }

    final depth = _parseDepthKm(map['Kedalaman']);
    final coords = _parseCoordinates(rawCoordinates);

    final id = _buildStableId(
      isoDateTime: isoDateTime,
      tanggal: tanggal,
      jam: jam,
      magnitude: magnitude,
      rawCoordinates: rawCoordinates,
    );

    final regionParts = [
      ?lintang,
      ?bujur,
    ];
    final region = regionParts.isNotEmpty
        ? regionParts.join(', ')
        : (wilayah ?? 'Wilayah belum tersedia');

    final location = wilayah ?? 'Lokasi belum tersedia';

    final impact = (dirasakan != null && dirasakan != '-')
        ? 'Dirasakan: $dirasakan'
        : 'Belum ada laporan dampak dirasakan.';

    final tsunamiPotential =
        (potensi != null && potensi != '-') ? potensi : null;

    final descriptionBuffer = StringBuffer(
      'Informasi gempa resmi dari BMKG pada $dateTimeText '
      'dengan magnitudo ${magnitude.toStringAsFixed(1)}',
    );
    if (depth > 0) {
      final depthText =
          depth % 1 == 0 ? depth.toInt().toString() : depth.toStringAsFixed(1);
      descriptionBuffer.write(' dan kedalaman $depthText km');
    }
    descriptionBuffer.write(' di wilayah $location.');

    return EarthquakeModel(
      id: id,
      location: location,
      region: region,
      magnitude: magnitude,
      depth: depth,
      dateTime: dateTimeText,
      description: descriptionBuffer.toString(),
      impact: impact,
      source: bmkgSourceLabel,
      tsunamiPotential: tsunamiPotential,
      latitude: coords?.$1,
      longitude: coords?.$2,
      occurredAt: _parseIsoDateTimeUtc(isoDateTime),
    );
  }

  static DateTime? _parseIsoDateTimeUtc(String? value) {
    if (value == null || value.isEmpty) return null;
    final hasExplicitOffset = RegExp(
      r'(Z|[+-]\d{2}:\d{2})$',
      caseSensitive: false,
    ).hasMatch(value);
    if (!hasExplicitOffset) return null;
    return DateTime.tryParse(value)?.toUtc();
  }

  static String _buildStableId({
    required String? isoDateTime,
    required String? tanggal,
    required String? jam,
    required double magnitude,
    required String? rawCoordinates,
  }) {
    final timePart = (isoDateTime != null && isoDateTime.isNotEmpty)
        ? isoDateTime
        : '${tanggal ?? ''}_${jam ?? ''}';
    final coordPart = (rawCoordinates ?? '').replaceAll(' ', '');
    final magPart = magnitude.toStringAsFixed(1);
    return 'bmkg_${timePart}_${magPart}_$coordPart'.replaceAll(' ', '_');
  }

  static String? _buildDateTimeText({
    required String? tanggal,
    required String? jam,
    required String? isoDateTime,
  }) {
    if (tanggal != null && jam != null) {
      return '$tanggal, $jam';
    }
    if (tanggal != null) {
      return tanggal;
    }
    if (isoDateTime != null) {
      return isoDateTime;
    }
    return null;
  }

  static String? _cleanText(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _parseNumber(dynamic value) {
    if (value is num) {
      final parsed = value.toDouble();
      return parsed.isFinite ? parsed : null;
    }
    if (value is String) {
      final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
      if (parsed != null && parsed.isFinite) {
        return parsed;
      }
    }
    return null;
  }

  static double _parseDepthKm(dynamic value) {
    if (value == null) return 0;
    if (value is num) {
      final parsed = value.toDouble();
      return (parsed.isFinite && parsed > 0) ? parsed : 0;
    }
    final match = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(value.toString());
    if (match == null) return 0;
    final parsed = double.tryParse(match.group(0)!.replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) return 0;
    return parsed;
  }

  static (double, double)? _parseCoordinates(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split(',');
    if (parts.length != 2) return null;

    final lat = _parseNumber(parts[0]);
    final lon = _parseNumber(parts[1]);
    if (lat == null || lon == null) return null;
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) return null;

    return (lat, lon);
  }
}
