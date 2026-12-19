import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uas_mobile_sigap/features/earthquake/repositories/earthquake_repository.dart';
import 'package:uas_mobile_sigap/features/earthquake/services/bmkg_earthquake_service.dart';

void main() {
  const sampleLatestJson = '''
{
  "Infogempa": {
    "gempa": {
      "Tanggal": "16 Feb 2026",
      "Jam": "20:15:30 WIB",
      "DateTime": "2026-02-16T13:15:30+00:00",
      "Coordinates": "-6.89,109.67",
      "Lintang": "6.89 LS",
      "Bujur": "109.67 BT",
      "Magnitude": "5.4",
      "Kedalaman": "10 km",
      "Wilayah": "18 km TimurLaut Pekalongan",
      "Potensi": "Tidak berpotensi tsunami",
      "Dirasakan": "III Pekalongan, II Batang"
    }
  }
}
''';

  const sampleFeltJson = '''
{
  "Infogempa": {
    "gempa": [
      {
        "Tanggal": "16 Feb 2026",
        "Jam": "20:15:30 WIB",
        "DateTime": "2026-02-16T13:15:30+00:00",
        "Coordinates": "-6.89,109.67",
        "Lintang": "6.89 LS",
        "Bujur": "109.67 BT",
        "Magnitude": "5.4",
        "Kedalaman": "10 km",
        "Wilayah": "18 km TimurLaut Pekalongan",
        "Potensi": "Tidak berpotensi tsunami",
        "Dirasakan": "III Pekalongan, II Batang"
      },
      {
        "Tanggal": "15 Feb 2026",
        "Jam": "07:05:10 WITA",
        "DateTime": "2026-02-14T23:05:10+00:00",
        "Coordinates": "-8.65,115.22",
        "Lintang": "8.65 LS",
        "Bujur": "115.22 BT",
        "Magnitude": "4,2",
        "Kedalaman": "12,5 km",
        "Wilayah": "12 km Barat Daya Denpasar",
        "Potensi": "-",
        "Dirasakan": "-"
      },
      {
        "Tanggal": "",
        "Jam": "",
        "Magnitude": "invalid"
      }
    ]
  }
}
''';

  group('BmkgEarthquakeService parsing', () {
    test('parses valid autogempa.json into EarthquakeModel', () {
      final service = BmkgEarthquakeService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      final model = service.parseLatestEarthquakeJson(sampleLatestJson);

      expect(model.id, 'bmkg_2026-02-16T13:15:30+00:00_5.4_-6.89,109.67');
      expect(model.location, '18 km TimurLaut Pekalongan');
      expect(model.region, '6.89 LS, 109.67 BT');
      expect(model.magnitude, 5.4);
      expect(model.formattedMagnitude, 'M 5.4');
      expect(model.depth, 10.0);
      expect(model.formattedDepth, '10 km');
      expect(model.formattedDateTime, '16 Feb 2026, 20:15 WIB');
      expect(model.tsunamiPotential, 'Tidak berpotensi tsunami');
      expect(model.impact, 'Dirasakan: III Pekalongan, II Batang');
      expect(model.hasValidCoordinates, isTrue);
      expect(model.latitude, -6.89);
      expect(model.longitude, 109.67);
      expect(model.source, BmkgEarthquakeService.bmkgSourceLabel);
    });

    test('parses valid gempadirasakan.json and skips malformed item', () {
      final service = BmkgEarthquakeService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      final list = service.parseFeltEarthquakesJson(sampleFeltJson);

      expect(list.length, 2);
      expect(list[1].magnitude, 4.2);
      expect(list[1].depth, 12.5);
      expect(list[1].formattedDepth, '12.5 km');
      expect(list[1].tsunamiPotential, isNull);
      expect(
        list[1].displayTsunamiPotential,
        'Belum ada informasi potensi tsunami',
      );
      expect(list[1].impact, 'Belum ada laporan dampak dirasakan.');
      expect(list[1].formattedDateTime, '15 Feb 2026, 07:05 WITA');
    });

    test('throws BmkgServiceException for invalid JSON and missing fields', () {
      final service = BmkgEarthquakeService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      expect(
        () => service.parseLatestEarthquakeJson('not-json'),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseLatestEarthquakeJson('[]'),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseLatestEarthquakeJson('{"Infogempa":{}}'),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseLatestEarthquakeJson(
          jsonEncode({'Infogempa': {'gempa': []}}),
        ),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseFeltEarthquakesJson(
          jsonEncode({'Infogempa': {'gempa': {}}}),
        ),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseEarthquakeItem({
          'Tanggal': '16 Feb 2026',
          'Jam': '20:15:30 WIB',
          'Magnitude': '0',
        }),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseEarthquakeItem({
          'Magnitude': '5.0',
        }),
        throwsA(isA<BmkgServiceException>()),
      );
      expect(
        () => service.parseFeltEarthquakesJson(
          jsonEncode({
            'Infogempa': {
              'gempa': [
                {'Magnitude': 'invalid'},
              ],
            },
          }),
        ),
        throwsA(isA<BmkgServiceException>()),
      );
    });

    test('handles invalid coordinates safely as null', () {
      final service = BmkgEarthquakeService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      final model = service.parseEarthquakeItem({
        'Tanggal': '16 Feb 2026',
        'Jam': '20:15:30 WIB',
        'Magnitude': '4.5',
        'Coordinates': '999,abc',
      });

      expect(model.hasValidCoordinates, isFalse);
      expect(model.latitude, isNull);
      expect(model.longitude, isNull);
    });
  });

  group('BmkgEarthquakeService network errors', () {
    test('throws BmkgServiceException on non-200 status and empty body', () async {
      final errorService = BmkgEarthquakeService(
        client: MockClient((_) async => http.Response('Server error', 500)),
      );
      await expectLater(
        errorService.fetchLatestEarthquake(),
        throwsA(isA<BmkgServiceException>()),
      );

      final emptyService = BmkgEarthquakeService(
        client: MockClient((_) async => http.Response('   ', 200)),
      );
      await expectLater(
        emptyService.fetchLatestEarthquake(),
        throwsA(isA<BmkgServiceException>()),
      );
    });

    test('throws BmkgServiceException on timeout, socket, and client errors',
        () async {
      final timeoutService = BmkgEarthquakeService(
        timeout: const Duration(milliseconds: 20),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return http.Response(sampleLatestJson, 200);
        }),
      );
      await expectLater(
        timeoutService.fetchLatestEarthquake(),
        throwsA(isA<BmkgServiceException>()),
      );

      final socketService = BmkgEarthquakeService(
        client: MockClient((_) async {
          throw const SocketException('No internet');
        }),
      );
      await expectLater(
        socketService.fetchLatestEarthquake(),
        throwsA(isA<BmkgServiceException>()),
      );

      final clientService = BmkgEarthquakeService(
        client: MockClient((_) async {
          throw http.ClientException('Connection reset');
        }),
      );
      await expectLater(
        clientService.fetchFeltEarthquakes(),
        throwsA(isA<BmkgServiceException>()),
      );
    });
  });

  group('EarthquakeRepository BMKG integration', () {
    test('deduplicates latest and felt BMKG data and preserves simulation data',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.toString() ==
            BmkgEarthquakeService.latestEarthquakeUrl) {
          return http.Response(sampleLatestJson, 200);
        }
        if (request.url.toString() ==
            BmkgEarthquakeService.feltEarthquakesUrl) {
          return http.Response(sampleFeltJson, 200);
        }
        return http.Response('Not found', 404);
      });

      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(client: mockClient),
      );

      // Data simulasi/CRUD Admin tetap utuh.
      expect(repo.getEarthquakes().length, 2);

      final bmkgList = await repo.fetchBmkgEarthquakes();
      expect(bmkgList.length, 2);
      expect(bmkgList.first.location, '18 km TimurLaut Pekalongan');
      expect(bmkgList.last.location, '12 km Barat Daya Denpasar');

      // Data simulasi tetap tidak berubah setelah fetch BMKG.
      expect(repo.getEarthquakes().length, 2);
    });

    test('wraps BmkgServiceException into EarthquakeRepositoryException',
        () async {
      final mockClient = MockClient(
        (_) async => http.Response('Service unavailable', 503),
      );
      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(client: mockClient),
      );

      await expectLater(
        repo.fetchLatestBmkgEarthquake(),
        throwsA(isA<EarthquakeRepositoryException>()),
      );
    });

    test('sorts WIB and WITA earthquakes accurately by UTC instant', () async {
      // WITA 20:00:00 = 12:00:00 UTC (lebih lama)
      // WIB  19:30:00 = 12:30:00 UTC (lebih baru)
      final latestJson = jsonEncode({
        'Infogempa': {
          'gempa': {
            'Tanggal': '16 Feb 2026',
            'Jam': '20:00:00 WITA',
            'DateTime': '2026-02-16T12:00:00+00:00',
            'Coordinates': '-8.65,115.22',
            'Magnitude': '4.5',
            'Wilayah': 'Gempa WITA',
          },
        },
      });
      final feltJson = jsonEncode({
        'Infogempa': {
          'gempa': [
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '19:30:00 WIB',
              'DateTime': '2026-02-16T12:30:00+00:00',
              'Coordinates': '-6.20,106.85',
              'Magnitude': '5.0',
              'Wilayah': 'Gempa WIB',
            },
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '19:50:00 WITA',
              'Coordinates': '-8.50,115.10',
              'Magnitude': '4.3',
              'Wilayah': 'Gempa WITA Tanpa ISO',
            },
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '19:20:00 WIB',
              'Coordinates': '-6.10,106.80',
              'Magnitude': '4.1',
              'Wilayah': 'Gempa WIB Tanpa ISO',
            },
          ],
        },
      });

      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(
          client: MockClient((request) async {
            if (request.url.toString() ==
                BmkgEarthquakeService.latestEarthquakeUrl) {
              return http.Response(latestJson, 200);
            }
            return http.Response(feltJson, 200);
          }),
        ),
      );

      final result = await repo.fetchBmkgEarthquakes();

      expect(
        result.map((e) => e.location).toList(),
        [
          'Gempa WIB',
          'Gempa WIB Tanpa ISO',
          'Gempa WITA',
          'Gempa WITA Tanpa ISO',
        ],
      );
      // Format tampilan tetap waktu lokal beserta label zona waktu.
      expect(result[0].formattedDateTime, '16 Feb 2026, 19:30 WIB');
      expect(result[2].formattedDateTime, '16 Feb 2026, 20:00 WITA');
    });

    test('sorts WIB and WIT earthquakes accurately by UTC instant', () async {
      // WIT 21:00:00 = 12:00:00 UTC (lebih lama)
      // WIB 19:30:00 = 12:30:00 UTC (lebih baru)
      final latestJson = jsonEncode({
        'Infogempa': {
          'gempa': {
            'Tanggal': '16 Feb 2026',
            'Jam': '21:00:00 WIT',
            'DateTime': '2026-02-16T12:00:00+00:00',
            'Coordinates': '-3.69,128.18',
            'Magnitude': '5.1',
            'Wilayah': 'Gempa WIT',
          },
        },
      });
      final feltJson = jsonEncode({
        'Infogempa': {
          'gempa': [
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '19:30:00 WIB',
              'DateTime': '2026-02-16T12:30:00+00:00',
              'Coordinates': '-6.20,106.85',
              'Magnitude': '4.8',
              'Wilayah': 'Gempa WIB',
            },
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '20:50:00 WIT',
              'Coordinates': '-3.70,128.20',
              'Magnitude': '4.6',
              'Wilayah': 'Gempa WIT Tanpa ISO',
            },
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '19:20:00 WIB',
              'Coordinates': '-6.25,106.90',
              'Magnitude': '4.2',
              'Wilayah': 'Gempa WIB Tanpa ISO',
            },
          ],
        },
      });

      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(
          client: MockClient((request) async {
            if (request.url.toString() ==
                BmkgEarthquakeService.latestEarthquakeUrl) {
              return http.Response(latestJson, 200);
            }
            return http.Response(feltJson, 200);
          }),
        ),
      );

      final result = await repo.fetchBmkgEarthquakes();

      expect(
        result.map((e) => e.location).toList(),
        [
          'Gempa WIB',
          'Gempa WIB Tanpa ISO',
          'Gempa WIT',
          'Gempa WIT Tanpa ISO',
        ],
      );
      expect(result[0].formattedDateTime, '16 Feb 2026, 19:30 WIB');
      expect(result[2].formattedDateTime, '16 Feb 2026, 21:00 WIT');
    });

    test('sorts earthquakes in the same minute by seconds descending',
        () async {
      final latestJson = jsonEncode({
        'Infogempa': {
          'gempa': {
            'Tanggal': '16 Feb 2026',
            'Jam': '20:15:10 WIB',
            'DateTime': '2026-02-16T13:15:10+00:00',
            'Coordinates': '-6.89,109.67',
            'Magnitude': '4.4',
            'Wilayah': 'Gempa Detik 10',
          },
        },
      });
      final feltJson = jsonEncode({
        'Infogempa': {
          'gempa': [
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '20:15:45 WIB',
              'DateTime': '2026-02-16T13:15:45+00:00',
              'Coordinates': '-6.90,109.70',
              'Magnitude': '4.9',
              'Wilayah': 'Gempa Detik 45',
            },
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '20:15:30 WIB',
              'Coordinates': '-6.92,109.72',
              'Magnitude': '4.7',
              'Wilayah': 'Gempa Detik 30 Tanpa ISO',
            },
            {
              'Tanggal': '16 Feb 2026',
              'Jam': '20:15:05 WIB',
              'Coordinates': '-6.95,109.75',
              'Magnitude': '4.1',
              'Wilayah': 'Gempa Detik 05 Tanpa ISO',
            },
          ],
        },
      });

      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(
          client: MockClient((request) async {
            if (request.url.toString() ==
                BmkgEarthquakeService.latestEarthquakeUrl) {
              return http.Response(latestJson, 200);
            }
            return http.Response(feltJson, 200);
          }),
        ),
      );

      final result = await repo.fetchBmkgEarthquakes();

      expect(
        result.map((e) => e.location).toList(),
        [
          'Gempa Detik 45',
          'Gempa Detik 30 Tanpa ISO',
          'Gempa Detik 10',
          'Gempa Detik 05 Tanpa ISO',
        ],
      );
      expect(result.first.formattedDateTime, '16 Feb 2026, 20:15 WIB');
    });
  });
}
