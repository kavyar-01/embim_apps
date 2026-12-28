import 'dart:async';

import 'package:flutter/material.dart';

import 'models/models.dart';
import 'payment_proof.dart' show PaymentProofPage;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'services/draf_service.dart';
import 'services/file_service.dart';
import 'services/mobil_service.dart';
import 'services/pemesanan_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

void main() {
  runApp(const BookingApp());
}

class BookingApp extends StatelessWidget {
  const BookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        fontFamily: 'Roboto',
      ),
      home: const BookingConfirmationPage(),
    );
  }
}

class BookingConfirmationPage extends StatefulWidget {
  const BookingConfirmationPage({super.key});

  @override
  State<BookingConfirmationPage> createState() =>
      _BookingConfirmationPageState();
}

class _BookingConfirmationPageState extends State<BookingConfirmationPage> {
  static const blue = Color(0xFF2563EB);
  static const dark = Color(0xFF111827);
  static const muted = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const fieldBackground = Color(0xFFF8FAFC);

  final _drafService = const DrafService();
  final _catatan = TextEditingController();
  Timer? _jedaSimpan;

  DrafPemesanan? _draf; // dari SQLite (internal)
  List<MetodePembayaran> _metode = []; // dari MySQL (external)
  BerkasGambar? _fotoIdentitas;
  bool _memuat = true;
  String? _error;

  int? get _idMetodeDipilih => _draf?.idMetode;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _jedaSimpan?.cancel();
    _catatan.dispose();
    super.dispose();
  }

  // READ: draf dari SQLite dan metode pembayaran dari MySQL.
  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final draf = await _drafService.aktif();
      final metode = await const MobilService().daftarMetodePembayaran();
      if (!mounted) return;
      setState(() {
        _draf = draf;
        _metode = metode;
        _catatan.text = draf?.catatan ?? '';
      });
      // Pilih metode pertama jika draf belum punya metode pembayaran.
      if (draf != null && draf.idMetode == null && metode.isNotEmpty) {
        await _ubahDraf(draf.copyWith(idMetode: metode.first.idMetode));
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  // UPDATE (internal): pilihan metode & catatan disimpan ke draf SQLite.
  Future<void> _ubahDraf(DrafPemesanan baru) async {
    final hasil = await _drafService.ubah(baru);
    if (mounted) setState(() => _draf = hasil);
  }

  void _catatanBerubah(String teks) {
    _jedaSimpan?.cancel();
    _jedaSimpan = Timer(const Duration(milliseconds: 600), () {
      final draf = _draf;
      if (draf != null) _ubahDraf(draf.copyWith(catatan: teks));
    });
  }

  Future<void> _pilihFotoIdentitas() async {
    try {
      final foto = await const FileService().pilihGambar();
      if (foto != null && mounted) setState(() => _fotoIdentitas = foto);
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    }
  }

  // CREATE (external): mengirim draf ke MySQL menjadi pemesanan baru.
  Future<void> _konfirmasiPemesanan() async {
    final draf = _draf;
    if (draf == null) return;

    // Pemesanan harus dimiliki akun yang sedang login.
    if (!AuthService.instance.sudahLogin) {
      tampilkanPesan(context, 'Silakan masuk terlebih dahulu.', gagal: true);
      await Navigator.of(context).pushNamed('/login');
      if (!mounted || !AuthService.instance.sudahLogin) return;
    }
    if (_fotoIdentitas == null) {
      tampilkanPesan(context, 'Unggah foto verifikasi identitas dahulu.', gagal: true);
      return;
    }
    if (_idMetodeDipilih == null) {
      tampilkanPesan(context, 'Pilih metode pembayaran.', gagal: true);
      return;
    }

    try {
      final pemesanan = await denganLoading(
        context,
        () => const PemesananService().konfirmasi(
          draf: draf.copyWith(catatan: _catatan.text),
          pengguna: AuthService.instance.pengguna!,
          idMetode: _idMetodeDipilih!,
          fotoIdentitas: _fotoIdentitas,
        ),
      );
      if (!mounted) return;
      tampilkanPesan(context, 'Pemesanan ${pemesanan.nomor} berhasil dibuat.');
      // Halaman draf ditutup supaya tidak bisa kembali ke formulir lama.
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (context) =>
              PaymentProofPage(idPemesanan: pemesanan.idPemesanan),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    }
  }

  // DELETE (internal): membatalkan dan menghapus draf pemesanan.
  Future<void> _batal() async {
    final draf = _draf;
    if (draf == null) {
      Navigator.of(context).maybePop();
      return;
    }
    final yakin = await tanyaKonfirmasi(
      context,
      judul: 'Batalkan pemesanan?',
      isi: 'Draf pemesanan ${draf.mobil.nama} akan dihapus dari perangkat ini.',
      labelYa: 'Ya, Hapus Draf',
      labelTidak: 'Kembali',
    );
    if (!yakin) return;
    await _drafService.hapus(draf);
    if (!mounted) return;
    tampilkanPesan(context, 'Draf pemesanan dihapus.');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat || _error != null || _draf == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text('Formulir Pemesanan'),
        ),
        body: Center(
          child: _memuat
              ? const LoadingView()
              : _error != null
              ? ErrorView(pesan: _error!, onCobaLagi: _muat)
              : const EmptyView(
                  pesan: 'Tidak ada draf pemesanan. Pilih mobil dulu dari katalog.',
                  icon: Icons.directions_car_outlined,
                ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 48,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 21, color: dark),
        ),
        titleSpacing: 0,
        title: const Text(
          'Formulir Pemesanan',
          style: TextStyle(
            color: dark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: ClipOval(
              child: Image.asset(
                'assets/images/profile.jpg',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(0xFFE5E7EB),
                      child: Icon(
                        Icons.person,
                        color: Color(0xFF64748B),
                        size: 23,
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: KontenTengah(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 0, 4, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konfirmasi Pemesanan',
                      style: TextStyle(
                        fontSize: 22,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: dark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Lanjutkan pembayaran untuk menyelesaikan pemesanan Anda.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.55,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              _vehicleCard(),
              const SizedBox(height: 16),
              _rentalDateCard(),
              const SizedBox(height: 16),
              _notesCard(),
              const SizedBox(height: 16),
              _identityCard(),
              const SizedBox(height: 16),
              _paymentCard(),
              const SizedBox(height: 16),
              _summaryCard(),
              const SizedBox(height: 16),
              _paymentInfo(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomActions(),
      floatingActionButton: SizedBox(
        width: 48,
        height: 48,
        child: FloatingActionButton(
          onPressed: () {},
          elevation: 3,
          backgroundColor: blue,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          child: const Icon(Icons.chat_bubble_outline_rounded, size: 22),
        ),
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _vehicleCard() {
    return _card(
      title: 'Kendaraan Dipilih',
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              _draf!.mobil.gambar,
              width: 96,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 96,
                height: 72,
                color: const Color(0xFFF1F5F9),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 48,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _draf!.mobil.nama,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_draf!.mobil.tahun} · ${_draf!.mobil.transmisi} · '
                  '${_draf!.mobil.bahanBakar} · ${_draf!.mobil.noPelat}',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatRupiah(_draf!.mobil.hargaPerHari),
                        style: const TextStyle(
                          color: blue,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text: ' / hari',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rentalDateCard() {
    return _card(
      title: 'Detail Tanggal Sewa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dateField(
            label: 'Tanggal Pengambilan',
            value: formatTanggal(_draf!.tanggalAmbil),
          ),
          const SizedBox(height: 16),
          _dateField(
            label: 'Tanggal Pengembalian',
            value: formatTanggal(_draf!.tanggalKembali),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Durasi Sewa',
                  style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
                ),
                Text(
                  '${_draf!.hitungDurasi()} hari',
                  style: const TextStyle(
                    fontSize: 14,
                    color: blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: fieldBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 10),
              Text(value, style: const TextStyle(fontSize: 14, color: dark)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notesCard() {
    return _card(
      title: 'Catatan Tambahan',
      child: TextFormField(
        controller: _catatan,
        onChanged: _catatanBerubah,
        maxLength: 300,
        minLines: 3,
        maxLines: 3,
        style: const TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 14,
          height: 1.5,
        ),
        decoration: InputDecoration(
          hintText: 'contoh: Bersihkan sebelum digunakan',
          fillColor: fieldBackground,
          contentPadding: const EdgeInsets.all(14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: blue),
          ),
        ),
      ),
    );
  }

  Widget _identityCard() {
    return _card(
      title: 'Verifikasi Identitas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Unggah swafoto sambil memegang kartu identitas (KTP/SIM). '
            'Pastikan tulisan pada kartu identitas dan wajah Anda '
            'terlihat jelas.',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _pilihFotoIdentitas,
            borderRadius: BorderRadius.circular(8),
            child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _fotoIdentitas != null
                ? Image.memory(
                    _fotoIdentitas!.bytes,
                    height: 166,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
              'assets/images/identity_verification.jpg',
              height: 166,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 166,
                decoration: BoxDecoration(
                  color: fieldBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: border),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, color: blue, size: 30),
                    SizedBox(height: 12),
                    Text(
                      'Ketuk untuk mengunggah foto',
                      style: TextStyle(
                        color: dark,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'JPG, PNG, WebP · Maks. 5 MB',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            ),
          ),
          if (_fotoIdentitas != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.check_circle, size: 16, color: Color(0xFF15803D)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _fotoIdentitas!.nama,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: dark),
                  ),
                ),
                TextButton(
                  onPressed: _pilihFotoIdentitas,
                  child: const Text('Ganti'),
                ),
                TextButton(
                  onPressed: () => setState(() => _fotoIdentitas = null),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 13, color: muted),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Data identitas Anda hanya digunakan '
                  'untuk keperluan verifikasi.',
                  style: TextStyle(color: muted, fontSize: 12, height: 1.45),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    // Metode dikelompokkan berdasarkan jenis (kolom `jenis` di MySQL).
    final dompet = _metode.whereType<DompetDigital>().toList();
    final bank = _metode.whereType<TransferBank>().toList();

    Widget grid(List<MetodePembayaran> daftar, int kolom) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final lebar =
              ((constraints.maxWidth - 8 * (kolom - 1)) / kolom).floorToDouble();
          return Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              for (final m in daftar)
                SizedBox(width: lebar, child: _paymentOption(m)),
            ],
          );
        },
      );
    }

    return _card(
      title: 'Metode Pembayaran',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fieldLabel('Dompet Digital'),
          const SizedBox(height: 10),
          grid(dompet, 4),
          const SizedBox(height: 20),
          _fieldLabel('Transfer Bank'),
          const SizedBox(height: 10),
          grid(bank, 2),
        ],
      ),
    );
  }

  Widget _paymentOption(MetodePembayaran metode) {
    final selected = _idMetodeDipilih == metode.idMetode;

    return InkWell(
      onTap: () => _ubahDraf(_draf!.copyWith(idMetode: metode.idMetode)),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 84,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? blue : border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 38,
              width: double.infinity,
              child: Image.asset(metode.logo, fit: BoxFit.contain),
            ),
            const SizedBox(height: 4),
            Text(
              metode.namaMetode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard() {
    return _card(
      title: 'Ringkasan Pesanan',
      child: Column(
        children: [
          _summaryRow('Harga per hari', formatRupiah(_draf!.mobil.hargaPerHari)),
          const SizedBox(height: 14),
          _summaryRow('Durasi', '${_draf!.hitungDurasi()} hari'),
          const SizedBox(height: 14),
          _summaryRow(
            'Biaya layanan',
            'Gratis',
            valueColor: const Color(0xFF15803D),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(height: 1, color: border),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontSize: 14,
                  color: dark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                formatRupiah(_draf!.hitungTotal()),
                style: const TextStyle(
                  fontSize: 20,
                  color: blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color valueColor = dark}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _paymentInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: Color(0xFFB45309),
              ),
              SizedBox(width: 7),
              Text(
                'Info Pembayaran',
                style: TextStyle(
                  color: Color(0xFF92400E),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Status pemesanan akan dikonfirmasi setelah '
            'bukti pembayaran dikirim.',
            style: TextStyle(
              color: Color(0xFFB45309),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Instruksi pembayaran akan dikirim melalui email.',
            style: TextStyle(
              color: Color(0xFFB45309),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomActions() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: border)),
      ),
      child: SafeArea(
        top: false,
        child: KontenTengah(
          maxWidth: 712,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _konfirmasiPemesanan,
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Konfirmasi Pemesanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 46,
                  child: TextButton(
                    onPressed: _batal,
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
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

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF6B7280),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
