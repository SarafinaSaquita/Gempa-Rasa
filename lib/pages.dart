import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers.dart';
import 'data.dart';

// FILE pages.dart
// Semua tampilan (View). Obx membangun ulang tampilan saat variabel .obs berubah.

// ============================================================
// GAYA & WIDGET BANTU
// ============================================================
const _w5 = FontWeight.w500, _w6 = FontWeight.w600, _w7 = FontWeight.w700;

TextStyle _t(double size,
        {FontWeight w = FontWeight.w400, Color c = Colors.white, double? ls, double? h}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, letterSpacing: ls, height: h);

BoxDecoration _box(Color c, double r, {Color? border, double bw = 1}) => BoxDecoration(
      color: c,
      borderRadius: BorderRadius.circular(r),
      border: border == null ? null : Border.all(color: border, width: bw),
    );

Widget _ikon(IconData i, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(i, size: 13, color: AppColors.muted),
        const SizedBox(width: 4),
        Text(t, style: _t(12, c: AppColors.muted)),
      ],
    );

/// Chip pilihan (filter, kondisi, kerusakan).
class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool center;
  const AppChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap,
      this.center = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          alignment: center ? Alignment.center : null,
          decoration: _box(selected ? AppColors.orange : AppColors.card2, 99),
          child: Text(label,
              textAlign: TextAlign.center,
              style: _t(13,
                  w: selected ? _w6 : _w5,
                  c: selected ? AppColors.bg : AppColors.muted)),
        ),
      );
}

/// Kotak kecil label + nilai.
class InfoCard extends StatelessWidget {
  final String label;
  final String value;
  const InfoCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: _box(AppColors.card, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: _t(11, c: AppColors.muted)),
            const SizedBox(height: 4),
            Text(value, style: _t(14, w: _w6)),
          ],
        ),
      );
}

/// Tombol utama oranye; menampilkan spinner saat loading.
class ButtonUtama extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  const ButtonUtama({super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.bg,
          disabledBackgroundColor: AppColors.orange.withValues(alpha: 0.5),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.bg))
            : Text(label),
      );
}

/// TAMPILAN LOADING: kotak abu-abu (skeleton) selama data dimuat.
class SkeletonList extends StatelessWidget {
  final int count;
  final double tinggi;
  final bool hero;
  const SkeletonList({super.key, this.count = 3, this.tinggi = 82, this.hero = false});

  Widget _blok(double h) => Container(
      height: h, margin: const EdgeInsets.only(bottom: 10), decoration: _box(AppColors.card, 16));

  @override
  Widget build(BuildContext context) => Column(children: [
        if (hero) _blok(190),
        for (var i = 0; i < count; i++) _blok(tinggi),
      ]);
}

/// TAMPILAN ERROR: pesan + tombol Coba Lagi.
class ErrorView extends StatelessWidget {
  final String judul;
  final String pesan;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.judul, required this.pesan, required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: const Icon(Icons.wifi_off_rounded, color: AppColors.red, size: 40),
            ),
            const SizedBox(height: 16),
            Text(judul, textAlign: TextAlign.center, style: _t(18, w: _w7)),
            const SizedBox(height: 6),
            Text(pesan, textAlign: TextAlign.center, style: _t(13, c: AppColors.muted)),
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.orange,
                side: const BorderSide(color: AppColors.orange, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: onRetry,
              child: const Text('Coba Lagi', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

/// Kartu satu gempa.
class GempaCard extends StatelessWidget {
  final GempaModel gempa;
  final VoidCallback onTap;
  const GempaCard({super.key, required this.gempa, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.magnitude(gempa.magnitude);
    final jarak = gempa.jarakKm == null ? '-' : '${gempa.jarakKm!.round()} km';
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: _box(color.withValues(alpha: 0.15), 12),
                        child: Text(gempa.magnitude.toStringAsFixed(1),
                            style: _t(18, w: _w7, c: color)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(gempa.wilayah,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: _t(14, w: _w5)),
                            const SizedBox(height: 6),
                            Row(children: [
                              _ikon(Icons.access_time, gempa.jam),
                              const SizedBox(width: 14),
                              _ikon(Icons.place_outlined, jarak),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu satu laporan warga.
class LaporanCard extends StatelessWidget {
  final LaporanModel laporan;
  final VoidCallback onTap;
  const LaporanCard({super.key, required this.laporan, required this.onTap});

  Widget _mini(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: _box(AppColors.card2, 99),
        child: Text(t, style: _t(11, c: AppColors.muted)),
      );

  @override
  Widget build(BuildContext context) {
    final color = AppColors.skala(laporan.skala);
    final kerusakan = laporan.kerusakan == 'Tidak ada'
        ? 'Tanpa kerusakan'
        : 'Kerusakan ${laporan.kerusakan.toLowerCase()}';
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
                    child: Text('${laporan.skala}', style: _t(16, w: _w7, c: color)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(laporan.wilayahGempa,
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(14, w: _w5)),
                        const SizedBox(height: 2),
                        Text(formatWaktu(laporan.createdAt),
                            style: _t(11, c: AppColors.muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_outlined, size: 18, color: AppColors.muted),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [_mini(laporan.kondisi), _mini(kerusakan)]),
              const SizedBox(height: 10),
              Text(laporan.catatan,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _t(12, c: const Color(0xFFC8C8C8))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Menu urutan (bottom sheet): Terbaru / Magnitudo / Jarak.
void bukaUrutan(GempaController c) {
  Get.bottomSheet(
    Material(
      color: AppColors.card,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Urutkan gempa', style: _t(16, w: _w6)),
            const SizedBox(height: 8),
            for (final e in GempaController.urutanOptions.entries)
              Obx(() => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(e.value),
                    trailing: c.urutan.value == e.key
                        ? const Icon(Icons.check, color: AppColors.orange)
                        : null,
                    onTap: () {
                      c.setUrutan(e.key);
                      Get.back();
                    },
                  )),
          ],
        ),
      ),
    ),
  );
}

// ============================================================
// HALAMAN UTAMA (bottom navigation)
// ============================================================
class MainPage extends GetView<NavController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) => Obx(
        () => Scaffold(
          body: IndexedStack(
            index: controller.index.value,
            children: const [HomePage(), LaporanSayaPage()],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: controller.index.value,
            onTap: controller.ganti,
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.assignment_outlined),
                  activeIcon: Icon(Icons.assignment),
                  label: 'Laporan Saya'),
            ],
          ),
        ),
      );
}

// ============================================================
// HALAMAN 1: BERANDA (Read data BMKG)
// ============================================================
class HomePage extends GetView<GempaController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.orange,
        backgroundColor: AppColors.card,
        onRefresh: c.ambilData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            _Header(onFilter: () => bukaUrutan(c)),
            const SizedBox(height: 14),
            Obx(() {
              // 1) loading  2) error  3) data
              if (c.isLoading.value && c.gempaList.isEmpty) {
                return const SkeletonList(count: 4, hero: true);
              }
              if (c.errorMessage.value.isNotEmpty && c.gempaList.isEmpty) {
                return ErrorView(
                    judul: 'BMKG tidak dapat diakses',
                    pesan: c.errorMessage.value,
                    onRetry: c.ambilData);
              }
              final g = c.terbaru;
              if (g == null) return const SizedBox.shrink();
              final data = c.daftar;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroCard(gempa: g, onTap: () => c.bukaDetail(g)),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Gempa Terkini', style: _t(16, w: _w6)),
                      GestureDetector(
                        onTap: () => bukaUrutan(c),
                        child: Row(children: [
                          const Icon(Icons.swap_vert, size: 14, color: AppColors.muted),
                          const SizedBox(width: 4),
                          Text(c.urutan.value, style: _t(12, c: AppColors.muted)),
                        ]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: GempaController.filterOptions
                        .map((f) => AppChip(
                            label: f,
                            selected: c.filter.value == f,
                            onTap: () => c.setFilter(f)))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  if (data.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                          child: Text('Tidak ada gempa untuk filter ini',
                              style: _t(14, c: AppColors.muted))),
                    )
                  else
                    for (final x in data)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GempaCard(gempa: x, onTap: () => c.bukaDetail(x)),
                      ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text('Sumber data gempa: BMKG (data.bmkg.go.id)',
                        style: _t(11, c: AppColors.muted)),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onFilter;
  const _Header({required this.onFilter});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.monitor_heart_outlined, color: AppColors.orange, size: 26),
                const SizedBox(width: 8),
                Text('GempaRasa', style: _t(24, w: _w7)),
              ]),
              const SizedBox(height: 2),
              Text('Pantau gempa terkini di sekitarmu', style: _t(13, c: AppColors.muted)),
            ],
          ),
          Material(
            color: AppColors.card2,
            shape: const CircleBorder(),
            child: IconButton(icon: const Icon(Icons.tune, size: 20), onPressed: onFilter),
          ),
        ],
      );
}

class _HeroCard extends StatelessWidget {
  final GempaModel gempa;
  final VoidCallback onTap;
  const _HeroCard({required this.gempa, required this.onTap});

  Widget _meta(IconData i, String t, Color c) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(i, size: 14, color: c),
          const SizedBox(width: 5),
          Text(t, style: _t(12, w: _w5)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final color = AppColors.magnitude(gempa.magnitude);
    final jarak = gempa.jarakKm == null ? '-' : '${gempa.jarakKm!.round()} km darimu';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: _box(AppColors.orangeBg, 20, border: color),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: _box(color.withValues(alpha: 0.2), 99),
                  child: Text('GEMPA TERBARU', style: _t(11, w: _w7, c: color, ls: 0.8)),
                ),
                Text(gempa.jam, style: _t(12, c: AppColors.muted)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(gempa.magnitude.toStringAsFixed(1),
                    style: _t(60, w: _w7, c: color, h: 1.1)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MAGNITUDO', style: _t(11, w: _w6, c: AppColors.muted, ls: 1)),
                      if (gempa.dirasakan.isNotEmpty)
                        Text('Dirasakan: ${gempa.dirasakan}',
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(13, w: _w5)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(gempa.wilayah, style: _t(15, w: _w5)),
            const SizedBox(height: 12),
            Wrap(spacing: 16, runSpacing: 6, children: [
              _meta(Icons.access_time, gempa.jam, color),
              _meta(Icons.arrow_downward, '${gempa.kedalaman.round()} km', color),
              _meta(Icons.place_outlined, jarak, color),
            ]),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN 2: DETAIL GEMPA
// ============================================================
class DetailGempaPage extends StatelessWidget {
  const DetailGempaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gc = Get.find<GempaController>();
    final lap = Get.find<LaporanController>();
    return Obx(() {
      final g = gc.selected.value;
      if (g == null) return const Scaffold();
      final color = AppColors.magnitude(g.magnitude);
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Gempa')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            Center(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.orangeBg,
                  border: Border.all(color: color, width: 4),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(g.magnitude.toStringAsFixed(1),
                        style: _t(48, w: _w7, c: color, h: 1.1)),
                    Text('MAGNITUDO', style: _t(10, w: _w6, c: AppColors.muted, ls: 1)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(g.wilayah, textAlign: TextAlign.center, style: _t(16, w: _w5)),
            const SizedBox(height: 6),
            Text('${g.tanggal} · ${g.jam}',
                textAlign: TextAlign.center, style: _t(13, c: AppColors.muted)),
            const SizedBox(height: 18),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: InfoCard(label: 'Kedalaman', value: '${g.kedalaman.round()} km')),
              const SizedBox(width: 10),
              Expanded(
                  child: InfoCard(
                      label: 'Jarak ke kamu',
                      value: g.jarakKm == null ? '-' : '${g.jarakKm!.round()} km')),
            ]),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: InfoCard(label: 'Koordinat', value: g.koordinat)),
              const SizedBox(width: 10),
              Expanded(
                  child: InfoCard(
                      label: 'Dirasakan', value: g.dirasakan.isEmpty ? '-' : g.dirasakan)),
            ]),
            const SizedBox(height: 14),
            // Laporan warga: data asli dari Supabase
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _box(AppColors.card, 16),
              child: Obx(() {
                final d = lap.distribusi;
                final total = lap.statSkala.length;
                final maks = d.values.fold<int>(1, (a, b) => b > a ? b : a);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Laporan Warga', style: _t(15, w: _w6)),
                        Text('$total laporan', style: _t(13, w: _w6, c: AppColors.orange)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final e in d.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          SizedBox(
                              width: 14,
                              child: Text('${e.key}', style: _t(12, w: _w6, c: AppColors.muted))),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: e.value / maks,
                                minHeight: 8,
                                backgroundColor: AppColors.line,
                                color: AppColors.orange,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(width: 20, child: Text('${e.value}', style: _t(12))),
                        ]),
                      ),
                    Text(
                      lap.statLoading.value
                          ? 'Memuat laporan warga...'
                          : total == 0
                              ? 'Belum ada laporan untuk gempa ini'
                              : 'Rata-rata skala ${koma(lap.rataStat)}',
                      style: _t(12, c: AppColors.muted),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: ButtonUtama(label: 'Saya Merasakannya', onPressed: () => lap.bukaForm(gempa: g)),
          ),
        ),
      );
    });
  }
}

// ============================================================
// HALAMAN 3: FORM LAPORAN (Create & Update)
// ============================================================
class FormLaporanPage extends GetView<LaporanController> {
  const FormLaporanPage({super.key});

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: 1.5),
      );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      appBar: AppBar(title: Text(c.modeEdit ? 'Ubah Laporan' : 'Laporkan Guncangan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Form(
          key: c.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Ringkasan(wilayah: c.wilayahTarget, mag: c.magnitudoTarget),
              const SizedBox(height: 18),
              const _Label('Seberapa kuat guncangannya?', wajib: true),
              const SizedBox(height: 10),
              Obx(() {
                final s = c.skala.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$s · ${skalaLabel[s]}', style: _t(20, w: _w7, c: AppColors.orange)),
                    const SizedBox(height: 2),
                    Text(skalaDesc[s]!, style: _t(12, c: AppColors.muted)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var n = 1; n <= 5; n++)
                          _Langkah(n: n, nilai: s, onTap: () => c.skala.value = n),
                      ],
                    ),
                  ],
                );
              }),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ringan', style: _t(11, c: AppColors.muted)),
                    Text('Sangat kuat', style: _t(11, c: AppColors.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _Label('Kondisi saat gempa', wajib: true),
              const SizedBox(height: 10),
              Obx(() => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kondisiOptions
                        .map((k) => AppChip(
                            label: k,
                            selected: c.kondisi.value == k,
                            onTap: () => c.kondisi.value = k))
                        .toList(),
                  )),
              const SizedBox(height: 18),
              const _Label('Tingkat kerusakan'),
              const SizedBox(height: 10),
              Obx(() => Row(children: [
                    for (var i = 0; i < kerusakanOptions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: AppChip(
                          label: kerusakanOptions[i],
                          selected: c.kerusakan.value == kerusakanOptions[i],
                          center: true,
                          onTap: () => c.kerusakan.value = kerusakanOptions[i],
                        ),
                      ),
                    ],
                  ])),
              const SizedBox(height: 18),
              const _Label('Catatan', wajib: true),
              const SizedBox(height: 10),
              TextFormField(
                controller: c.catatanC,
                maxLines: 4,
                maxLength: 200,
                validator: c.validasiCatatan,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  hintText: 'Ceritakan apa yang kamu rasakan...',
                  hintStyle: const TextStyle(color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.card,
                  border: _border(Colors.transparent),
                  enabledBorder: _border(Colors.transparent),
                  focusedBorder: _border(AppColors.orange),
                  errorBorder: _border(AppColors.red),
                  focusedErrorBorder: _border(AppColors.red),
                ),
              ),
              const SizedBox(height: 12),
              Obx(() => ButtonUtama(
                    label: c.modeEdit ? 'Simpan Perubahan' : 'Kirim Laporan',
                    loading: c.isSaving.value,
                    onPressed: c.simpan,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final bool wajib;
  const _Label(this.text, {this.wajib = false});

  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(
        text: text,
        style: _t(14, w: _w6),
        children: [if (wajib) TextSpan(text: ' *', style: _t(14, c: AppColors.red))],
      ));
}

class _Ringkasan extends StatelessWidget {
  final String wilayah;
  final double mag;
  const _Ringkasan({required this.wilayah, required this.mag});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.magnitude(mag);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _box(AppColors.card, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: _box(color.withValues(alpha: 0.15), 10),
            child: Text(mag.toStringAsFixed(1), style: _t(16, w: _w7, c: color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GEMPA YANG DILAPORKAN',
                    style: _t(10, w: _w6, c: AppColors.muted, ls: 0.8)),
                const SizedBox(height: 2),
                Text(wilayah, style: _t(13, w: _w5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Langkah extends StatelessWidget {
  final int n;
  final int nilai;
  final VoidCallback onTap;
  const _Langkah({required this.n, required this.nilai, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pilih = n == nilai, lewat = n < nilai;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pilih
              ? AppColors.orange
              : lewat
                  ? AppColors.orange.withValues(alpha: 0.25)
                  : AppColors.card2,
          border: pilih ? null : Border.all(color: lewat ? AppColors.orange : AppColors.line),
        ),
        child: Text('$n',
            style: _t(15,
                w: _w7,
                c: pilih ? AppColors.bg : (lewat ? AppColors.orange : AppColors.muted))),
      ),
    );
  }
}

// ============================================================
// HALAMAN 4: LAPORAN SAYA (Read, Update, Delete)
// ============================================================
class LaporanSayaPage extends GetView<LaporanController> {
  const LaporanSayaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.orange,
        backgroundColor: AppColors.card,
        onRefresh: c.muat,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            Text('Laporan Saya', style: _t(24, w: _w7)),
            const SizedBox(height: 2),
            Obx(() => Text('${c.laporanList.length} laporan tersimpan di server',
                style: _t(13, c: AppColors.muted))),
            const SizedBox(height: 14),
            Obx(() => Row(children: [
                  Expanded(child: _Stat(label: 'Total laporan', value: '${c.laporanList.length}')),
                  const SizedBox(width: 10),
                  Expanded(child: _Stat(label: 'Rata-rata skala', value: koma(c.rataSkala))),
                ])),
            const SizedBox(height: 14),
            Obx(() {
              if (c.isLoading.value && c.laporanList.isEmpty) {
                return const SkeletonList(count: 3, tinggi: 130);
              }
              if (c.errorMessage.value.isNotEmpty && c.laporanList.isEmpty) {
                return ErrorView(
                    judul: 'Laporan tidak dapat dimuat',
                    pesan: c.errorMessage.value,
                    onRetry: c.muat);
              }
              if (c.laporanList.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(children: [
                    const Icon(Icons.assignment_outlined, size: 48, color: AppColors.muted),
                    const SizedBox(height: 12),
                    Text('Belum ada laporan', style: _t(16, w: _w6)),
                    const SizedBox(height: 4),
                    Text('Pilih gempa di Beranda lalu tekan "Saya Merasakannya".',
                        textAlign: TextAlign.center, style: _t(13, c: AppColors.muted)),
                  ]),
                );
              }
              return Column(
                children: [
                  for (final l in c.laporanList)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(l.id),
                        direction: DismissDirection.endToStart,
                        // DELETE: konfirmasi dulu, lalu hapus di server
                        confirmDismiss: (_) async =>
                            (await c.konfirmasiHapus()) && (await c.hapusDariServer(l)),
                        onDismissed: (_) => c.hapusDariDaftar(l),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: _box(AppColors.red, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.delete_outline, color: Colors.white),
                              const SizedBox(height: 4),
                              Text('Hapus', style: _t(11, w: _w6)),
                            ],
                          ),
                        ),
                        // UPDATE: ketuk kartu untuk membuka form ubah
                        child: LaporanCard(laporan: l, onTap: () => c.bukaForm(edit: l)),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Center(
                      child: Text('Ketuk untuk mengubah · Geser ke kiri untuk menghapus',
                          style: _t(11, c: AppColors.muted)),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: _box(AppColors.card, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: _t(11, c: AppColors.muted)),
            const SizedBox(height: 2),
            Text(value, style: _t(22, w: _w7, c: AppColors.orange)),
          ],
        ),
      );
}

// ============================================================
// SPLASH SCREEN
// ============================================================
class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // animasi muncul: membesar sambil memudar masuk
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutBack,
          builder: (context, v, child) => Opacity(
            opacity: v.clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.orangeBg,
                  border: Border.all(color: AppColors.orange, width: 3),
                ),
                child: const Icon(Icons.monitor_heart_outlined,
                    size: 56, color: AppColors.orange),
              ),
              const SizedBox(height: 20),
              Text('GempaRasa', style: _t(32, w: _w7)),
              const SizedBox(height: 6),
              Text('Pantau dan laporkan guncangan', style: _t(14, c: AppColors.muted)),
              const SizedBox(height: 32),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.orange),
              ),
            ],
          ),
        ),
      ),
    );
  }
}