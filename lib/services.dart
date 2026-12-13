import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'data.dart';

// FILE services.dart
// Isi: semua komunikasi ke luar aplikasi (REST API BMKG, REST API Supabase, GPS).
// Semua fungsi memakai Future + async + await.

class ApiException implements Exception {
  final String pesan;
  ApiException(this.pesan);

  @override
  String toString() => pesan;
}

// ============================================================
// REST API 1: BMKG (read-only)
// ============================================================
class BmkgService {
  static const _base = 'https://data.bmkg.go.id/DataMKG/TEWS/';

  /// GET satu file JSON BMKG. autogempa = satu objek, lainnya = list.
  static Future<List<GempaModel>> _ambil(String file) async {
    final res = await http
        .get(Uri.parse('$_base$file'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw ApiException('BMKG menjawab dengan kode ${res.statusCode}');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final g = body['Infogempa']['gempa'];
    final list = g is List ? g : [g];
    return list
        .map((e) => GempaModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Ambil 3 endpoint sekaligus, gabungkan, buang duplikat, urutkan terbaru.
  static Future<List<GempaModel>> ambilSemua() async {
    final hasil = await Future.wait([
      _ambil('autogempa.json'),
      _ambil('gempaterkini.json'),
      _ambil('gempadirasakan.json'),
    ]);
    final unik = <String, GempaModel>{};
    for (final list in hasil) {
      for (final g in list) {
        final lama = unik[g.id];
        // jika data sama muncul lagi, utamakan yang punya keterangan "dirasakan"
        if (lama == null || (lama.dirasakan.isEmpty && g.dirasakan.isNotEmpty)) {
          unik[g.id] = g;
        }
      }
    }
    return unik.values.toList()..sort((a, b) => b.waktu.compareTo(a.waktu));
  }
}

// ============================================================
// REST API 2: Supabase (CRUD laporan)
// ============================================================
class LaporanService {
  
 static const _baseUrl = 'https://yavaxdpqlbitolwepcdn.supabase.co';
 static const _apiKey = 'sb_publishable_oCjARxmCTVNMjSz_4p5z5A_SKtOKwK3';


  static const _timeout = Duration(seconds: 15);

  static void _pastikan() {
    if (!_baseUrl.startsWith('https://') || !_baseUrl.contains('.supabase.co')) {
      throw ApiException(
          'Project URL Supabase belum diisi. Ubah _baseUrl di services.dart');
    }
  }

  static Uri _uri([Map<String, String>? query]) =>
      Uri.parse('$_baseUrl/rest/v1/laporan').replace(queryParameters: query);

  static Map<String, String> get _headers => {
        'apikey': _apiKey,
        // key lama (JWT) wajib dikirim juga sebagai Bearer; key baru (sb_...) cukup apikey
        if (!_apiKey.startsWith('sb_')) 'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  static dynamic _cek(http.Response r) {
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw ApiException('Server menolak permintaan (kode ${r.statusCode})');
    }
    return r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
  }

  static LaporanModel _satu(dynamic body) =>
      LaporanModel.fromJson(Map<String, dynamic>.from((body as List).first));

  // ---------- READ: laporan milik perangkat ini ----------
  static Future<List<LaporanModel>> ambilMilik(String deviceId) async {
    _pastikan();
    final res = await http
        .get(
          _uri({'device_id': 'eq.$deviceId', 'order': 'created_at.desc'}),
          headers: _headers,
        )
        .timeout(_timeout);
    return (_cek(res) as List)
        .map((e) => LaporanModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // ---------- READ: skala semua laporan untuk satu gempa ----------
  static Future<List<int>> ambilSkala(String idGempa) async {
    _pastikan();
    final res = await http
        .get(
          _uri({'id_gempa': 'eq.$idGempa', 'select': 'skala'}),
          headers: _headers,
        )
        .timeout(_timeout);
    return (_cek(res) as List).map((e) => (e['skala'] as num).toInt()).toList();
  }

  // ---------- CREATE ----------
  static Future<LaporanModel> buat(LaporanModel l) async {
    _pastikan();
    final res = await http
        .post(_uri(), headers: _headers, body: jsonEncode(l.toJson()))
        .timeout(_timeout);
    return _satu(_cek(res));
  }

  // ---------- UPDATE ----------
  static Future<LaporanModel> ubah(int id, LaporanModel l) async {
    _pastikan();
    final res = await http
        .patch(
          _uri({'id': 'eq.$id'}),
          headers: _headers,
          body: jsonEncode(l.toJson()),
        )
        .timeout(_timeout);
    return _satu(_cek(res));
  }

  // ---------- DELETE ----------
  static Future<void> hapus(int id) async {
    _pastikan();
    final res = await http
        .delete(_uri({'id': 'eq.$id'}), headers: _headers)
        .timeout(_timeout);
    _cek(res);
  }
}

// ============================================================
// GPS (fitur tambahan)
// ============================================================
class LokasiService {
  /// Mengembalikan posisi pengguna, atau null jika GPS mati / izin ditolak.
  static Future<Position?> posisi() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      ).timeout(const Duration(seconds: 10));
    } catch (_) {
      return null;
    }
  }

  /// Jarak dua titik dalam km.
  static double jarakKm(double lat1, double lon1, double lat2, double lon2) =>
      Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
}