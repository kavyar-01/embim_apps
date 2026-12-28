import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'landing_page.dart' show EmbimBottomNavBar;
import 'models/models.dart';
import 'my_bookings_page.dart' show MyBookingsPage;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'services/pemesanan_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

// WARNA DAN GAYA

const primaryBlue = Color(0xFF155DFC);
const ink = Color(0xFF101828);
const muted = Color(0xFF6A7282);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE5E7EB);
const greenSuccess = Color(0xFF15803D);

// FORMAT RUPIAH

String rupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'Rp $formatted';
}

// HALAMAN PEMBAYARAN BERHASIL

class PaymentProofPage2 extends StatefulWidget {
  const PaymentProofPage2({super.key, this.idPemesanan});

  /// id_pemesanan yang ditampilkan. Jika null, diambil dari argumen route.
  final int? idPemesanan;

  @override
  State<PaymentProofPage2> createState() => _PaymentProofPage2State();
}

class _PaymentProofPage2State extends State<PaymentProofPage2> {
  Pemesanan? _pesanan; // dari MySQL
  bool _memuat = true;
  String? _error;
  bool _sudahDimuat = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahDimuat) return;
    _sudahDimuat = true;
    _muat();
  }

  // READ (external): pemesanan beserta pembayaran yang baru dikirim.
  Future<void> _muat() async {
    final id = widget.idPemesanan ??
        ModalRoute.of(context)?.settings.arguments as int?;
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      if (id == null) throw Exception('Pemesanan belum dipilih.');
      final pesanan = await const PemesananService().detail(id);
      if (mounted) setState(() => _pesanan = pesanan);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  String _teksStruk(Pemesanan p) {
    final bayar = p.dataPembayaran;
    return [
      'STRUK PEMBAYARAN EMBIM',
      'No. Pemesanan : ${p.nomor}',
      'Penyewa       : ${AuthService.instance.pengguna?.nama ?? '-'}',
      'Kendaraan     : ${p.mobil.nama} (${p.mobil.noPelat})',
      'Rute          : ${p.kotaAsal} → ${p.tujuan}',
      'Periode       : ${formatTanggal(p.tanggalAmbil)} – ${formatTanggal(p.tanggalKembali)}',
      'Durasi        : ${p.hitungDurasi()} hari',
      'Metode        : ${bayar?.metode.namaMetode ?? '-'}',
      'Tanggal bayar : ${bayar?.tanggalBayar == null ? '-' : formatTanggal(bayar!.tanggalBayar!)}',
      'Status        : ${p.isLunas ? 'LUNAS' : 'MENUNGGU PEMBAYARAN'}',
      'Total         : ${formatRupiah(p.totalBayar)}',
    ].join('\n');
  }

  Future<void> _tampilkanStruk() async {
    final p = _pesanan;
    if (p == null) return;
    final teks = _teksStruk(p);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Struk Pembayaran'),
        content: SingleChildScrollView(
          child: Text(
            teks,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: teks));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (mounted) tampilkanPesan(context, 'Struk disalin ke clipboard.');
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Salin'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat || _error != null || _pesanan == null) {
      return Scaffold(
        backgroundColor: pageBackground,
        bottomNavigationBar: const EmbimBottomNavBar(activeIndex: -1),
        body: SafeArea(
          child: Center(
            child: _memuat
                ? const LoadingView(pesan: 'Memuat hasil pembayaran...')
                : ErrorView(
                    pesan: _error ?? 'Pemesanan tidak ditemukan.',
                    onCobaLagi: _muat,
                  ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: pageBackground,
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: -1),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context),
              KontenTengah(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _breadcrumb(),
                      const SizedBox(height: 20),
                      _stepper(),
                      const SizedBox(height: 20),
                      _successCard(_pesanan!),
                      const SizedBox(height: 24),
                      _downloadReceiptButton(context),
                      const SizedBox(height: 12),
                      _viewMyBookingsButton(context),
                      const SizedBox(height: 12),
                      _backToHomeButton(context),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // Tombol chat floating
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: primaryBlue,
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),
    );
  }

  // HEADER

  Widget _header(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: KontenTengah(
        maxWidth: 648,
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'EMBIM',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFF1F2937),
                  child: Icon(Icons.person, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                Text(
                  AuthService.instance.pengguna?.namaDepan ?? 'Tamu',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, size: 20, color: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // BREADCRUMB

  Widget _breadcrumb() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Konfirmasi Pemesanan',
          style: TextStyle(fontSize: 13, color: muted),
        ),
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right, size: 16, color: muted),
        const SizedBox(width: 6),
        const Text(
          'Unggah Bukti Pembayaran',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ],
    );
  }

  // STEPPER — SEMUA SELESAI

  Widget _stepper() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          // Step 1 - Booking Created (selesai)
          const Icon(Icons.check_circle, color: greenSuccess, size: 22),
          const SizedBox(width: 6),
          const Text(
            'Pesanan Dibuat',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: greenSuccess,
            ),
          ),
          const SizedBox(width: 12),

          // Step 2 - Upload Proof (selesai)
          const Icon(Icons.check_circle, color: greenSuccess, size: 22),
          const SizedBox(width: 6),
          const Text(
            'Unggah Bukti',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: greenSuccess,
            ),
          ),
          const SizedBox(width: 12),

          // Step 3 - Completed (selesai)
          const Icon(Icons.check_circle, color: greenSuccess, size: 22),
          const SizedBox(width: 6),
          const Text(
            'Selesai',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: greenSuccess,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU SUKSES

  Widget _successCard(Pemesanan p) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Icon sukses
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFD0FAE5),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.check, color: greenSuccess, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            p.isLunas ? 'Pembayaran berhasil!' : 'Menunggu pembayaran',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            p.isLunas
                ? 'Kendaraan siap diambil pada ${formatTanggal(p.tanggalAmbil)}!'
                : 'Unggah bukti pembayaran agar pesanan diproses.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: ink),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Nomor Pemesanan: ',
                  style: TextStyle(fontSize: 14, color: muted),
                ),
                TextSpan(
                  text: p.nomor,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Info mobil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                // Detail mobil
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: const Color(0xFFF3F4F6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        p.mobil.gambar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stackTrace) {
                          return const Center(
                            child: Icon(Icons.directions_car, size: 24),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.mobil.nama,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${p.mobil.tahun} • ${p.mobil.noPelat}',
                            style: const TextStyle(fontSize: 13, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Detail booking
                _detailRow(
                  'Tanggal Pengambilan',
                  formatTanggalPanjang(p.tanggalAmbil),
                ),
                const SizedBox(height: 10),
                _detailRow(
                  'Tanggal Pengembalian',
                  formatTanggalPanjang(p.tanggalKembali),
                ),
                const SizedBox(height: 10),
                _detailRow('Durasi', '${p.hitungDurasi()} hari'),
                const SizedBox(height: 10),
                _detailRow(
                  'Metode Pembayaran',
                  p.dataPembayaran?.metode.namaMetode ?? '-',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Total pembayaran
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Text(
                rupiah(p.totalBayar),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: muted)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ],
    );
  }

  // TOMBOL DOWNLOAD RECEIPT

  Widget _downloadReceiptButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: _tampilkanStruk,
        style: FilledButton.styleFrom(
          backgroundColor: greenSuccess,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: const Text('Unduh Struk'),
      ),
    );
  }

  // TOMBOL VIEW MY BOOKINGS

  Widget _viewMyBookingsButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (context) => const MyBookingsPage()),
          (route) => route.isFirst,
        ),
        style: FilledButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: const Text('Lihat Pesanan Saya'),
      ),
    );
  }

  // TOMBOL BACK TO HOME

  Widget _backToHomeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: const Text('Kembali ke Beranda'),
      ),
    );
  }
}
