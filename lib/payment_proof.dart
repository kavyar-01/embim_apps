import 'package:flutter/material.dart';

import 'config/api_config.dart';
import 'landing_page.dart' show EmbimBottomNavBar;
import 'models/models.dart';
import 'payment_proof2.dart' show PaymentProofPage2;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'services/file_service.dart';
import 'services/pembayaran_service.dart';
import 'services/pemesanan_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

// WARNA DAN GAYA

const primaryBlue = Color(0xFF155DFC);
const ink = Color(0xFF101828);
const muted = Color(0xFF6A7282);
const pageBackground = Color(0xFFF8FAFC);
const borderColor = Color(0xFFE5E7EB);

// FORMAT RUPIAH

String rupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'Rp $formatted';
}

// HALAMAN UPLOAD BUKTI PEMBAYARAN

class PaymentProofPage extends StatefulWidget {
  const PaymentProofPage({super.key, this.idPemesanan});

  /// id_pemesanan yang dibayar. Jika null, diambil dari argumen route.
  final int? idPemesanan;

  @override
  State<PaymentProofPage> createState() => _PaymentProofPageState();
}

class _PaymentProofPageState extends State<PaymentProofPage> {
  Pemesanan? _pesanan; // dari MySQL
  BerkasGambar? _buktiBaru; // gambar yang baru dipilih, belum dikirim
  bool _memuat = true;
  bool _menyimpan = false;
  String? _error;
  bool _sudahDimuat = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahDimuat) return;
    _sudahDimuat = true;
    _muat();
  }

  int? get _idPemesanan =>
      widget.idPemesanan ?? ModalRoute.of(context)?.settings.arguments as int?;

  Pembayaran? get _pembayaran => _pesanan?.dataPembayaran;

  // READ (external): data pemesanan + pembayaran dari MySQL.
  Future<void> _muat() async {
    final id = _idPemesanan;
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

  Future<void> _pilihBukti() async {
    try {
      final file = await const FileService().pilihGambar();
      if (file != null && mounted) setState(() => _buktiBaru = file);
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    }
  }

  // DELETE (external): menghapus bukti yang sudah tersimpan di server.
  Future<void> _hapusBukti() async {
    if (_buktiBaru != null) {
      setState(() => _buktiBaru = null); // belum dikirim, cukup dibuang
      return;
    }
    final pembayaran = _pembayaran;
    if (pembayaran == null || !pembayaran.punyaBukti) return;
    final yakin = await tanyaKonfirmasi(
      context,
      judul: 'Hapus bukti pembayaran?',
      isi: 'Status pembayaran akan kembali menjadi "Belum Lunas".',
      labelYa: 'Hapus',
      labelTidak: 'Batal',
    );
    if (!yakin || !mounted) return;
    try {
      await denganLoading(
        context,
        () => const PembayaranService().hapusBukti(pembayaran.idPembayaran),
      );
      if (!mounted) return;
      tampilkanPesan(context, 'Bukti pembayaran dihapus.');
      await _muat();
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    }
  }

  // UPDATE (external): mengirim bukti ke server, status menjadi lunas.
  Future<void> _konfirmasiPembayaran() async {
    final pembayaran = _pembayaran;
    if (pembayaran == null) return;
    final bukti = _buktiBaru;
    if (bukti == null && !pembayaran.punyaBukti) {
      tampilkanPesan(context, 'Unggah bukti pembayaran terlebih dahulu.', gagal: true);
      return;
    }
    setState(() => _menyimpan = true);
    try {
      if (bukti != null) {
        await const PembayaranService().unggahBukti(pembayaran.idPembayaran, bukti);
      }
      if (!mounted) return;
      tampilkanPesan(context, 'Bukti pembayaran berhasil dikirim.');
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) =>
              PaymentProofPage2(idPemesanan: _pesanan!.idPemesanan),
        ),
      );
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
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
                ? const LoadingView(pesan: 'Memuat data pembayaran...')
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
                      _breadcrumb(context),
                      const SizedBox(height: 20),
                      _stepper(),
                      const SizedBox(height: 20),
                      _orderSummary(_pesanan!),
                      const SizedBox(height: 16),
                      _paymentInstructions(_pesanan!),
                      const SizedBox(height: 16),
                      _uploadSection(),
                      const SizedBox(height: 24),
                      _confirmButton(context),
                      const SizedBox(height: 24),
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

  Widget _breadcrumb(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        InkWell(
          onTap: () => Navigator.of(context).maybePop(),
          child: const Text(
            'Konfirmasi Pemesanan',
            style: TextStyle(fontSize: 13, color: muted),
          ),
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

  // STEPPER

  Widget _stepper() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          // Step 1 - Booking Created (selesai)
          const Icon(Icons.check_circle, color: Color(0xFF15803D), size: 22),
          const SizedBox(width: 6),
          const Text(
            'Pesanan Dibuat',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF15803D),
            ),
          ),
          const SizedBox(width: 12),

          // Step 2 - Upload Proof (aktif)
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: primaryBlue,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '2',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'Unggah Bukti',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: primaryBlue,
            ),
          ),
          const SizedBox(width: 12),

          // Step 3 - Completed (belum selesai)
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '3',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text('Selesai', style: TextStyle(fontSize: 13, color: muted)),
        ],
      ),
    );
  }

  // ORDER SUMMARY

  Widget _orderSummary(Pemesanan p) {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RINGKASAN PESANAN',
            style: TextStyle(
              color: muted,
              fontSize: 12,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          // Info mobil
          Row(
            children: [
              Container(
                width: 64,
                height: 48,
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
                      child: Icon(Icons.directions_car, size: 28),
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
                        fontSize: 16,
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
          const SizedBox(height: 20),

          // Detail booking
          _orderDetailRow('No. Pemesanan', p.nomor),
          const SizedBox(height: 10),
          _orderDetailRow(
            'Periode Sewa',
            '${formatTanggal(p.tanggalAmbil)} – ${formatTanggal(p.tanggalKembali)}',
          ),
          const SizedBox(height: 10),
          _orderDetailRow(
            'Metode Pembayaran',
            p.dataPembayaran?.metode.namaMetode ?? '-',
          ),
          const SizedBox(height: 10),
          _orderDetailRow(
            'Status',
            p.isLunas ? 'Lunas' : 'Menunggu Pembayaran',
            valueItalic: !p.isLunas,
          ),
          const SizedBox(height: 16),
          const Divider(color: borderColor, height: 1),
          const SizedBox(height: 16),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Text(
                rupiah(p.totalBayar),
                style: const TextStyle(
                  fontSize: 18,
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

  Widget _orderDetailRow(
    String label,
    String value, {
    bool valueItalic = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: muted)),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontStyle: valueItalic ? FontStyle.italic : FontStyle.normal,
            color: ink,
          ),
        ),
      ],
    );
  }

  // PAYMENT INSTRUCTIONS

  Widget _paymentInstructions(Pemesanan p) {
    final metode = p.dataPembayaran?.metode;
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, size: 18, color: primaryBlue),
              const SizedBox(width: 8),
              const Text(
                'Instruksi Pembayaran',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            metode == null
                ? 'Metode pembayaran belum dipilih.'
                : metode.tampilkanInstruksi(),
            style: const TextStyle(fontSize: 13, color: ink, height: 1.45),
          ),
          const SizedBox(height: 12),

          // Detail pembayaran
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _paymentDetailRow('Metode', metode?.namaMetode ?? '-'),
                const SizedBox(height: 10),
                _paymentDetailRow(
                  metode?.labelNomor ?? 'Nomor Tujuan',
                  metode?.noTujuan ?? '-',
                ),
                const SizedBox(height: 10),
                _paymentDetailRow('Nama Akun', metode?.namaAkun ?? '-'),
                const SizedBox(height: 10),
                _paymentDetailRow('Jumlah', rupiah(p.totalBayar)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: muted)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: primaryBlue,
          ),
        ),
      ],
    );
  }

  // UPLOAD PAYMENT PROOF

  Widget _uploadSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UNGGAH BUKTI PEMBAYARAN',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: ink,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tangkapan layar atau foto bukti transfer/pembayaran Anda.',
            style: TextStyle(fontSize: 13, color: muted),
          ),
          const SizedBox(height: 16),

          // Area upload: pratinjau bukti baru / bukti dari server / kosong
          if (_buktiBaru != null || (_pembayaran?.punyaBukti ?? false))
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buktiBaru != null
                  ? Image.memory(
                      _buktiBaru!.bytes,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    )
                  : Image.network(
                      ApiConfig.fileUrl(_pembayaran!.buktiPembayaran!),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox(
                        height: 120,
                        child: Center(child: Icon(Icons.broken_image_outlined)),
                      ),
                    ),
            )
          else
          InkWell(
            onTap: _pilihBukti,
            borderRadius: BorderRadius.circular(12),
            child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFD1D5DB),
                style: BorderStyle.solid,
              ),
              color: const Color(0xFFFAFAFA),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 40,
                  color: const Color(0xFF9CA3AF),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ketuk untuk mengunggah bukti',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'JPG, PNG, WebP • Maks. 5 MB',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
          ),
          if (_buktiBaru != null || (_pembayaran?.punyaBukti ?? false)) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _buktiBaru != null
                        ? '${_buktiBaru!.nama} (belum dikirim)'
                        : 'Bukti tersimpan di server',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                ),
                TextButton.icon(
                  onPressed: _pilihBukti,
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: const Text('Ganti'),
                ),
                TextButton.icon(
                  onPressed: _hapusBukti,
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),

          // Catatan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: Color(0xFFD97706),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pastikan jumlah dan nama penerima pada bukti terlihat jelas.',
                  style: TextStyle(fontSize: 12, color: muted, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TOMBOL KONFIRMASI

  Widget _confirmButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: _menyimpan ? null : _konfirmasiPembayaran,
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
        child: _menyimpan
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Text('Konfirmasi Pembayaran'),
      ),
    );
  }
}
