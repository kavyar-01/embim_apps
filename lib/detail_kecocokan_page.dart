import 'package:flutter/material.dart';

import 'models/models.dart';
import 'review_pemesanan_page.dart' show ReviewPemesananPage;
import 'responsive.dart';
import 'services/draf_service.dart';
import 'services/kecocokan_service.dart';
import 'services/mobil_service.dart';
import 'utils/format.dart';
import 'widgets/status_view.dart';

class DetailKecocokanPage extends StatefulWidget {
  const DetailKecocokanPage({super.key});

  static const routeName = '/detail_kecocokan';

  @override
  State<DetailKecocokanPage> createState() => _DetailKecocokanPageState();
}

class _DetailKecocokanPageState extends State<DetailKecocokanPage> {
  static const _biru = Color(0xFF155DFC);
  static const _teks = Color(0xFF101828);
  static const _abu = Color(0xFF6A7282);
  static const _garis = Color(0xFFE5E7EB);
  static const _hijau = Color(0xFF047857);
  static const _merah = Color(0xFFB91C1C);

  DrafPemesanan? _draf; // dari SQLite (internal)
  List<Mobil> _alternatif = []; // dari MySQL (external)
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // 1. READ draf dari SQLite
  // 2. READ area ganjil-genap dari MySQL, lalu hitung kecocokan
  // 3. UPDATE hasil kecocokan ke tabel draf_detail_kecocokan (SQLite)
  // 4. READ mobil alternatif (pelat kebalikan) dari MySQL
  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final draf = await const DrafService().aktif();
      if (draf == null) {
        if (mounted) setState(() => _draf = null);
        return;
      }
      final hasil = await hitungDanSimpanKecocokan(draf);
      final alternatif = await const MobilService().alternatif(hasil.mobil);
      if (!mounted) return;
      setState(() {
        _draf = hasil;
        _alternatif = alternatif;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  // UPDATE draf: mengganti kendaraan dengan alternatif yang dipilih.
  Future<void> _pilihAlternatif(Mobil mobil) async {
    final yakin = await tanyaKonfirmasi(
      context,
      judul: 'Ganti ke ${mobil.nama}?',
      isi:
          '${mobil.noPelat} • ${mobil.labelPelat} • '
          '${formatRupiah(mobil.hargaPerHari)}/hari',
      labelYa: 'Ganti',
      labelTidak: 'Batal',
      berbahaya: false,
    );
    if (!yakin || _draf == null) return;
    await const DrafService().gantiKendaraan(_draf!, mobil);
    if (!mounted) return;
    tampilkanPesan(context, 'Kendaraan diganti ke ${mobil.nama}.');
    await _muat();
  }

  Future<void> _lanjut() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: ReviewPemesananPage.routeName),
        builder: (context) => const ReviewPemesananPage(),
      ),
    );
    if (mounted) _muat(); // draf bisa berubah di halaman Review
  }

  @override
  Widget build(BuildContext context) {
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
                            'Detail ganjil–genap',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _teks,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Cek sebelum memilih kendaraan',
                            style: TextStyle(fontSize: 12, color: _abu),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _memuat
                  ? const Center(
                      child: LoadingView(pesan: 'Mengecek ganjil–genap...'),
                    )
                  : _error != null
                  ? Center(
                      child: ErrorView(pesan: _error!, onCobaLagi: _muat),
                    )
                  : _draf == null
                  ? const Center(
                      child: EmptyView(
                        pesan: 'Belum ada draf pemesanan.',
                        icon: Icons.directions_car_outlined,
                      ),
                    )
                  : ListView(
                      padding: Responsif.paddingTengah(context),
                      children: [
                        _kartu(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  _draf!.mobil.gambar,
                                  width: 84,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const SizedBox(
                                    width: 84,
                                    height: 64,
                                    child: Icon(
                                      Icons.directions_car,
                                      color: _abu,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _draf!.mobil.nama,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: _teks,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        _chip(
                                          _draf!.mobil.noPelat,
                                          _biru,
                                          Colors.white,
                                        ),
                                        _chip(
                                          _draf!.mobil.labelPelat,
                                          const Color(0xFFDBEAFE),
                                          const Color(0xFF1447E6),
                                        ),
                                      ],
                                    ),
                                  ],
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
                            border: Border.all(color: const Color(0xFFBEDBFF)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFBEDBFF),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _draf!.areaDipilih.isEmpty
                                      ? Icons.info_outline
                                      : _draf!.semuaSesuai
                                      ? Icons.check_circle_outline
                                      : Icons.highlight_off,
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
                                      _judulStatus,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: _biru,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _draf!.areaDipilih.isEmpty
                                          ? 'Tidak ada area ganjil–genap yang dipilih '
                                                'untuk diperiksa. Pastikan rute tidak '
                                                'melewati area pembatasan lain.'
                                          : 'Digit terakhir '
                                                '${_draf!.mobil.digitAkhirPelat()} '
                                                'berarti '
                                                '${_draf!.mobil.labelPelat.toLowerCase()}. '
                                                'Cocok pada ${_draf!.jumlahSesuai} dari '
                                                '${_draf!.detailKecocokan.length} '
                                                'jadwal yang dicek.',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4A5565),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _kartu(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.pin_outlined,
                                color: _biru,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: _teks,
                                      height: 1.4,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Pelat '),
                                      TextSpan(
                                        text: _paritas,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            ' mengikuti tanggal $_paritas saat '
                                            'pembatasan aktif (Senin–Jumat).',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _kartu(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Tanggal & area terpengaruh',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: _teks,
                                      ),
                                    ),
                                  ),
                                  _chip(
                                    _draf!.rentangJam,
                                    const Color(0xFFF1F5F9),
                                    const Color(0xFF4A5565),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (_draf!.detailKecocokan.isEmpty)
                                const EmptyView(
                                  pesan: 'Tidak ada area ganjil–genap yang dipilih untuk perjalanan ini.',
                                  icon: Icons.map_outlined,
                                ),
                              for (final hasil in _draf!.detailKecocokan)
                                _barisTanggal(
                                  formatHariTanggal(hasil.tanggal),
                                  '${hasil.namaArea} • ${hasil.kota}',
                                  hasil.isSesuai(),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _kartu(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: _abu,
                                size: 18,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Estimasi ini mengikuti aturan yang dapat dikonfigurasi. Pembatasan bergantung pada area, tanggal, waktu, dan ketentuan aktif terbaru.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _abu,
                                    height: 1.4,
                                  ),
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
                              const Text(
                                'Alternatif yang disarankan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _teks,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_alternatif.isEmpty)
                                const Text(
                                  'Tidak ada alternatif yang tersedia saat ini.',
                                  style: TextStyle(fontSize: 12, color: _abu),
                                )
                              else
                                Row(
                                  children: [
                                    for (final (i, mobil)
                                        in _alternatif.indexed) ...[
                                      if (i > 0) const SizedBox(width: 10),
                                      Expanded(
                                        child: _kartuAlternatif(
                                          mobil.nama,
                                          '${mobil.noPelat} • ${mobil.labelPelat}',
                                          () => _pilihAlternatif(mobil),
                                        ),
                                      ),
                                    ],
                                  ],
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _biru,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _draf == null || _memuat ? null : _lanjut,
                child: const Text(
                  'Pilih Mobil Ini',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _paritas => _draf!.mobil.isPelatGanjil() ? 'ganjil' : 'genap';

  String get _judulStatus {
    final draf = _draf!;
    if (draf.areaDipilih.isEmpty) return 'Tidak ada area yang dipilih';
    if (draf.detailKecocokan.isEmpty) return 'Belum ada jadwal yang dicek';
    if (draf.semuaSesuai) return 'Sesuai dengan perjalananmu';
    if (draf.jumlahSesuai == 0) return 'Tidak sesuai dengan perjalananmu';
    return 'Sebagian sesuai dengan perjalananmu';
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

  Widget _barisTanggal(String tanggal, String area, bool sesuai) {
    final warna = sesuai ? _hijau : _merah;
    final latar = sesuai ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: latar,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              sesuai ? Icons.check : Icons.warning_amber_rounded,
              size: 18,
              color: warna,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tanggal,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _teks,
                  ),
                ),
                const SizedBox(height: 2),
                Text(area, style: const TextStyle(fontSize: 12, color: _abu)),
              ],
            ),
          ),
          _chip(sesuai ? 'SESUAI' : 'TIDAK SESUAI', latar, warna),
        ],
      ),
    );
  }

  Widget _kartuAlternatif(String nama, String keterangan, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _garis),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _teks,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    keterangan,
                    style: const TextStyle(fontSize: 12, color: _abu),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _biru, size: 20),
          ],
        ),
      ),
    );
  }
}
