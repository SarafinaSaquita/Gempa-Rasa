import 'dart:async';
import 'dart:io' show SocketException;
import 'dart:math' show Random;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'data.dart';
import 'services.dart';

/// ubah error teknis menjadi pesan yang dimengerti pengguna.
String pesanError(Object e) {
  if (e is SocketException) return 'Tidak ada koneksi internet';
  if (e is TimeoutException) return 'Server terlalu lama merespons';
  if (e is ApiException) return e.pesan;
  if (e is FormatException) return 'Format data dari server tidak sesuai';
  return 'Terjadi kesalahan: $e';
}

void tampilSnack(String judul, String pesan,
    {bool error = false, bool sukses = false}) {
  Get.snackbar(
    judul,
    pesan,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: error
        ? AppColors.red
        : (sukses ? AppColors.green : AppColors.card2),
    colorText: Colors.white,
    margin: const EdgeInsets.all(16),
  );
}

// ============================================================
// SPLASH SCREEN
// ============================================================
class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    // tunggu 2,5 detik lalu pindah ke Beranda (splash dibuang dari tumpukan halaman)
    Future.delayed(const Duration(milliseconds: 2500), () {
      Get.offNamed(Routes.main);
    });
  }
}

// ============================================================
// NAVIGASI BOTTOM BAR
// ============================================================
class NavController extends GetxController {
  final index = 0.obs;
  void ganti(int i) => index.value = i;
}

// ============================================================
// CONTROLLER GEMPA (API BMKG + GPS + filter + sorting)
// ============================================================
class GempaController extends GetxController {
  final gempaList = <GempaModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final filter = 'Semua'.obs;
  final urutan = 'Terbaru'.obs;
  final selected = Rxn<GempaModel>();
  final userLat = Rxn<double>();
  final userLon = Rxn<double>();

  static const filterOptions = ['Semua', 'M 5.0+', 'Dirasakan'];
  static const urutanOptions = {
    'Terbaru': 'Terbaru',
    'Magnitudo': 'Magnitudo terbesar',
    'Jarak': 'Jarak terdekat',
  };

  @override
  void onInit() {
    super.onInit();
    ambilData();
  }

  /// Ambil data dari BMKG: loading -> sukses / error.
  Future<void> ambilData() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      gempaList.assignAll(await BmkgService.ambilSemua());
      _hitungJarak();
    } catch (e) {
      final pesan = pesanError(e);
      if (gempaList.isEmpty) {
        errorMessage.value = pesan;
      } else {
        tampilSnack('Gagal memperbarui', pesan, error: true);
      }
    } finally {
      isLoading.value = false;
    }
    cariLokasi();
  }

  /// GPS -> simpan posisi -> hitung jarak ke tiap gempa.
  Future<void> cariLokasi() async {
    final p = await LokasiService.posisi();
    if (p == null) return;
    userLat.value = p.latitude;
    userLon.value = p.longitude;
    _hitungJarak();
  }

  void _hitungJarak() {
    final la = userLat.value;
    final lo = userLon.value;
    if (la == null || lo == null) return;
    final baru = gempaList
        .map((g) => g.copyWith(jarakKm: LokasiService.jarakKm(la, lo, g.lat, g.lon)))
        .toList();
    gempaList.assignAll(baru);
    for (final g in baru) {
      if (g.id == selected.value?.id) selected.value = g;
    }
  }

  /// Gempa terbaru (kartu besar).
  GempaModel? get terbaru => gempaList.isEmpty ? null : gempaList.first;

  /// Daftar gempa sesudah filter + sorting.
  List<GempaModel> get daftar {
    var data = gempaList.skip(1).toList();
    if (filter.value == 'M 5.0+') {
      data = data.where((g) => g.magnitude >= 5.0).toList();
    } else if (filter.value == 'Dirasakan') {
      data = data.where((g) => g.dirasakan.isNotEmpty).toList();
    }
    if (urutan.value == 'Magnitudo') {
      data.sort((a, b) => b.magnitude.compareTo(a.magnitude));
    } else if (urutan.value == 'Jarak') {
      data.sort((a, b) =>
          (a.jarakKm ?? double.infinity).compareTo(b.jarakKm ?? double.infinity));
    }
    return data;
  }

  void setFilter(String f) => filter.value = f;

  Future<void> setUrutan(String u) async {
    urutan.value = u;
    if (u == 'Jarak' && userLat.value == null) {
      await cariLokasi();
      if (userLat.value == null) {
        tampilSnack(
          'Lokasi tidak tersedia',
          'Aktifkan GPS dan izinkan lokasi agar bisa mengurutkan berdasarkan jarak.',
          error: true,
        );
      }
    }
  }

  void bukaDetail(GempaModel g) {
    selected.value = g;
    Get.find<LaporanController>().muatStatistik(g.id);
    Get.toNamed(Routes.detail);
  }
}

// ============================================================
// CONTROLLER LAPORAN (CRUD ke Supabase + form + validasi)
// ============================================================
class LaporanController extends GetxController {
  final laporanList = <LaporanModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final isSaving = false.obs;

  // statistik laporan warga untuk halaman detail
  final statSkala = <int>[].obs;
  final statLoading = false.obs;

  // state form
  final skala = 3.obs;
  final kondisi = kondisiOptions.first.obs;
  final kerusakan = kerusakanOptions.first.obs;
  final catatanC = TextEditingController();
  final formKey = GlobalKey<FormState>();

  LaporanModel? editing;
  GempaModel? targetGempa;
  late final String deviceId;

  @override
  void onInit() {
    super.onInit();
    // device_id dibuat sekali lalu disimpan di perangkat (pengganti login)
    final box = GetStorage();
    var id = box.read<String>('device_id');
    if (id == null) {
      final waktu = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
      final acak = Random().nextInt(1 << 31).toRadixString(36);
      id = '$waktu$acak';
      box.write('device_id', id);
    }
    deviceId = id;
    muat();
  }

  @override
  void onClose() {
    catatanC.dispose();
    super.onClose();
  }

  // ---------- statistik ----------
  Map<int, int> get distribusi {
    final m = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final s in statSkala) {
      m[s] = (m[s] ?? 0) + 1;
    }
    return m;
  }

  double get rataStat =>
      statSkala.isEmpty ? 0 : statSkala.reduce((a, b) => a + b) / statSkala.length;

  double get rataSkala => laporanList.isEmpty
      ? 0
      : laporanList.map((l) => l.skala).reduce((a, b) => a + b) / laporanList.length;

  Future<void> muatStatistik(String idGempa) async {
    statLoading.value = true;
    try {
      statSkala.assignAll(await LaporanService.ambilSkala(idGempa));
    } catch (_) {
      statSkala.clear();
    } finally {
      statLoading.value = false;
    }
  }

  // ---------- READ ----------
  Future<void> muat() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      laporanList.assignAll(await LaporanService.ambilMilik(deviceId));
    } catch (e) {
      final pesan = pesanError(e);
      if (laporanList.isEmpty) {
        errorMessage.value = pesan;
      } else {
        tampilSnack('Gagal memperbarui', pesan, error: true);
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ---------- FORM ----------
  bool get modeEdit => editing != null;

  String get wilayahTarget => editing?.wilayahGempa ?? targetGempa?.wilayah ?? '-';

  double get magnitudoTarget => editing?.magnitudo ?? targetGempa?.magnitude ?? 0;

  void bukaForm({GempaModel? gempa, LaporanModel? edit}) {
    editing = edit;
    targetGempa = gempa;
    skala.value = edit?.skala ?? 3;
    kondisi.value = edit?.kondisi ?? kondisiOptions.first;
    kerusakan.value = edit?.kerusakan ?? kerusakanOptions.first;
    catatanC.text = edit?.catatan ?? '';
    Get.toNamed(Routes.form);
  }

  String? validasiCatatan(String? v) {
    if (v == null || v.trim().length < 10) {
      return 'Catatan minimal 10 karakter';
    }
    return null;
  }

  // ---------- CREATE & UPDATE ----------
  Future<void> simpan() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isSaving.value) return;
    isSaving.value = true;
    try {
      final gc = Get.find<GempaController>();
      final data = LaporanModel(
        id: editing?.id,
        deviceId: deviceId,
        idGempa: editing?.idGempa ?? targetGempa?.id ?? '',
        wilayahGempa: wilayahTarget,
        magnitudo: magnitudoTarget,
        skala: skala.value,
        kondisi: kondisi.value,
        kerusakan: kerusakan.value,
        catatan: catatanC.text.trim(),
        lat: gc.userLat.value,
        lon: gc.userLon.value,
        createdAt: editing?.createdAt ?? DateTime.now(),
      );

      final pesan = modeEdit ? 'Laporan diperbarui' : 'Laporan terkirim';
      if (editing == null) {
        // POST
        laporanList.insert(0, await LaporanService.buat(data));
      } else {
        // PATCH
        final baru = await LaporanService.ubah(editing!.id!, data);
        final i = laporanList.indexWhere((l) => l.id == editing!.id);
        if (i >= 0) laporanList[i] = baru;
      }
      Get.until((r) => r.settings.name == Routes.main);
      Get.find<NavController>().ganti(1);
      tampilSnack('Berhasil', pesan, sukses: true);
    } catch (e) {
      tampilSnack('Gagal menyimpan', pesanError(e), error: true);
    } finally {
      isSaving.value = false;
    }
  }

  // ---------- DELETE ----------
  Future<bool> konfirmasiHapus() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Hapus laporan?'),
        content: const Text('Laporan yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  /// Hapus di server (DELETE). Mengembalikan true jika berhasil.
  Future<bool> hapusDariServer(LaporanModel l) async {
    try {
      await LaporanService.hapus(l.id!);
      return true;
    } catch (e) {
      tampilSnack('Gagal menghapus', pesanError(e), error: true);
      return false;
    }
  }

  void hapusDariDaftar(LaporanModel l) {
    laporanList.removeWhere((x) => x.id == l.id);
    tampilSnack('Dihapus', 'Laporan berhasil dihapus', error: true);
  }
}