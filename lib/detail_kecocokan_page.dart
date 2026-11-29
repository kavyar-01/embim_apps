import 'package:flutter/material.dart';

import 'review_pemesanan_page.dart';
import 'responsive.dart';

class DetailKecocokanPage extends StatelessWidget {
  const DetailKecocokanPage({super.key});

  static const _biru = Color(0xFF155DFC);
  static const _teks = Color(0xFF101828);
  static const _abu = Color(0xFF6A7282);
  static const _garis = Color(0xFFE5E7EB);
  static const _hijau = Color(0xFF047857);
  static const _merah = Color(0xFFB91C1C);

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
              child: ListView(
                padding: Responsif.paddingTengah(context),
                children: [
                  _kartu(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/images/fortuner.png',
                            width: 84,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Toyota Fortuner',
                                style: TextStyle(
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
                                  _chip('B 1735 KZT', _biru, Colors.white),
                                  _chip(
                                    'Pelat Ganjil',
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
                          child: const Icon(
                            Icons.highlight_off,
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
                                'Sebagian sesuai dengan perjalananmu',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _biru,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Digit terakhir 5 berarti pelat ganjil. Cocok pada 2 dari 3 hari terpengaruh.',
                                style: TextStyle(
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
                    child: const Row(
                      children: [
                        Icon(Icons.pin_outlined, color: _biru, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 14,
                                color: _teks,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(text: 'Pelat '),
                                TextSpan(
                                  text: 'ganjil',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: ' mengikuti tanggal ganjil saat pembatasan aktif.',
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
                              '07.00–10.00',
                              const Color(0xFFF1F5F9),
                              const Color(0xFF4A5565),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _barisTanggal(
                          'Rabu, 13 Mei',
                          'Sudirman • Jakarta Pusat',
                          true,
                        ),
                        _barisTanggal(
                          'Kamis, 14 Mei',
                          'Thamrin • Jakarta Pusat',
                          false,
                        ),
                        _barisTanggal(
                          'Jumat, 15 Mei',
                          'Gatot Subroto • Jakarta',
                          true,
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
                        Icon(Icons.shield_outlined, color: _abu, size: 18),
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
                        Row(
                          children: [
                            Expanded(
                              child: _kartuAlternatif(
                                'Brio',
                                'D 2684 AJK • Pelat Genap',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _kartuAlternatif(
                                'Calya',
                                'B 3028 UER • Pelat Genap',
                              ),
                            ),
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
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const ReviewPemesananPage(),
                    ),
                  );
                },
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

  Widget _kartuAlternatif(String nama, String keterangan) {
    return Container(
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
    );
  }
}
