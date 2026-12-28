import 'package:flutter/material.dart';

import 'atur_perjalanan.dart' show AturPerjalananPage;
import 'mobile_booking_confir.dart' show BookingConfirmationPage;
import 'models/models.dart';
import 'responsive.dart';
import 'services/draf_service.dart';
import 'services/kecocokan_service.dart';
import 'services/mobil_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

class ReviewPemesananPage extends StatefulWidget {
  const ReviewPemesananPage({super.key});

  static const routeName = '/review_pemesanan';

  @override
  State<ReviewPemesananPage> createState() => _ReviewPemesananPageState();
}

class _ReviewPemesananPageState extends State<ReviewPemesananPage> {
  static const _biru = Color(0xFF155DFC);
  static const _teks = Color(0xFF101828);
  static const _abu = Color(0xFF6A7282);
  static const _garis = Color(0xFFE5E7EB);
  static const _oranye = Color(0xFFCA3500);

  final _drafService = const DrafService();

  DrafPemesanan? _draf; // dibaca dari SQLite (internal)
  bool _memuat = true;
  String? _error;

  bool get _paham => _draf?.setujuKecocokan ?? false;
  bool get _ingatkan => _draf?.ingatkan ?? true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // READ: draf pemesanan dari SQLite.
  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final draf = await _drafService.aktif();
      if (mounted) setState(() => _draf = draf);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  // UPDATE: centang persetujuan dan switch pengingat disimpan ke SQLite.
  Future<void> _simpan(DrafPemesanan baru) async {
    try {
      final hasil = await _drafService.ubah(baru);
      if (mounted) setState(() => _draf = hasil);
    } catch (e) {
      if (mounted) tampilkanPesan(context, 'Gagal menyimpan: $e', gagal: true);
    }
  }

  // UPDATE: memilih kendaraan lain, lalu kecocokan dihitung ulang.
  Future<void> _gantiKendaraan() async {
    final draf = _draf;
    if (draf == null) return;
    final dataMobil = const MobilService().daftar(kecuali: draf.mobil.idMobil);
    final pilihan = await showModalBottomSheet<Mobil>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.7,
        child: FutureBuilder<List<Mobil>>(
          future: dataMobil,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: LoadingView());
            }
            if (snapshot.hasError) {
              return Center(child: ErrorView(pesan: '${snapshot.error}'));
            }
            final daftar = snapshot.data!.where((m) => m.isTersedia()).toList();
            // Mobil berpelat kebalikan ditaruh paling atas sebagai saran.
            daftar.sort((a, b) {
              final sa = a.isPelatGanjil() != draf.mobil.isPelatGanjil() ? 0 : 1;
              final sb = b.isPelatGanjil() != draf.mobil.isPelatGanjil() ? 0 : 1;
              return sa.compareTo(sb);
            });
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Pilih kendaraan lain',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _teks,
                  ),
                ),
                const SizedBox(height: 8),
                for (final mobil in daftar)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        mobil.gambar,
                        width: 64,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.directions_car),
                      ),
                    ),
                    title: Text(mobil.nama),
                    subtitle: Text(
                      '${mobil.noPelat} • ${mobil.labelPelat} • '
                      '${formatRupiah(mobil.hargaPerHari)}/hari',
                    ),
                    onTap: () => Navigator.pop(sheetContext, mobil),
                  ),
              ],
            );
          },
        ),
      ),
    );
    if (pilihan == null || !mounted) return;

    try {
      final baru = await denganLoading(context, () async {
        final diganti = await _drafService.gantiKendaraan(draf, pilihan);
        return hitungDanSimpanKecocokan(diganti);
      });
      if (!mounted) return;
      setState(() => _draf = baru);
      tampilkanPesan(context, 'Kendaraan diganti ke ${pilihan.nama}.');
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    }
  }

  // Kembali ke Atur Perjalanan untuk mengubah tujuan/tanggal/jam.
  void _ubahPerjalanan() {
    var ada = false;
    Navigator.of(context).popUntil((route) {
      if (route.settings.name == AturPerjalananPage.routeName) ada = true;
      return ada || route.isFirst;
    });
    if (!ada) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: AturPerjalananPage.routeName),
          builder: (context) => const AturPerjalananPage(),
        ),
      );
    }
  }

  // DELETE: menghapus draf pemesanan dari SQLite.
  Future<void> _hapusDraf() async {
    final draf = _draf;
    if (draf == null) return;
    final yakin = await tanyaKonfirmasi(
      context,
      judul: 'Hapus draf pemesanan?',
      isi: 'Pemesanan ${draf.mobil.nama} yang sedang disusun akan dihapus '
          'dari perangkat ini.',
      labelYa: 'Hapus',
      labelTidak: 'Batal',
    );
    if (!yakin) return;
    await _drafService.hapus(draf);
    if (!mounted) return;
    tampilkanPesan(context, 'Draf pemesanan dihapus.');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _lanjutPembayaran() async {
    if (!_paham) {
      tampilkanPesan(
        context,
        'Centang pernyataan pemahaman kecocokan terlebih dahulu.',
        gagal: true,
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const BookingConfirmationPage(),
      ),
    );
    if (mounted) _muat();
  }

  /// Hasil cek pertama yang tidak sesuai (untuk kartu peringatan).
  DetailKecocokan? get _masalah {
    for (final d in _draf?.detailKecocokan ?? const <DetailKecocokan>[]) {
      if (!d.isSesuai()) return d;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final draf = _draf;
    if (_memuat || _error != null || draf == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text('Tinjau pemesanan'),
        ),
        body: Center(
          child: _memuat
              ? const LoadingView()
              : _error != null
              ? ErrorView(pesan: _error!, onCobaLagi: _muat)
              : const EmptyView(
                  pesan: 'Tidak ada draf pemesanan yang perlu ditinjau.',
                  icon: Icons.receipt_long_outlined,
                ),
        ),
      );
    }
    final masalah = _masalah;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: _garis)),
              ),
              child: KontenTengah(
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.maybePop(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: _garis),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: _teks,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tinjau pemesanan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _teks,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Langkah 3 dari 3',
                            style: TextStyle(fontSize: 12, color: _abu),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Bantuan',
                      onSelected: (aksi) {
                        if (aksi == 'hapus') {
                          _hapusDraf();
                        } else {
                          tampilkanPesan(
                            context,
                            'Draf tersimpan otomatis di perangkat. Lanjutkan '
                            'ke pembayaran untuk mengirim pesanan.',
                          );
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'bantuan',
                          child: Text('Bantuan'),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Text(
                            'Hapus draf pemesanan',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _garis),
                        ),
                        child: const Icon(
                          Icons.help_outline,
                          color: _teks,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: Responsif.paddingTengah(context),
                children: [
                  InkWell(
                    onTap: _ubahPerjalanan,
                    borderRadius: BorderRadius.circular(16),
                    child: _kartu(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.alt_route,
                            color: _biru,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${draf.kotaAsal} → ${draf.tujuan}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _teks,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${formatRentang(draf.tanggalAmbil, draf.tanggalKembali)}'
                                '  •  ${draf.rentangJam}',
                                style: const TextStyle(fontSize: 12, color: _abu),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.edit_outlined, color: _biru, size: 20),
                      ],
                    ),
                  ),
                  ),
                  const SizedBox(height: 12),
                  _kartu(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            draf.mobil.gambar,
                            width: 84,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox(
                              width: 84,
                              height: 64,
                              child: Icon(Icons.directions_car, color: _abu),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                draf.mobil.nama,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: _teks,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${draf.mobil.transmisi} • '
                                '${draf.mobil.jumlahKursi} kursi • '
                                '${draf.mobil.bahanBakar}',
                                style: const TextStyle(fontSize: 12, color: _abu),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _chip(
                                    draf.mobil.noPelat,
                                    const Color(0xFF1E2939),
                                    Colors.white,
                                  ),
                                  _chip(
                                    draf.mobil.labelPelat,
                                    const Color(0xFFDBEAFE),
                                    const Color(0xFF1447E6),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: _gantiKendaraan,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _biru,
                            side: const BorderSide(color: _biru, width: 1.5),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Ganti',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _kartu(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: masalah == null
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFFFF7ED),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                masalah == null
                                    ? Icons.verified_outlined
                                    : Icons.warning_amber_rounded,
                                color: masalah == null
                                    ? const Color(0xFF047857)
                                    : const Color(0xFFF59E0B),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            masalah == null
                                ? _chip(
                                    'SEMUA SESUAI',
                                    const Color(0xFFD1FAE5),
                                    const Color(0xFF047857),
                                  )
                                : _chip(
                                    'PERLU DIPERHATIKAN',
                                    const Color(0xFFFFEDD4),
                                    _oranye,
                                  ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          masalah == null
                              ? '${draf.mobil.labelPelat} ${draf.mobil.noPelat} '
                                    'sesuai dengan seluruh jadwal perjalananmu.'
                              : '${draf.mobil.labelPelat} ${draf.mobil.noPelat} '
                                    'berpotensi terdampak di area ${masalah.namaArea} '
                                    'pada ${formatHariTanggal(masalah.tanggal)} '
                                    'pukul ${draf.rentangJam}. Pilih mobil '
                                    '${draf.mobil.isPelatGanjil() ? 'pelat genap' : 'pelat ganjil'} '
                                    'atau sesuaikan waktu perjalanan.',
                          style: TextStyle(
                            fontSize: 14,
                            color: masalah == null
                                ? const Color(0xFF047857)
                                : _oranye,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: _gantiKendaraan,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _biru,
                              side: const BorderSide(color: _biru, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.sync, size: 20),
                            label: const Text(
                              'Ganti kendaraan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _kartu(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _paham,
                            onChanged: (nilai) => _simpan(
                              draf.copyWith(setujuKecocokan: nilai ?? false),
                            ),
                            activeColor: _biru,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Saya memahami kecocokan dapat berubah mengikuti aturan area, tanggal, dan waktu yang sedang aktif.',
                            style: TextStyle(
                              fontSize: 14,
                              color: _teks,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            color: _biru,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ingatkan sebelum berangkat',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _biru,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Notifikasi H-1 dan 60 menit sebelum jadwal.',
                                style: TextStyle(fontSize: 12, color: _biru),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _ingatkan,
                          onChanged: (nilai) =>
                              _simpan(draf.copyWith(ingatkan: nilai)),
                          activeTrackColor: _biru,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: KontenTengah(
          maxWidth: 712,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total ${draf.hitungDurasi()} hari',
                          style: const TextStyle(fontSize: 12, color: _abu),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatRupiah(draf.hitungTotal()),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _biru,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Belum termasuk deposit',
                        style: TextStyle(fontSize: 12, color: _abu),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _biru,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _lanjutPembayaran,
                    icon: const Icon(Icons.arrow_forward, size: 20),
                    label: const Text(
                      'Lanjut ke Pembayaran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartu({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _garis),
      ),
      child: child,
    );
  }

  Widget _chip(String teks, Color latar, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: warna,
        ),
      ),
    );
  }
}
