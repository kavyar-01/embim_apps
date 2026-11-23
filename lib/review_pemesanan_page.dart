import 'package:flutter/material.dart';

import 'mobile_booking_confir.dart';
import 'responsive.dart';

class ReviewPemesananPage extends StatefulWidget {
  const ReviewPemesananPage({super.key});

  @override
  State<ReviewPemesananPage> createState() => _ReviewPemesananPageState();
}

class _ReviewPemesananPageState extends State<ReviewPemesananPage> {
  static const _biru = Color(0xFF155DFC);
  static const _teks = Color(0xFF101828);
  static const _abu = Color(0xFF6A7282);
  static const _garis = Color(0xFFE5E7EB);
  static const _oranye = Color(0xFFCA3500);

  bool _paham = true;
  bool _ingatkan = true;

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
                    Container(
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
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: Responsif.paddingTengah(context),
                children: [
                  _kartu(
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
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bandung → Jakarta Pusat',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _teks,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                '12–15 Mei 2026  •  07.00–10.00',
                                style: TextStyle(fontSize: 12, color: _abu),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.edit_outlined, color: _biru, size: 20),
                      ],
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
                            'assets/images/cars/avanza.jpg',
                            width: 84,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Toyota Avanza',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: _teks,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Otomatis • 7 kursi • Bensin',
                                style: TextStyle(fontSize: 12, color: _abu),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _chip(
                                    'B 1735 KZT',
                                    const Color(0xFF1E2939),
                                    Colors.white,
                                  ),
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
                        OutlinedButton(
                          onPressed: () {},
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
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF7ED),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.warning_amber_rounded,
                                color: Color(0xFFF59E0B),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _chip(
                              'PERLU DIPERHATIKAN',
                              const Color(0xFFFFEDD4),
                              _oranye,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Pelat ganjil B 1735 KZT berpotensi terdampak di area Thamrin pukul 07.00–10.00. Pilih mobil pelat genap atau sesuaikan waktu perjalanan.',
                          style: TextStyle(
                            fontSize: 14,
                            color: _oranye,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: () {},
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
                            onChanged: (nilai) =>
                                setState(() => _paham = nilai ?? false),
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
                              setState(() => _ingatkan = nilai),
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
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total 4 hari',
                          style: TextStyle(fontSize: 12, color: _abu),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Rp1.700.000',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _biru,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Padding(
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
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const BookingConfirmationPage(),
                      ),
                    ),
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
