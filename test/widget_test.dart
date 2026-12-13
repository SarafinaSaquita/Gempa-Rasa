import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gempa_rasa/data.dart';

void main() {
  test('Warna magnitudo sesuai tingkat bahaya', () {
    expect(AppColors.magnitude(3.5), AppColors.green);
    expect(AppColors.magnitude(4.8), AppColors.yellow);
    expect(AppColors.magnitude(5.2), AppColors.orange);
    expect(AppColors.magnitude(6.1), AppColors.red);
  });

  test('Format angka memakai koma', () {
    expect(koma(2.94), '2,9');
  });

  test('GempaModel.fromJson membaca JSON BMKG', () {
    final g = GempaModel.fromJson({
      'DateTime': '2026-11-08T14:14:05+00:00',
      'Tanggal': '08 Nov 2026',
      'Jam': '21:14:05 WIB',
      'Coordinates': '-8.42,112.91',
      'Magnitude': '5.2',
      'Kedalaman': '10 km',
      'Wilayah': 'Pusat gempa di laut 45 km BaratDaya Kab. Malang',
      'Dirasakan': 'III Malang',
    });
    expect(g.magnitude, 5.2);
    expect(g.kedalaman, 10);
    expect(g.lat, -8.42);
    expect(g.lon, 112.91);
  });

  test('LaporanModel.toJson menghasilkan field sesuai tabel', () {
    final l = LaporanModel(
      deviceId: 'abc',
      idGempa: 'g1',
      wilayahGempa: 'Malang',
      magnitudo: 5.2,
      skala: 3,
      kondisi: 'Di dalam rumah',
      kerusakan: 'Tidak ada',
      catatan: 'Lampu bergoyang',
      createdAt: DateTime(2026, 11, 8),
    );
    expect(l.toJson()['skala'], 3);
    expect(l.toJson()['device_id'], 'abc');
  });

  test('Warna skala 5 adalah merah', () {
    expect(AppColors.skala(5), const Color(0xFFE53935));
  });
}