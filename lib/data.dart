import 'package:flutter/material.dart';

// FILE data.dart
// Isi: warna, konstanta, helper, nama route, dan MODEL (JSON <-> objek).

// ============================================================
// WARNA
// ============================================================
class AppColors {
  static const bg = Color(0xFF121212);
  static const card = Color(0xFF1E1E1E);
  static const card2 = Color(0xFF2A2A2A);
  static const line = Color(0xFF3A3A3A);
  static const orange = Color(0xFFFF6D00);
  static const orangeBg = Color(0xFF2E1A0B);
  static const red = Color(0xFFE53935);
  static const green = Color(0xFF43A047);
  static const lime = Color(0xFF9CCC65);
  static const yellow = Color(0xFFFDD835);
  static const muted = Color(0xFFA0A0A0);

  /// Warna magnitudo: hijau < 4, kuning 4-4.9, oranye 5-5.9, merah >= 6.
  static Color magnitude(double m) {
    if (m < 4) return green;
    if (m < 5) return yellow;
    if (m < 6) return orange;
    return red;
  }

  /// Warna skala guncangan 1-5.
  static Color skala(int s) {
    switch (s) {
      case 1:
        return green;
      case 2:
        return lime;
      case 3:
        return yellow;
      case 4:
        return orange;
      default:
        return red;
    }
  }
}

// ============================================================
// KONSTANTA & HELPER
// ============================================================
const kondisiOptions = ['Di dalam rumah', 'Luar ruangan', 'Di kendaraan', 'Lantai atas'];
const kerusakanOptions = ['Tidak ada', 'Ringan', 'Berat'];

const skalaLabel = <int, String>{
  1: 'Nyaris tidak terasa',
  2: 'Ringan',
  3: 'Sedang',
  4: 'Kuat',
  5: 'Sangat kuat',
};

const skalaDesc = <int, String>{
  1: 'Hanya terasa oleh sebagian orang yang sedang diam',
  2: 'Getaran lemah, benda gantung bergoyang pelan',
  3: 'Terasa jelas di dalam ruangan, jendela bergetar',
  4: 'Sulit berdiri, barang jatuh, orang berlarian keluar',
  5: 'Terjadi kerusakan bangunan atau perabot berat bergeser',
};

const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String two(int n) => n.toString().padLeft(2, '0');

/// Contoh: 8 Nov 2026 · 21:20
String formatWaktu(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]} ${d.year} · ${two(d.hour)}:${two(d.minute)}';

/// 2.9 -> "2,9"
String koma(double v, [int digits = 1]) => v.toStringAsFixed(digits).replaceAll('.', ',');

/// Nama route (halaman) untuk navigasi GetX.
abstract class Routes {
  static const splash = '/splash';
  static const main = '/';
  static const detail = '/detail';
  static const form = '/form';
}

// ============================================================
// MODEL GEMPA (data dari API BMKG)
// ============================================================
double _angka(dynamic v) =>
    double.tryParse(v.toString().replaceAll(RegExp(r'[^0-9.\-]'), '')) ?? 0;

/// "8.42 LS" -> -8.42 ; "112.91 BT" -> 112.91
double _koor(dynamic v) {
  final s = v.toString().toUpperCase();
  final n = _angka(s.replaceAll('-', ''));
  return (s.contains('LS') || s.contains('BB')) ? -n : n;
}

class GempaModel {
  final String id; // field DateTime BMKG (unik)
  final String tanggal;
  final String jam;
  final String wilayah;
  final double magnitude;
  final double kedalaman; // km
  final double lat;
  final double lon;
  final String dirasakan; // kosong jika tidak ada
  final DateTime waktu;
  final double? jarakKm; // diisi setelah GPS didapat

  const GempaModel({
    required this.id,
    required this.tanggal,
    required this.jam,
    required this.wilayah,
    required this.magnitude,
    required this.kedalaman,
    required this.lat,
    required this.lon,
    required this.waktu,
    this.dirasakan = '',
    this.jarakKm,
  });

  /// JSON BMKG -> objek GempaModel
  factory GempaModel.fromJson(Map<String, dynamic> j) {
    final koor = (j['Coordinates'] ?? '').toString().split(',');
    final lat = koor.length == 2 ? double.tryParse(koor[0].trim()) : null;
    final lon = koor.length == 2 ? double.tryParse(koor[1].trim()) : null;
    final dt = (j['DateTime'] ?? '').toString();
    return GempaModel(
      id: dt.isEmpty ? '${j['Tanggal']}${j['Jam']}' : dt,
      tanggal: (j['Tanggal'] ?? '').toString(),
      jam: (j['Jam'] ?? '').toString(),
      wilayah: (j['Wilayah'] ?? '-').toString(),
      magnitude: _angka(j['Magnitude'] ?? 0),
      kedalaman: _angka(j['Kedalaman'] ?? 0),
      lat: lat ?? _koor(j['Lintang'] ?? ''),
      lon: lon ?? _koor(j['Bujur'] ?? ''),
      dirasakan: (j['Dirasakan'] ?? '').toString(),
      waktu: DateTime.tryParse(dt)?.toLocal() ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Objek -> JSON (format mengikuti BMKG)
  Map<String, dynamic> toJson() => {
        'DateTime': id,
        'Tanggal': tanggal,
        'Jam': jam,
        'Coordinates': '$lat,$lon',
        'Magnitude': '$magnitude',
        'Kedalaman': '${kedalaman.round()} km',
        'Wilayah': wilayah,
        'Dirasakan': dirasakan,
      };

  GempaModel copyWith({double? jarakKm}) => GempaModel(
        id: id,
        tanggal: tanggal,
        jam: jam,
        wilayah: wilayah,
        magnitude: magnitude,
        kedalaman: kedalaman,
        lat: lat,
        lon: lon,
        waktu: waktu,
        dirasakan: dirasakan,
        jarakKm: jarakKm ?? this.jarakKm,
      );

  String get koordinat =>
      '${lat.abs().toStringAsFixed(2)} ${lat < 0 ? 'LS' : 'LU'} · '
      '${lon.abs().toStringAsFixed(2)} ${lon < 0 ? 'BB' : 'BT'}';
}

// ============================================================
// MODEL LAPORAN (data dari API Supabase)
// ============================================================
class LaporanModel {
  final int? id; // dibuat otomatis oleh server
  final String deviceId;
  final String idGempa;
  final String wilayahGempa;
  final double magnitudo;
  final int skala; // 1-5
  final String kondisi;
  final String kerusakan;
  final String catatan;
  final double? lat;
  final double? lon;
  final DateTime createdAt;

  const LaporanModel({
    this.id,
    required this.deviceId,
    required this.idGempa,
    required this.wilayahGempa,
    required this.magnitudo,
    required this.skala,
    required this.kondisi,
    required this.kerusakan,
    required this.catatan,
    this.lat,
    this.lon,
    required this.createdAt,
  });

  /// JSON Supabase -> objek LaporanModel
  factory LaporanModel.fromJson(Map<String, dynamic> j) => LaporanModel(
        id: (j['id'] as num?)?.toInt(),
        deviceId: j['device_id'] as String,
        idGempa: j['id_gempa'] as String,
        wilayahGempa: j['wilayah_gempa'] as String,
        magnitudo: (j['magnitudo'] as num).toDouble(),
        skala: (j['skala'] as num).toInt(),
        kondisi: j['kondisi'] as String,
        kerusakan: j['kerusakan'] as String,
        catatan: j['catatan'] as String,
        lat: (j['lat'] as num?)?.toDouble(),
        lon: (j['lon'] as num?)?.toDouble(),
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
      );

  /// Objek -> JSON untuk dikirim (POST / PATCH)
  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'id_gempa': idGempa,
        'wilayah_gempa': wilayahGempa,
        'magnitudo': magnitudo,
        'skala': skala,
        'kondisi': kondisi,
        'kerusakan': kerusakan,
        'catatan': catatan,
        'lat': lat,
        'lon': lon,
      };
}